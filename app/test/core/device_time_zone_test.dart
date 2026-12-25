import 'dart:async';

import 'package:best_note/core/services/device_time_zone.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/core/widgets/day_watcher.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q254: chưa chọn múi giờ ở Hồ sơ thì theo múi giờ của máy.
Future<ProviderContainer> _container(DeviceTimeZone device, {String? saved}) async {
  SharedPreferences.setMockInitialValues({'pref.viewerTz': ?saved});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), deviceTimeZoneProvider.overrideWithValue(device)]);
  addTearDown(c.dispose);
  c.listen(viewerTzProvider, (_, _) {});
  await Future<void>.delayed(Duration.zero);
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  test('chưa chọn thì theo máy; đã chọn ở Hồ sơ thì giữ lựa chọn', () async {
    expect((await _container(FakeDeviceTimeZone('Asia/Tokyo'))).read(viewerTzProvider), 'Asia/Tokyo');
    expect((await _container(FakeDeviceTimeZone('Asia/Tokyo'), saved: 'UTC')).read(viewerTzProvider), 'UTC');
  });

  test('đọc lỗi, không có hoặc mã lạ thì về mặc định', () async {
    for (final device in [FakeDeviceTimeZone(null), FakeDeviceTimeZone('Mars/Olympus'), FakeDeviceTimeZone(''), _Broken()]) {
      expect((await _container(device)).read(viewerTzProvider), defaultViewerTz);
    }
  });

  test('mã cũ mà máy còn trả về vẫn dùng được', () async {
    for (final z in ['Asia/Katmandu', 'Europe/Kiev']) {
      expect((await _container(FakeDeviceTimeZone(z))).read(viewerTzProvider), z);
      expect(() => wallTime(DateTime.utc(2026), z), returnsNormally);
    }
  });

  test('mã cũ của múi giờ có trong danh sách thì đổi sang mã mới (Hồ sơ và sự kiện hiện đúng tên)', () async {
    for (final (old, now) in [('Asia/Saigon', 'Asia/Ho_Chi_Minh'), ('Japan', 'Asia/Tokyo'), ('Etc/UTC', 'UTC')]) {
      expect((await _container(FakeDeviceTimeZone(old))).read(viewerTzProvider), now);
    }
  });

  test('đã đọc được rồi mà lần sau lỗi thì giữ múi giờ đang dùng', () async {
    final device = FakeDeviceTimeZone('Asia/Tokyo');
    final c = await _container(device);
    device.zone = null;
    await c.read(deviceTzProvider.notifier).refresh();
    expect(c.read(viewerTzProvider), 'Asia/Tokyo');
  });

  testWidgets('đọc múi giờ bị treo thì không giữ app ở màn mở', (tester) async {
    final c = ProviderContainer(overrides: [deviceTimeZoneProvider.overrideWithValue(_Hanging())]);
    addTearDown(c.dispose);
    var ready = false;
    c.read(deviceTzProvider.notifier).refreshForBoot().then((_) => ready = true);
    await tester.pump(const Duration(seconds: 1));
    expect(ready, isTrue);
    expect(c.read(viewerTzProvider), defaultViewerTz);
  });

  testWidgets('máy đổi múi giờ thì cập nhật khi app trở lại', (tester) async {
    final device = FakeDeviceTimeZone('Asia/Tokyo');
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs), deviceTimeZoneProvider.overrideWithValue(device)],
      child: MaterialApp(home: DayWatcher(child: Consumer(builder: (context, ref, _) => Text(ref.watch(viewerTzProvider))))),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.text('Asia/Tokyo'), findsOneWidget);
    device.zone = 'Europe/Paris';
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    await tester.pump();
    expect(find.text('Europe/Paris'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Hồ sơ hiện múi giờ của máy dù không nằm trong bốn lựa chọn; chọn khác rồi vẫn quay về theo máy được', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), deviceTimeZoneProvider.overrideWithValue(FakeDeviceTimeZone('Asia/Bangkok'))]);
    addTearDown(c.dispose);
    c.listen(viewerTzProvider, (_, _) {});
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: ProfilePage()))));
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> cycle(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.tap(find.byKey(const Key('profile-tz')));
        await tester.pump();
      }
    }

    Future<void> save() async {
      await tester.tap(find.byKey(const Key('profile-save')));
      await settle();
      // Đợi thông báo "Đã lưu" tắt, không thì nó che nút ở lần sau.
      await tester.pump(const Duration(seconds: 5));
      await settle();
    }

    await settle();
    expect(find.textContaining('Bangkok'), findsOneWidget);
    await cycle(1); // sau múi giờ của máy là lựa chọn đầu danh sách
    await save();
    expect(c.read(profileTzProvider), defaultViewerTz);
    await cycle(4); // đi hết bốn lựa chọn thì tới múi giờ của máy
    expect(find.textContaining('Bangkok'), findsOneWidget);
    await save();
    expect(c.read(profileTzProvider), isNull, reason: 'chọn múi giờ của máy = theo máy');
    expect(c.read(viewerTzProvider), 'Asia/Bangkok');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}

class _Broken implements DeviceTimeZone {
  @override
  Future<String?> current() async => throw StateError('không đọc được');
}

class _Hanging implements DeviceTimeZone {
  @override
  Future<String?> current() => Completer<String?>().future;
}

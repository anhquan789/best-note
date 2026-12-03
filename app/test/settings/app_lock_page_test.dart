import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/features/settings/app_lock_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<(ProviderContainer, FakeAppLockService?)> open(WidgetTester tester, {bool noService = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final svc = noService ? null : FakeAppLockService();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), appLockServiceProvider.overrideWithValue(svc)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: AppLockPage()),
    ),
  ));
  await tester.pump();
  return (c, svc);
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Khóa ứng dụng" có trong Cài đặt (Tài khoản) và dẫn tới màn thật, không cần đăng nhập', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'applock');
    expect(item.route, '/settings/applock');
    expect(item.needsAuth, isFalse);
  });

  testWidgets('bật khóa qua xác thực hệ điều hành; chưa bật thì chưa có lựa chọn thời gian chờ', (tester) async {
    final (c, svc) = await open(tester);
    expect(find.byKey(const Key('applock-timeout-oneMinute')), findsNothing);
    await tester.tap(find.byKey(const Key('applock-row')));
    await tester.pump();
    await tester.pump();
    expect(svc!.calls, 1);
    expect(c.read(appLockProvider).enabled, isTrue);
    expect(tester.widget<Switch>(find.byKey(const Key('applock-switch'))).value, isTrue);
    for (final t in LockTimeout.values) {
      expect(find.byKey(Key('applock-timeout-${t.name}')), findsOneWidget, reason: t.name);
    }
  });

  testWidgets('xác thực thất bại: vẫn tắt và báo "chưa thành công"', (tester) async {
    final (c, svc) = await open(tester);
    svc!.results = [AuthOutcome.failed];
    await tester.tap(find.byKey(const Key('applock-row')));
    await tester.pump();
    await tester.pump();
    expect(c.read(appLockProvider).enabled, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('chọn thời gian chờ được lưu; tắt khóa cũng cần xác thực', (tester) async {
    final (c, svc) = await open(tester);
    await tester.tap(find.byKey(const Key('applock-row')));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(const Key('applock-timeout-fifteenMinutes')));
    await tester.pump();
    expect(c.read(appLockProvider).timeout, LockTimeout.fifteenMinutes);
    final calls = svc!.calls;
    await tester.tap(find.byKey(const Key('applock-row')));
    await tester.pump();
    await tester.pump();
    expect(svc.calls, calls + 1);
    expect(c.read(appLockProvider).enabled, isFalse);
  });

  testWidgets('không có dịch vụ xác thực: nói rõ "chưa khả dụng", công tắc bị khóa, không gọi gì', (tester) async {
    await open(tester, noService: true);
    expect(find.byKey(const Key('applock-unavailable')), findsOneWidget);
    expect(tester.widget<Switch>(find.byKey(const Key('applock-switch'))).onChanged, isNull);
  });

  testWidgets('có phần "Hãy biết giới hạn"; hàng đủ 44dp; 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('applock-limits')), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('applock-row'))).height, greaterThanOrEqualTo(44));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

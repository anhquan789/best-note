import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/providers/devices_providers.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/features/settings/security_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<ProviderContainer> open(WidgetTester tester, {double scale = 1, Brightness b = Brightness.light, bool noService = false, bool release = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), appLockServiceProvider.overrideWithValue(noService ? null : FakeAppLockService()), if (release) devicesGatewayProvider.overrideWithValue(null)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(b),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: SecurityPage()),
    ),
  ));
  await tester.pump();
  return c;
}

/// SCR-SET-SECURITY
void main() {
  setUpAll(loadTestFonts);

  test('mục Bảo mật có trong Cài đặt (Tài khoản)', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'security');
    expect(item.route, '/settings/security');
  });

  testWidgets('khóa tắt: thẻ trạng thái nói chưa bảo vệ, chưa có lựa chọn thời gian chờ', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('security-hero-off')), findsOneWidget);
    expect(find.byKey(const Key('security-timeout-oneMinute')), findsNothing);
  });

  testWidgets('khóa bật: thẻ trạng thái nói đã bảo vệ, đổi thời gian chờ được và lưu', (tester) async {
    final c = await open(tester);
    expect(await c.read(appLockProvider.notifier).enable(), isTrue);
    await tester.pump();
    expect(find.byKey(const Key('security-hero-on')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('security-timeout-fiveMinutes')));
    await tester.tap(find.byKey(const Key('security-timeout-fiveMinutes')));
    await tester.pump();
    expect(c.read(appLockProvider).timeout, LockTimeout.fiveMinutes);
  });

  testWidgets('có lối tới khóa ứng dụng, thiết bị và nói rõ giới hạn của khóa', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('security-lock-row')), findsOneWidget);
    expect(find.byKey(const Key('security-devices')), findsOneWidget);
    expect(find.byKey(const Key('security-limits')), findsOneWidget);
    expect(find.byKey(const Key('security-newdevice')), findsOneWidget);
  });

  testWidgets('bản phát hành chưa có danh sách thiết bị: không hứa xem hay đăng xuất từ xa (Q372)', (tester) async {
    final l = lookupAppLocalizations(const Locale('vi'));
    await open(tester, release: true);
    expect(find.byKey(const Key('security-devices')), findsNothing);
    expect(find.text(l.settingsSecNewDeviceText), findsNothing);
    expect(find.text(l.settingsSecNewDeviceTextNoList), findsOneWidget);
  });

  testWidgets('khóa chưa khả dụng trên bản này: báo rõ', (tester) async {
    await open(tester, noService: true);
    expect(find.byKey(const Key('security-unavailable')), findsOneWidget);
  });

  testWidgets('chữ 200% và giao diện tối không tràn', (tester) async {
    await open(tester, scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}

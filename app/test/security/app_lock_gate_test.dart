import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_lock_gate.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';
import 'package:best_note/l10n/app_localizations.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

var clock = DateTime.utc(2026, 12, 3, 10);

Future<(ProviderContainer, FakeAppLockService)> open(WidgetTester tester, {bool enabled = true, LockTimeout timeout = LockTimeout.oneMinute}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({'pref.appLock': '{"enabled":$enabled,"timeout":"${timeout.name}"}'});
  final prefs = await SharedPreferences.getInstance();
  final svc = FakeAppLockService();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => clock), appLockServiceProvider.overrideWithValue(svc)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const AppLockGate(child: Scaffold(body: Text('NỘI DUNG RIÊNG TƯ')))),
  ));
  await tester.pump();
  return (c, svc);
}

void main() {
  setUpAll(loadTestFonts);
  setUp(() => clock = DateTime.utc(2026, 12, 3, 10));

  testWidgets('chưa bật khóa: không có lớp che, nội dung hiện bình thường', (tester) async {
    await open(tester, enabled: false);
    expect(find.byKey(const Key('app-lock-cover')), findsNothing);
    expect(find.text('NỘI DUNG RIÊNG TƯ'), findsOneWidget);
  });

  testWidgets('đã bật: mở app ở trạng thái khóa — lớp che phủ kín, có nút Mở khóa; mở khóa thành công thì thấy nội dung', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('app-lock-cover')), findsOneWidget);
    expect(find.byKey(const Key('app-lock-unlock')), findsOneWidget);
    await tester.tap(find.byKey(const Key('app-lock-unlock')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('app-lock-cover')), findsNothing);
  });

  testWidgets('mở khóa thất bại: vẫn khóa và báo lỗi', (tester) async {
    final (_, svc) = await open(tester);
    svc.results = [AuthOutcome.failed];
    await tester.tap(find.byKey(const Key('app-lock-unlock')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('app-lock-cover')), findsOneWidget);
    expect(find.byKey(const Key('app-lock-error')), findsOneWidget);
  });

  testWidgets('vào nền: che nội dung NGAY (màn hình đa nhiệm), quay lại trong thời gian chờ thì bỏ che', (tester) async {
    final (c, _) = await open(tester);
    await tester.tap(find.byKey(const Key('app-lock-unlock')));
    await tester.pump();
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byKey(const Key('app-lock-cover')), findsOneWidget, reason: 'che trước khi hệ điều hành chụp ảnh');
    expect(c.read(appLockProvider).locked, isFalse);
    clock = clock.add(const Duration(seconds: 30));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byKey(const Key('app-lock-cover')), findsNothing);
  });

  testWidgets('quay lại sau quá thời gian chờ: khóa lại và tự gọi hộp xác thực của hệ điều hành', (tester) async {
    final (c, svc) = await open(tester);
    svc.results = [AuthOutcome.cancelled];
    await tester.tap(find.byKey(const Key('app-lock-unlock')));
    await tester.pump();
    await tester.pump();
    final before = svc.calls;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock = clock.add(const Duration(minutes: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(svc.calls, greaterThan(before), reason: 'tự hỏi khi quay lại');
    expect(c.read(appLockProvider).locked, isFalse, reason: 'tự hỏi → thành công (kết quả mặc định)');
  });

  testWidgets('nút Mở khóa đủ 44dp; lớp che không để lộ nội dung cho trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(tester.getSize(find.byKey(const Key('app-lock-unlock'))).height, greaterThanOrEqualTo(44));
    expect(find.text('NỘI DUNG RIÊNG TƯ', skipOffstage: true).hitTestable(), findsNothing);
    handle.dispose();
  });

  testWidgets('chữ trên lớp khóa lấy từ AppLockStrings (không viết cứng trong widget)', (tester) async {
    final (_, svc) = await open(tester);
    expect(find.text(vi.appLockLockedTitle), findsOneWidget);
    expect(find.text(vi.appLockLockedSub), findsOneWidget);
    expect(find.text(vi.appLockUnlock), findsOneWidget);
    expect(vi.appLockLockedTitle, 'Ứng dụng đã khóa');
    expect(vi.appLockUnlock, 'Mở khóa');
    svc.results = [AuthOutcome.failed];
    await tester.tap(find.byKey(const Key('app-lock-unlock')));
    await tester.pump();
    await tester.pump();
    expect(find.text(vi.appLockFailed), findsOneWidget);
  });

  testWidgets('chữ trên lớp che không bị gạch chân vàng (phải có DefaultTextStyle/Material, vì lớp nằm ngoài Scaffold)', (tester) async {
    await open(tester);
    for (final text in ['Ứng dụng đã khóa', 'Xác thực để tiếp tục xem ghi chú.', 'Mở khóa']) {
      final ctx = tester.element(find.text(text));
      expect(DefaultTextStyle.of(ctx).style.decoration ?? TextDecoration.none, TextDecoration.none, reason: text);
    }
  });
}

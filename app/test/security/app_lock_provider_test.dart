import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

var clock = DateTime.utc(2026, 12, 3, 10);

Future<(ProviderContainer, FakeAppLockService)> make({Map<String, Object> saved = const {}, bool noService = false, FakeAppLockService? svc}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final service = svc ?? FakeAppLockService();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    clockProvider.overrideWithValue(() => clock),
    appLockServiceProvider.overrideWithValue(noService ? null : service),
  ]);
  addTearDown(c.dispose);
  return (c, service);
}

void main() {
  setUp(() => clock = DateTime.utc(2026, 12, 3, 10));

  test('mặc định: chưa bật, không khóa, hết thời gian chờ mặc định 1 phút, có dịch vụ', () async {
    final (c, _) = await make();
    final s = c.read(appLockProvider);
    expect([s.enabled, s.locked, s.obscure, s.available, s.timeout], [false, false, false, true, LockTimeout.oneMinute]);
  });

  test('bật khóa: cần xác thực thành công; thất bại thì giữ tắt và không lưu', () async {
    final (c, svc) = await make();
    svc.results = [AuthOutcome.failed];
    expect(await c.read(appLockProvider.notifier).enable(), isFalse);
    expect(c.read(appLockProvider).enabled, isFalse);
    expect(await c.read(appLockProvider.notifier).enable(), isTrue);
    expect([c.read(appLockProvider).enabled, c.read(appLockProvider).locked], [true, false]);
  });

  test('tắt khóa cũng cần xác thực; thất bại thì vẫn bật', () async {
    final (c, svc) = await make();
    await c.read(appLockProvider.notifier).enable();
    svc.results = [AuthOutcome.cancelled];
    expect(await c.read(appLockProvider.notifier).disable(), isFalse);
    expect(c.read(appLockProvider).enabled, isTrue);
    expect(await c.read(appLockProvider.notifier).disable(), isTrue);
    expect(c.read(appLockProvider).enabled, isFalse);
  });

  test('lưu bền: đã bật thì lần mở app sau KHỞI ĐỘNG Ở TRẠNG THÁI KHÓA; thời gian chờ được nhớ', () async {
    final (c, _) = await make();
    await c.read(appLockProvider.notifier).enable();
    c.read(appLockProvider.notifier).setTimeout(LockTimeout.fifteenMinutes);
    await Future<void>.delayed(Duration.zero);
    final prefs = await SharedPreferences.getInstance();
    final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => clock), appLockServiceProvider.overrideWithValue(FakeAppLockService())]);
    addTearDown(c2.dispose);
    final s = c2.read(appLockProvider);
    expect([s.enabled, s.locked, s.obscure, s.timeout], [true, true, true, LockTimeout.fifteenMinutes]);
  });

  test('vào nền rồi quay lại: trong thời gian chờ thì không khóa; quá thời gian chờ thì khóa; vào nền là che nội dung ngay', () async {
    final (c, _) = await make();
    final n = c.read(appLockProvider.notifier);
    await n.enable();
    n.setTimeout(LockTimeout.fiveMinutes);
    n.onBackgrounded();
    expect(c.read(appLockProvider).obscure, isTrue);
    clock = clock.add(const Duration(minutes: 4));
    n.onResumed();
    expect([c.read(appLockProvider).locked, c.read(appLockProvider).obscure], [false, false]);
    n.onBackgrounded();
    clock = clock.add(const Duration(minutes: 6));
    n.onResumed();
    expect([c.read(appLockProvider).locked, c.read(appLockProvider).obscure], [true, true]);
  });

  test('mở khóa: thành công mở; thất bại giữ khóa; năm lần thất bại → chờ (retryAfter có giá trị) và không gọi hệ điều hành nữa', () async {
    final (c, svc) = await make();
    final n = c.read(appLockProvider.notifier);
    await n.enable();
    n.setTimeout(LockTimeout.immediately);
    n.onBackgrounded();
    n.onResumed();
    expect(c.read(appLockProvider).locked, isTrue);
    svc.results = List.filled(5, AuthOutcome.failed);
    for (var i = 0; i < 5; i++) {
      expect(await n.unlock(), UnlockResult.failed);
    }
    expect(c.read(appLockProvider).locked, isTrue);
    expect(c.read(appLockProvider).retryAfter, isNotNull);
    final calls = svc.calls;
    expect(await n.unlock(), UnlockResult.tooManyAttempts);
    expect(svc.calls, calls);
    clock = clock.add(const Duration(minutes: 20));
    svc.results = [];
    expect(await n.unlock(), UnlockResult.success);
    expect(c.read(appLockProvider).locked, isFalse);
  });

  test('không có dịch vụ xác thực (bản release chưa nối): không khả dụng, bỏ qua cờ "đã bật" cũ (không bao giờ tự khóa chết), bật khóa trả về false', () async {
    final (c, _) = await make(saved: {'pref.appLock': '{"enabled":true,"timeout":"fiveMinutes"}'}, noService: true);
    final s = c.read(appLockProvider);
    expect([s.available, s.enabled, s.locked, s.obscure], [false, false, false, false]);
    expect(await c.read(appLockProvider.notifier).enable(), isFalse);
  });

  test('dữ liệu lưu hỏng thì về mặc định', () async {
    final (c, _) = await make(saved: {'pref.appLock': 'không phải json'});
    expect(c.read(appLockProvider).enabled, isFalse);
    final (c2, _) = await make(saved: {'pref.appLock': '{"enabled":true,"timeout":"lạ"}'});
    expect([c2.read(appLockProvider).enabled, c2.read(appLockProvider).timeout], [true, LockTimeout.oneMinute]);
  });
}

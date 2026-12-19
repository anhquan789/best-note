import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/fake/fake_device_authenticator.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/local_auth_app_lock_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart' show LocalAuthException, LocalAuthExceptionCode;

String reason(AuthReason r) => 'lý do ${r.name}';

/// LOGIC-FIRST L1: khóa ứng dụng thật ở release qua `local_auth` (cổng giả ở tầng plugin).
void main() {
  LocalAuthAppLockService make(FakeDeviceAuthenticator a) => LocalAuthAppLockService(a, reasonText: reason);

  group('LocalAuthAppLockService', () {
    test('thiết bị hỗ trợ và xác thực đúng: success; lý do truyền cho hộp thoại hệ điều hành', () async {
      final a = FakeDeviceAuthenticator();
      expect(await make(a).authenticate(AuthReason.unlockApp), AuthOutcome.success);
      expect(a.reasons, ['lý do unlockApp']);
    });
    test('xác thực sai: failed', () async {
      final a = FakeDeviceAuthenticator()..result = false;
      expect(await make(a).authenticate(AuthReason.enableLock), AuthOutcome.failed);
    });
    test('thiết bị không hỗ trợ (không có mật mã/sinh trắc học): unavailable, không hiện hộp thoại', () async {
      final a = FakeDeviceAuthenticator()..supported = false;
      expect(await make(a).authenticate(AuthReason.enableLock), AuthOutcome.unavailable);
      expect(a.reasons, isEmpty);
    });
    test('ánh xạ mã lỗi của plugin', () async {
      const expected = {
        LocalAuthExceptionCode.userCanceled: AuthOutcome.cancelled,
        LocalAuthExceptionCode.systemCanceled: AuthOutcome.cancelled,
        LocalAuthExceptionCode.timeout: AuthOutcome.cancelled,
        LocalAuthExceptionCode.noCredentialsSet: AuthOutcome.unavailable,
        LocalAuthExceptionCode.noBiometricsEnrolled: AuthOutcome.unavailable,
        LocalAuthExceptionCode.noBiometricHardware: AuthOutcome.unavailable,
        LocalAuthExceptionCode.uiUnavailable: AuthOutcome.unavailable,
        LocalAuthExceptionCode.authInProgress: AuthOutcome.failed,
      };
      for (final e in expected.entries) {
        final a = FakeDeviceAuthenticator()..error = LocalAuthException(code: e.key);
        expect(await make(a).authenticate(AuthReason.unlockApp), e.value, reason: e.key.name);
      }
    });
    test('mã lỗi lạ hoặc lỗi bất ngờ: không bao giờ success (giữ khóa)', () async {
      for (final code in LocalAuthExceptionCode.values) {
        final a = FakeDeviceAuthenticator()..error = LocalAuthException(code: code);
        expect(await make(a).authenticate(AuthReason.unlockApp), isNot(AuthOutcome.success), reason: code.name);
      }
      final a = FakeDeviceAuthenticator()..error = StateError('x');
      expect(await make(a).authenticate(AuthReason.unlockApp), AuthOutcome.failed);
    });
    test('isSupported ném lỗi: unavailable', () async {
      final a = FakeDeviceAuthenticator()..supportedError = StateError('x');
      expect(await make(a).authenticate(AuthReason.unlockApp), AuthOutcome.unavailable);
    });
  });

  group('appLockServiceProvider', () {
    test('release: dịch vụ thật, không null, không phải bản giả', () {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true), deviceAuthenticatorProvider.overrideWithValue(FakeDeviceAuthenticator())]);
      addTearDown(c.dispose);
      final s = c.read(appLockServiceProvider);
      expect(s, isA<LocalAuthAppLockService>());
      expect(s, isNot(isA<FakeAppLockService>()));
    });
    test('release: bật khóa chạy được qua cổng giả và mở khóa cần xác thực thành công', () async {
      final a = FakeDeviceAuthenticator();
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true), deviceAuthenticatorProvider.overrideWithValue(a)]);
      addTearDown(c.dispose);
      expect(await c.read(appLockProvider.notifier).enable(), isTrue);
      expect(c.read(appLockProvider).available, isTrue);
    });
    test('debug/test: vẫn là bản giả', () {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false)]);
      addTearDown(c.dispose);
      expect(c.read(appLockServiceProvider), isA<FakeAppLockService>());
    });
  });
}

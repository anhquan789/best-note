import 'package:local_auth/local_auth.dart' show LocalAuthException, LocalAuthExceptionCode;

import 'app_lock.dart';

/// Cổng mỏng tới `local_auth` (sinh trắc học hoặc mật mã thiết bị), để logic ánh xạ kết quả test được không cần plugin.
abstract class DeviceAuthenticator {
  /// Thiết bị có thể xác thực không (có sinh trắc học đã đăng ký hoặc mật mã/PIN).
  Future<bool> isSupported();

  /// Hiện hộp thoại xác thực của hệ điều hành với [reason]; true nếu đúng. Ném `LocalAuthException` khi hủy/không dùng được.
  Future<bool> authenticate(String reason);
}

/// Mã lỗi của plugin → kết quả. Chỉ [AuthOutcome.success] mở khóa; mọi mã khác (kể cả mã mới sau này) đều giữ khóa.
AuthOutcome outcomeOfCode(LocalAuthExceptionCode code) => switch (code) {
      LocalAuthExceptionCode.userCanceled || LocalAuthExceptionCode.systemCanceled || LocalAuthExceptionCode.timeout => AuthOutcome.cancelled,
      LocalAuthExceptionCode.noCredentialsSet ||
      LocalAuthExceptionCode.noBiometricsEnrolled ||
      LocalAuthExceptionCode.noBiometricHardware ||
      LocalAuthExceptionCode.uiUnavailable => AuthOutcome.unavailable,
      _ => AuthOutcome.failed,
    };

/// Khóa ứng dụng thật cho bản release: xác thực bằng sinh trắc học/mật mã của thiết bị. [reasonText] lấy chữ theo ngôn ngữ đang chọn.
class LocalAuthAppLockService implements AppLockService {
  LocalAuthAppLockService(this.auth, {required this.reasonText});
  final DeviceAuthenticator auth;
  final String Function(AuthReason) reasonText;

  @override
  Future<AuthOutcome> authenticate(AuthReason reason) async {
    try {
      if (!await auth.isSupported()) return AuthOutcome.unavailable;
    } catch (_) {
      return AuthOutcome.unavailable;
    }
    try {
      return await auth.authenticate(reasonText(reason)) ? AuthOutcome.success : AuthOutcome.failed;
    } on LocalAuthException catch (e) {
      return outcomeOfCode(e.code);
    } catch (_) {
      return AuthOutcome.failed;
    }
  }
}

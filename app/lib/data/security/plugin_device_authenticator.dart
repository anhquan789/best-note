// coverage:ignore-file
// Lớp mỏng duy nhất gọi `local_auth` (cần thiết bị thật); logic nằm ở `local_auth_app_lock_service.dart`.
import 'package:local_auth/local_auth.dart';

import 'local_auth_app_lock_service.dart';

class PluginDeviceAuthenticator implements DeviceAuthenticator {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isSupported() => _auth.isDeviceSupported();

  // Không đặt biometricOnly: cho phép mật mã/PIN của thiết bị khi sinh trắc học lỗi (tránh khóa chết người dùng).
  @override
  Future<bool> authenticate(String reason) => _auth.authenticate(localizedReason: reason);
}

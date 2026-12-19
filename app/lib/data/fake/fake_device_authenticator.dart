import '../security/local_auth_app_lock_service.dart';

/// Cổng xác thực thiết bị giả (test): điều khiển được kết quả và lỗi.
class FakeDeviceAuthenticator implements DeviceAuthenticator {
  bool supported = true, result = true;
  Object? error, supportedError;
  final reasons = <String>[];

  @override
  Future<bool> isSupported() async {
    if (supportedError != null) throw supportedError!;
    return supported;
  }

  @override
  Future<bool> authenticate(String reason) async {
    if (error != null) throw error!;
    reasons.add(reason);
    return result;
  }
}

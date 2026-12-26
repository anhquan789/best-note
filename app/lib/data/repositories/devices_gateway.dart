import '../security/devices.dart';

enum DevicesFailure { offline, server }

class DevicesException implements Exception {
  const DevicesException(this.failure);
  final DevicesFailure failure;
  @override
  String toString() => 'DevicesException($failure)';
}

/// Cổng thiết bị đã đăng nhập. M4: bản thật dùng Firebase Auth/Functions (thu hồi phiên và token thông báo của máy đó).
abstract class DevicesGateway {
  Future<List<SignedInDevice>> list();
  Future<void> signOut(String deviceId);
  Future<void> signOutOthers();
}

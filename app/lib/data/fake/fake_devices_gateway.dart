import '../repositories/devices_gateway.dart';
import '../security/devices.dart';

/// Bản giả điều khiển được. Chỉ debug và test. Đặt [failure] để mô phỏng lỗi.
class FakeDevicesGateway implements DevicesGateway {
  FakeDevicesGateway({DateTime Function()? now}) : _now = now ?? DateTime.now {
    final n = _now().toUtc();
    _devices = [
      SignedInDevice(
        id: 'd-me',
        name: 'iPhone 17 Pro',
        platform: DevicePlatform.ios,
        lastActiveUtc: n,
        place: 'Hà Nội',
        isCurrent: true,
      ),
      SignedInDevice(
        id: 'd-ipad',
        name: 'iPad Air',
        platform: DevicePlatform.ios,
        lastActiveUtc: n.subtract(const Duration(hours: 3)),
        place: 'Hà Nội',
      ),
      SignedInDevice(
        id: 'd-pixel',
        name: 'Pixel 9',
        platform: DevicePlatform.android,
        lastActiveUtc: n.subtract(const Duration(days: 2)),
        place: 'Đà Nẵng',
      ),
    ];
  }
  final DateTime Function() _now;
  late List<SignedInDevice> _devices;
  DevicesFailure? failure;
  final List<String> signedOut = [];
  int signOutOthersCalls = 0;

  void _check() {
    final f = failure;
    if (f != null) throw DevicesException(f);
  }

  @override
  Future<List<SignedInDevice>> list() async {
    _check();
    return List.unmodifiable(_devices);
  }

  @override
  Future<void> signOut(String deviceId) async {
    _check();
    signedOut.add(deviceId);
    _devices = [
      for (final d in _devices)
        if (d.id != deviceId) d,
    ];
  }

  @override
  Future<void> signOutOthers() async {
    _check();
    signOutOthersCalls++;
    _devices = [
      for (final d in _devices)
        if (d.isCurrent) d,
    ];
  }
}

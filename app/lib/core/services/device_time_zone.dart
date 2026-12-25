import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Múi giờ IANA đang đặt trên máy. Bọc plugin để thay được trong test.
abstract class DeviceTimeZone {
  /// Null khi không đọc được; không ném.
  Future<String?> current();
}

/// Cài đặt thật bằng `flutter_timezone`. Plugin lỗi hoặc không có (test, nền tảng lạ) thì trả null.
class PluginDeviceTimeZone implements DeviceTimeZone {
  @override
  Future<String?> current() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {
      return null;
    }
  }
}

class FakeDeviceTimeZone implements DeviceTimeZone {
  FakeDeviceTimeZone(this.zone);
  String? zone;

  @override
  Future<String?> current() async => zone;
}

/// Múi giờ máy thật; test ghi đè bằng [FakeDeviceTimeZone].
final deviceTimeZoneProvider = Provider<DeviceTimeZone>((ref) => PluginDeviceTimeZone());

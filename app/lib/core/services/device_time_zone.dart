import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Múi giờ IANA đang đặt trên máy. Bọc plugin để thay được trong test.
abstract class DeviceTimeZone {
  /// Null khi không đọc được; không ném.
  Future<String?> current();
}

/// Nguồn biết độ lệch giờ hiện tại của máy, để dùng khi tên múi giờ không đọc được hoặc không hiểu (Q323). Đây là đồng hồ CỦA MÁY nên đọc
/// thẳng, không qua đồng hồ tiêm được của app.
abstract class DeviceOffset {
  /// Độ lệch so với UTC của máy lúc này; null khi không biết.
  Duration? currentOffset();

  /// Thời điểm đang xét độ lệch.
  DateTime nowUtc();
}

/// Cài đặt thật bằng `flutter_timezone`. Plugin lỗi hoặc không có (test, nền tảng lạ) thì trả null.
class PluginDeviceTimeZone implements DeviceTimeZone, DeviceOffset {
  bool _missing = false;

  @override
  Future<String?> current() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } on MissingPluginException {
      _missing = true;
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Không có plugin thì không phải môi trường máy thật: không đoán.
  @override
  Duration? currentOffset() => _missing ? null : DateTime.now().timeZoneOffset;

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

class FakeDeviceTimeZone implements DeviceTimeZone, DeviceOffset {
  FakeDeviceTimeZone(this.zone, {this.offset});
  String? zone;
  Duration? offset;
  DateTime? at;

  @override
  Future<String?> current() async => zone;

  @override
  Duration? currentOffset() => offset;

  @override
  DateTime nowUtc() => at ?? DateTime.now().toUtc();
}

/// Múi giờ máy thật; test ghi đè bằng [FakeDeviceTimeZone].
final deviceTimeZoneProvider = Provider<DeviceTimeZone>((ref) => PluginDeviceTimeZone());

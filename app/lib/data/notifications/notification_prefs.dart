/// Các loại thông báo người dùng bật/tắt (SCR-SET-NOTIF).
enum NotifyKind { invited, changed, reminder, mention, task, reply }

/// Cách thông báo được chuyển tới người dùng: không báo, chỉ vào danh sách (yên lặng), hoặc báo đầy đủ.
enum Delivery { none, silent, alert }

/// Giờ yên lặng: giờ bắt đầu/kết thúc theo bội nửa giờ trong ngày (0–23.5), có thể qua nửa đêm.
class QuietHours {
  const QuietHours({this.enabled = true, this.start = 22, this.end = 7});
  final bool enabled;
  final double start, end;

  bool contains(DateTime local) => throw UnimplementedError();
}

class NotificationPrefs {
  const NotificationPrefs({this.kinds = const {}, this.quiet = const QuietHours()});
  final Map<NotifyKind, bool> kinds;
  final QuietHours quiet;

  bool isOn(NotifyKind k) => throw UnimplementedError();
  NotificationPrefs withKind(NotifyKind k, bool on) => throw UnimplementedError();
  NotificationPrefs withQuiet(QuietHours q) => throw UnimplementedError();
  Delivery deliveryFor(NotifyKind k, DateTime local) => throw UnimplementedError();
  String toJsonString() => throw UnimplementedError();
  static NotificationPrefs tryParse(String? s) => throw UnimplementedError();
}

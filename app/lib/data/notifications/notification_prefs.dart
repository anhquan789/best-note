import 'dart:convert';

/// Các loại thông báo người dùng bật/tắt (SCR-SET-NOTIF).
enum NotifyKind { invited, changed, reminder, mention, task, reply }

/// Cách thông báo được chuyển tới người dùng: không báo, chỉ vào danh sách (yên lặng), hoặc báo đầy đủ.
enum Delivery { none, silent, alert }

double _snap(num v) => ((v.clamp(0, 23.5) * 2).round() / 2).toDouble();

/// Giờ yên lặng: giờ bắt đầu/kết thúc theo bội nửa giờ trong ngày (0–23.5), có thể qua nửa đêm. Khoảng nửa mở [bắt đầu, kết thúc).
class QuietHours {
  const QuietHours({this.enabled = true, this.start = 22, this.end = 7});
  final bool enabled;
  final double start, end;

  /// [local] là giờ địa phương của người dùng. Bắt đầu = kết thúc nghĩa là không có khoảng yên lặng.
  bool contains(DateTime local) {
    if (!enabled || start == end) return false;
    final t = local.hour + local.minute / 60;
    return start < end ? (t >= start && t < end) : (t >= start || t < end);
  }
}

/// Lựa chọn thông báo: bật/tắt từng loại (mặc định bật hết) + giờ yên lặng. Bất biến.
class NotificationPrefs {
  const NotificationPrefs({this.kinds = const {}, this.quiet = const QuietHours()});
  final Map<NotifyKind, bool> kinds;
  final QuietHours quiet;

  bool isOn(NotifyKind k) => kinds[k] ?? true;

  NotificationPrefs withKind(NotifyKind k, bool on) => NotificationPrefs(kinds: {...kinds, k: on}, quiet: quiet);

  NotificationPrefs withQuiet(QuietHours q) => NotificationPrefs(kinds: kinds, quiet: QuietHours(enabled: q.enabled, start: _snap(q.start), end: _snap(q.end)));

  /// Loại tắt thì không báo (thắng giờ yên lặng); trong giờ yên lặng thì vẫn vào danh sách nhưng không âm thanh/rung.
  Delivery deliveryFor(NotifyKind k, DateTime local) {
    if (!isOn(k)) return Delivery.none;
    return quiet.contains(local) ? Delivery.silent : Delivery.alert;
  }

  String toJsonString() => jsonEncode({
        'kinds': {for (final e in kinds.entries) e.key.name: e.value},
        'quiet': {'enabled': quiet.enabled, 'start': quiet.start, 'end': quiet.end},
      });

  /// Đọc khoan dung: dữ liệu hỏng/sai kiểu/loại lạ thì dùng mặc định; giờ ngoài khoảng được kẹp.
  static NotificationPrefs tryParse(String? s) {
    if (s == null) return const NotificationPrefs();
    try {
      final v = jsonDecode(s);
      if (v is! Map) return const NotificationPrefs();
      final kinds = <NotifyKind, bool>{};
      final k = v['kinds'];
      if (k is Map) {
        for (final kind in NotifyKind.values) {
          final x = k[kind.name];
          if (x is bool) kinds[kind] = x;
        }
      }
      var quiet = const QuietHours();
      final q = v['quiet'];
      if (q is Map) {
        final st = q['start'], en = q['end'], on = q['enabled'];
        quiet = QuietHours(enabled: on is bool ? on : true, start: st is num ? _snap(st) : 22, end: en is num ? _snap(en) : 7);
      }
      return NotificationPrefs(kinds: kinds, quiet: quiet);
    } catch (_) {
      return const NotificationPrefs();
    }
  }
}

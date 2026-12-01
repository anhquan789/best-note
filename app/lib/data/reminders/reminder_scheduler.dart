import 'reminder.dart';

/// Bộ lập lịch thông báo của hệ điều hành, bọc sau giao diện này để thay được trong test (bản thật: `flutter_local_notifications`).
abstract class ReminderScheduler {
  /// Id các lần nhắc đang chờ (kể cả còn sót từ phiên chạy trước).
  Future<Set<String>> pendingIds();
  Future<void> schedule(Reminder r);
  Future<void> cancel(String id);
}

class ReminderSyncResult {
  const ReminderSyncResult({required this.scheduled, required this.cancelled, required this.failed});
  final int scheduled, cancelled;

  /// Id lần nhắc không lập/hủy được (lần đồng bộ sau sẽ thử lại vì trạng thái chưa khớp).
  final List<String> failed;
}

/// Đưa danh sách lần nhắc đang chờ của hệ điều hành về đúng [desired]: HỦY trước (giải phóng chỗ cho giới hạn số thông báo), rồi lập mới.
/// Idempotent (chạy lại với cùng danh sách thì không làm gì); lỗi một lần nhắc không chặn các lần khác.
Future<ReminderSyncResult> syncReminders(ReminderScheduler scheduler, List<Reminder> desired) async {
  final pending = await scheduler.pendingIds();
  final want = {for (final r in desired) r.id: r};
  final failed = <String>[];
  var cancelled = 0, scheduled = 0;
  for (final id in pending.where((id) => !want.containsKey(id))) {
    try {
      await scheduler.cancel(id);
      cancelled++;
    } catch (_) {
      failed.add(id);
    }
  }
  for (final r in desired.where((r) => !pending.contains(r.id))) {
    try {
      await scheduler.schedule(r);
      scheduled++;
    } catch (_) {
      failed.add(r.id);
    }
  }
  return ReminderSyncResult(scheduled: scheduled, cancelled: cancelled, failed: failed);
}

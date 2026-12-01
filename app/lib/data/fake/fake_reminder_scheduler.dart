import '../reminders/reminder.dart';
import '../reminders/reminder_scheduler.dart';

/// Bộ lập lịch giả: giữ lần nhắc trong bộ nhớ, ghi nhật ký thao tác, có thể giả lập lỗi theo id (test và debug).
class FakeReminderScheduler implements ReminderScheduler {
  final _items = <String, Reminder>{};
  final log = <String>[];
  final failScheduleFor = <String>{}, failCancelFor = <String>{};

  List<Reminder> get scheduledReminders => _items.values.toList();

  @override
  Future<Set<String>> pendingIds() async => _items.keys.toSet();

  @override
  Future<void> schedule(Reminder r) async {
    if (failScheduleFor.contains(r.id)) throw StateError('không lập lịch được ${r.id}');
    _items[r.id] = r;
    log.add('schedule ${r.id}');
  }

  @override
  Future<void> cancel(String id) async {
    if (failCancelFor.contains(id)) throw StateError('không hủy được $id');
    _items.remove(id);
    log.add('cancel $id');
  }
}

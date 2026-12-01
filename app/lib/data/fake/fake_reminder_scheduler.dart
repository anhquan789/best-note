import '../reminders/reminder.dart';
import '../reminders/reminder_scheduler.dart';

class FakeReminderScheduler implements ReminderScheduler {
  final log = <String>[];
  final failScheduleFor = <String>{}, failCancelFor = <String>{};
  @override
  Future<Set<String>> pendingIds() => throw UnimplementedError();
  @override
  Future<void> schedule(Reminder r) => throw UnimplementedError();
  @override
  Future<void> cancel(String id) => throw UnimplementedError();
}

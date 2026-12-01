import 'reminder.dart';

abstract class ReminderScheduler {
  Future<Set<String>> pendingIds();
  Future<void> schedule(Reminder r);
  Future<void> cancel(String id);
}

class ReminderSyncResult {
  const ReminderSyncResult({required this.scheduled, required this.cancelled, required this.failed});
  final int scheduled, cancelled;
  final List<String> failed;
}

Future<ReminderSyncResult> syncReminders(ReminderScheduler scheduler, List<Reminder> desired) => throw UnimplementedError();

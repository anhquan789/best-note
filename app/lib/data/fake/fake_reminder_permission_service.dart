import '../reminders/reminder_permission.dart';

class FakeReminderPermissionService implements ReminderPermissionService {
  FakeReminderPermissionService(this.current, {this.onRequest, this.afterSettings, this.requestThrows = false, this.statusThrows = false});
  ReminderPermission current;
  final ReminderPermission? onRequest, afterSettings;
  final bool requestThrows, statusThrows;
  int requestCalls = 0, openSettingsCalls = 0;
  @override
  Future<ReminderPermission> status() => throw UnimplementedError();
  @override
  Future<ReminderPermission> request() => throw UnimplementedError();
  @override
  Future<void> openSettings() => throw UnimplementedError();
}

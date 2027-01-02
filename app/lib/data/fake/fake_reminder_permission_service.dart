import '../reminders/reminder_permission.dart';

/// Dịch vụ quyền giả điều khiển được (test và debug): [onRequest] là kết quả của hộp thoại hệ điều hành, [afterSettings] là trạng thái sau khi vào Cài đặt.
class FakeReminderPermissionService implements ReminderPermissionService, SimulatedPromptService {
  FakeReminderPermissionService(this.current, {this.onRequest, this.afterSettings, this.requestThrows = false, this.statusThrows = false, this.interactive = false});
  ReminderPermission current;
  final ReminderPermission? onRequest, afterSettings;
  final bool requestThrows, statusThrows;

  /// Bản debug: giao diện hiện hộp thoại hệ điều hành MÔ PHỎNG (SCR-NOTIF-OSPROMPT) và để người dùng chọn kết quả.
  @override
  final bool interactive;
  ReminderPermission? _next;

  @override
  void answerNext(ReminderPermission result) => _next = result;
  int requestCalls = 0, openSettingsCalls = 0;

  @override
  Future<ReminderPermission> status() async {
    if (statusThrows) throw StateError('không đọc được quyền');
    return current;
  }

  @override
  Future<ReminderPermission> request() async {
    requestCalls++;
    if (requestThrows) throw StateError('lỗi hộp thoại quyền');
    final answer = _next ?? onRequest ?? current;
    _next = null;
    return current = answer;
  }

  @override
  Future<void> openSettings() async {
    openSettingsCalls++;
    if (afterSettings != null) current = afterSettings!;
  }
}

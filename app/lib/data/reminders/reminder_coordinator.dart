import '../models/calendar_event.dart';
import '../models/day_task.dart';
import 'event_reminders.dart';
import 'reminder_permission.dart';
import 'reminder_scheduler.dart';

/// Điều phối nhắc hẹn: kiểm quyền rồi đưa lịch nhắc của hệ điều hành về đúng kế hoạch tính từ các sự kiện.
class ReminderCoordinator {
  ReminderCoordinator({required this.scheduler, required this.gate});
  final ReminderScheduler scheduler;
  final ReminderPermissionGate gate;

  int _generation = 0;
  Future<void> _tail = Future.value();

  /// Đồng bộ lịch nhắc với [events]. Các lần gọi xếp hàng nên không bao giờ xen kẽ trên bộ lập lịch; nếu đã có lần gọi MỚI HƠN
  /// đang chờ thì lần cũ bỏ qua (kết quả null) vì danh sách mới nhất mới là sự thật.
  /// null cũng có nghĩa chưa có quyền (không chạm bộ lập lịch).
  Future<ReminderSyncResult?> sync(List<CalendarEvent> events, {List<DayTask> tasks = const [], required DateTime now, required String viewerTz, int limit = 60}) {
    final mine = ++_generation;
    final run = _tail.then((_) async {
      if (mine != _generation) return null;
      if (await gate.check() != GateOutcome.granted) return null;
      return syncReminders(scheduler, planEventReminders(events, now: now, viewerTz: viewerTz, limit: limit));
    });
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<GateOutcome> permission() => gate.check();
  Future<GateOutcome> requestAfterPrimer() => gate.requestAfterPrimer();
  Future<GateOutcome> openSettings() => gate.openSettingsAndRecheck();
}

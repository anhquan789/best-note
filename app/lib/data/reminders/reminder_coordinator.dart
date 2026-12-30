import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../notifications/notification_prefs.dart';
import 'event_reminders.dart';
import 'quiet_hours_plan.dart';
import 'reminder.dart';

import 'reminder_permission.dart';
import 'reminder_scheduler.dart';
import 'task_reminders.dart';

/// Điều phối nhắc hẹn: kiểm quyền rồi đưa lịch nhắc của hệ điều hành về đúng kế hoạch tính từ các sự kiện.
class ReminderCoordinator {
  ReminderCoordinator({required this.scheduler, required this.gate, this.onGranted});
  final ReminderScheduler scheduler;
  final ReminderPermissionGate gate;

  /// Gọi khi một lần xin quyền (hay vào Cài đặt) kết thúc với quyền đã cấp: nhắc đặt từ trước phải được lập lịch.
  final void Function()? onGranted;

  int _generation = 0;
  Future<void> _tail = Future.value();

  /// Đồng bộ lịch nhắc với [events]. Các lần gọi xếp hàng nên không bao giờ xen kẽ trên bộ lập lịch; nếu đã có lần gọi MỚI HƠN
  /// đang chờ thì lần cũ bỏ qua (kết quả null) vì danh sách mới nhất mới là sự thật.
  /// null cũng có nghĩa chưa có quyền (không chạm bộ lập lịch).
  Future<ReminderSyncResult?> sync(List<CalendarEvent> events, {List<DayTask> tasks = const [], required DateTime now, required String viewerTz, int limit = 60, NotificationPrefs? prefs, Set<String> hiddenNoteIds = const {}, AppLocalizations? l10n, Map<String, String> workspaceOf = const {}}) {
    final mine = ++_generation;
    final run = _tail.then((_) async {
      if (mine != _generation) return null;
      if (await gate.check() != GateOutcome.granted) return null;
      return syncReminders(scheduler, planAllReminders(events, tasks, now: now, viewerTz: viewerTz, limit: limit, prefs: prefs, hiddenNoteIds: hiddenNoteIds, l10n: l10n, workspaceOf: workspaceOf));
    });
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<GateOutcome> permission() => gate.check();
  Future<GateOutcome> requestAfterPrimer() => _told(gate.requestAfterPrimer());
  Future<GateOutcome> openSettings() => _told(gate.openSettingsAndRecheck());

  Future<GateOutcome> _told(Future<GateOutcome> outcome) async {
    final o = await outcome;
    if (o == GateOutcome.granted) onGranted?.call();
    return o;
  }
}

/// Kế hoạch chung cho sự kiện và việc có hạn: sắp theo giờ nhắc (hòa thì theo id), giữ [limit] lần gần nhất
/// (hệ điều hành giới hạn tổng số thông báo đang chờ).
List<Reminder> planAllReminders(List<CalendarEvent> events, List<DayTask> tasks, {required DateTime now, required String viewerTz, int limit = 60, NotificationPrefs? prefs, Set<String> hiddenNoteIds = const {}, AppLocalizations? l10n, Map<String, String> workspaceOf = const {}}) {
  // Việc trong ghi chú khóa + ẩn xem trước: giữ giờ nhắc nhưng thay tiêu đề bằng câu chung (tiêu đề việc là nội dung ghi chú).
  // Tiêu đề thay thế (nội dung việc là nội dung ghi chú nên không đưa ra thông báo của hệ điều hành), theo ngôn ngữ đang chọn.
  final lockedTitle = (l10n ?? viLocalizations()).reminderLockedTitle;
  final safeTasks = [for (final t in tasks) t.noteId.isNotEmpty && hiddenNoteIds.contains(t.noteId) ? t.copyWith(title: lockedTitle) : t];
  var all = [...planEventReminders(events, now: now, viewerTz: viewerTz, limit: limit), ...planTaskReminders(safeTasks, now: now, viewerTz: viewerTz, limit: limit)];
  if (prefs != null) {
    final natural = {for (final r in all) r.id: r.fireAtUtc};
    all = [for (final r in applyNotificationPrefs(all, prefs, viewerTz: viewerTz)) r.fireAtUtc == natural[r.id] ? r : r.keyedByFireTime()];
  }
  all.sort((a, b) {
    final c = a.fireAtUtc.compareTo(b.fireAtUtc);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return [for (final r in all.take(limit)) workspaceOf[r.eventId] == null ? r : r.withWorkspace(workspaceOf[r.eventId])];
}

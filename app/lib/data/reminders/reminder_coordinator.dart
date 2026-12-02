import '../models/calendar_event.dart';
import 'reminder_permission.dart';
import 'reminder_scheduler.dart';

/// Điều phối nhắc hẹn: kiểm quyền rồi đưa lịch nhắc của hệ điều hành về đúng kế hoạch tính từ các sự kiện.
class ReminderCoordinator {
  ReminderCoordinator({required this.scheduler, required this.gate});
  final ReminderScheduler scheduler;
  final ReminderPermissionGate gate;

  /// Đồng bộ lịch nhắc với [events]. null = chưa có quyền (không chạm bộ lập lịch) hoặc bị lần đồng bộ sau thay thế.
  Future<ReminderSyncResult?> sync(List<CalendarEvent> events, {required DateTime now, required String viewerTz, int limit = 60}) => throw UnimplementedError();

  Future<GateOutcome> permission() => throw UnimplementedError();
  Future<GateOutcome> requestAfterPrimer() => throw UnimplementedError();
  Future<GateOutcome> openSettings() => throw UnimplementedError();
}

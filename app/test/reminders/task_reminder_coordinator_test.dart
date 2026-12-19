import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
final now = DateTime.utc(2026, 11, 20, 8);

CalendarEvent ev(String id) => CalendarEvent.timed(id: id, title: 'Họp $id', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: vn, reminders: const [10]);
DayTask task(String id, {int? remind = 15, int day = 22}) => DayTask.timed(id: id, title: 'Việc $id', dueUtc: DateTime.utc(2026, 11, day, 3), tz: vn, remindMinutes: remind);

/// Nhắc việc có hạn dùng chung bộ lập lịch và cùng cổng quyền với nhắc sự kiện.
void main() {
  late FakeReminderScheduler scheduler;
  ReminderCoordinator make(ReminderPermission p) {
    scheduler = FakeReminderScheduler();
    return ReminderCoordinator(scheduler: scheduler, gate: ReminderPermissionGate(FakeReminderPermissionService(p)));
  }

  test('đã cấp quyền: lập lịch cả nhắc sự kiện lẫn nhắc việc', () async {
    final c = make(ReminderPermission.granted);
    await c.sync([ev('a')], tasks: [task('t1'), task('t2', remind: null)], now: now, viewerTz: vn);
    expect(scheduler.scheduledReminders.map((r) => r.eventId).toSet(), {'a', 'task:t1'});
  });

  test('chưa cấp quyền: không lập lịch gì, kể cả nhắc việc', () async {
    for (final p in [ReminderPermission.notDetermined, ReminderPermission.denied, ReminderPermission.permanentlyDenied]) {
      final c = make(p);
      final r = await c.sync(const [], tasks: [task('t1')], now: now, viewerTz: vn);
      expect(r, isNull, reason: '$p');
      expect(scheduler.scheduledReminders, isEmpty, reason: '$p');
    }
  });

  test('đổi mức nhắc hoặc đánh dấu xong thì hủy lời nhắc cũ', () async {
    final c = make(ReminderPermission.granted);
    await c.sync(const [], tasks: [task('t1', remind: 15)], now: now, viewerTz: vn);
    await c.sync(const [], tasks: [task('t1', remind: 60)], now: now, viewerTz: vn);
    expect(scheduler.scheduledReminders.map((r) => (r.eventId, r.minutesBefore)).toList(), [('task:t1', 60)]);
    await c.sync(const [], tasks: [task('t1', remind: 60).copyWith(done: true)], now: now, viewerTz: vn);
    expect(scheduler.scheduledReminders, isEmpty);
  });

  test('chạy lại cùng dữ liệu không làm gì (idempotent); sự kiện và việc cùng giữ giới hạn chung', () async {
    final c = make(ReminderPermission.granted);
    await c.sync([ev('a')], tasks: [task('t1')], now: now, viewerTz: vn);
    final r = await c.sync([ev('a')], tasks: [task('t1')], now: now, viewerTz: vn);
    expect((r!.scheduled, r.cancelled), (0, 0));
    final many = [for (var i = 0; i < 10; i++) task('m$i', day: 23 + i % 5)];
    await c.sync([ev('a')], tasks: many, now: now, viewerTz: vn, limit: 4);
    expect(scheduler.scheduledReminders, hasLength(4));
  });
}

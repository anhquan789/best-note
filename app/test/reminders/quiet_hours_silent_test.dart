// Q407: giờ yên lặng chỉ làm lời nhắc im lặng (không tiếng, không rung), không dời và không bỏ (theo prototype notif-settings.html).
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/reminders/flutter_notifications_gateway.dart';
import 'package:best_note/data/reminders/local_notifications.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
DateTime at(int d, int h, [int m = 0]) => utcFromWall(DateTime(2026, 12, d, h, m), vn);
CalendarEvent event(String id, DateTime start) => CalendarEvent.timed(id: id, title: id, startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: vn, reminders: const [15]);

const loud = NotificationPrefs(quiet: QuietHours(enabled: false));
const quiet = NotificationPrefs(); // 22:00–07:00

void main() {
  test('nhắc rơi vào giờ yên lặng giữ đúng giờ đã đặt và im lặng; không nhắc nào bị bỏ', () {
    final events = [event('dem', at(11, 1, 2)), event('sang-som', at(11, 6, 30)), event('trua', at(11, 12))];
    final plan = planAllReminders(events, const [], now: at(10, 20), viewerTz: vn, prefs: quiet);
    expect({for (final r in plan) r.eventId: (r.fireAtUtc, r.silent)}, {
      'dem': (at(11, 0, 47), true),
      'sang-som': (at(11, 6, 15), true),
      'trua': (at(11, 11, 45), false),
    });
  });

  test('loại "lời nhắc" tắt thì vẫn không có nhắc nào', () {
    final plan = planAllReminders([event('dem', at(11, 1))], const [], now: at(10, 20), viewerTz: vn, prefs: quiet.withKind(NotifyKind.reminder, false));
    expect(plan, isEmpty);
  });

  test('bật, tắt giờ yên lặng thì nhắc đang chờ được đặt lại đúng kiểu, không trùng; nhắc đã dời từ bản cũ được thay', () async {
    final gateway = FakeNotificationsGateway();
    final scheduler = LocalNotificationScheduler(gateway);
    final c = ReminderCoordinator(scheduler: scheduler, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)));
    final events = [event('dem', at(11, 1))];
    Future<void> sync(NotificationPrefs p) => c.sync(events, now: at(10, 20), viewerTz: vn, prefs: p);

    await scheduler.schedule(Reminder(eventId: 'dem', title: 'dem', occurrenceStartUtc: at(11, 1), fireAtUtc: at(11, 7), minutesBefore: 15, idOverride: 'dem@cu@q123'));
    for (final (prefs, silent) in [(quiet, true), (loud, false), (quiet, true)]) {
      await sync(prefs);
      expect(gateway.scheduled.map((n) => (n.fireAtUtc, n.silent)), [(at(11, 0, 45), silent)]);
    }
  });

  test('thông báo im lặng dùng kênh Android riêng không âm thanh, không rung; iOS không phát tiếng', () {
    final s = reminderNotificationDetails(silent: true), l = reminderNotificationDetails(silent: false);
    expect(s.android!.channelId, isNot(l.android!.channelId), reason: 'âm thanh của kênh Android không đổi được sau khi tạo');
    expect([s.android!.playSound, s.android!.enableVibration, s.android!.silent, s.android!.importance], [false, false, true, Importance.low]);
    expect([l.android!.playSound, l.android!.enableVibration, l.android!.silent, l.android!.importance], [true, true, false, Importance.high]);
    expect([s.iOS!.presentSound, l.iOS!.presentSound], [false, true]);
  });
}

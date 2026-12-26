import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/reminders/task_reminders.dart';
import 'package:flutter_test/flutter_test.dart';

const tz = 'Asia/Ho_Chi_Minh'; // UTC+7, không đổi giờ mùa hè

DayTask timed(String id, DateTime dueUtc, {int? remind, bool done = false, String title = 'Việc'}) => DayTask.timed(id: id, title: title, dueUtc: dueUtc, tz: tz, remindMinutes: remind, done: done);
DayTask dated(String id, DateTime day, {int? remind, bool done = false}) => DayTask.dated(id: id, title: 'Việc $id', dueDate: day, remindMinutes: remind, done: done);

void main() {
  final now = DateTime.utc(2026, 12, 4, 0); // 07:00 giờ Việt Nam

  test('mức nhắc chọn được là 0, 15, 60 phút', () => expect(taskRemindOptions, [0, 15, 60]));

  group('normalizeTaskRemind', () {
    test('giữ mức hợp lệ', () {
      for (final m in taskRemindOptions) {
        expect(normalizeTaskRemind(m), m);
      }
    });
    test('null, âm hoặc mức lạ thì không nhắc', () {
      expect(normalizeTaskRemind(null), isNull);
      expect(normalizeTaskRemind(-5), isNull);
      expect(normalizeTaskRemind(7), isNull);
      expect(normalizeTaskRemind(1440), isNull);
    });
  });

  group('taskDueState', () {
    final today = DateTime(2026, 12, 4);
    test('không có việc thì none', () => expect(taskDueState(null, today: today, viewerTz: tz), TaskDueState.none));
    test('đã xong thì done dù quá hạn', () => expect(taskDueState(dated('a', DateTime.utc(2026, 12, 1), done: true), today: today, viewerTz: tz), TaskDueState.done));
    test('hạn trước hôm nay là overdue', () => expect(taskDueState(dated('a', DateTime.utc(2026, 12, 3)), today: today, viewerTz: tz), TaskDueState.overdue));
    test('hạn hôm nay là today (kể cả việc có giờ đã qua giờ)', () {
      expect(taskDueState(dated('a', DateTime.utc(2026, 12, 4)), today: today, viewerTz: tz), TaskDueState.today);
      expect(taskDueState(timed('b', DateTime.utc(2026, 12, 4, 1)), today: today, viewerTz: tz), TaskDueState.today);
    });
    test('hạn sau hôm nay là upcoming', () => expect(taskDueState(dated('a', DateTime.utc(2026, 12, 5)), today: today, viewerTz: tz), TaskDueState.upcoming));
    test('việc có giờ: ngày tính theo múi giờ người xem', () {
      // 18:00 UTC ngày 3 = 01:00 ngày 4 giờ Việt Nam → hôm nay.
      expect(taskDueState(timed('a', DateTime.utc(2026, 12, 3, 18)), today: today, viewerTz: tz), TaskDueState.today);
    });
  });

  group('taskReminder', () {
    test('không đặt mức nhắc thì không nhắc', () => expect(taskReminder(timed('a', DateTime.utc(2026, 12, 5, 3)), viewerTz: tz), isNull));
    test('việc đã xong thì không nhắc', () => expect(taskReminder(timed('a', DateTime.utc(2026, 12, 5, 3), remind: 0, done: true), viewerTz: tz), isNull));
    test('việc có giờ: nhắc trước hạn đúng số phút', () {
      final due = DateTime.utc(2026, 12, 5, 3);
      expect(taskReminder(timed('a', due, remind: 0), viewerTz: tz)!.fireAtUtc, due);
      expect(taskReminder(timed('a', due, remind: 15), viewerTz: tz)!.fireAtUtc, due.subtract(const Duration(minutes: 15)));
      expect(taskReminder(timed('a', due, remind: 60), viewerTz: tz)!.fireAtUtc, due.subtract(const Duration(hours: 1)));
    });
    test('việc chỉ có ngày: tính từ giờ cả ngày (09:00 giờ người xem)', () {
      // 09:00 giờ Việt Nam = 02:00 UTC.
      expect(taskReminder(dated('a', DateTime.utc(2026, 12, 6), remind: 0), viewerTz: tz)!.fireAtUtc, DateTime.utc(2026, 12, 6, 2));
      expect(taskReminder(dated('a', DateTime.utc(2026, 12, 6), remind: 60), viewerTz: tz)!.fireAtUtc, DateTime.utc(2026, 12, 6, 1));
    });
    test('lời nhắc mang tiêu đề việc và có id ổn định, đổi mức hoặc tiêu đề thì id đổi, không đụng id sự kiện', () {
      final due = DateTime.utc(2026, 12, 5, 3);
      final a = taskReminder(timed('t1', due, remind: 15), viewerTz: tz)!;
      expect(a.title, 'Việc');
      expect(a.id, taskReminder(timed('t1', due, remind: 15), viewerTz: tz)!.id);
      expect(a.id, isNot(taskReminder(timed('t1', due, remind: 60), viewerTz: tz)!.id));
      expect(a.id, isNot(taskReminder(timed('t1', due, remind: 15, title: 'Khác'), viewerTz: tz)!.id));
      expect(a.eventId, startsWith('task:'));
    });
  });

  group('planTaskReminders', () {
    test('chỉ nhắc tương lai nghiêm ngặt: giờ nhắc bằng hoặc trước now bị bỏ', () {
      final tasks = [
        timed('past', DateTime.utc(2026, 12, 3, 3), remind: 0),
        timed('equal', now, remind: 0),
        timed('future', DateTime.utc(2026, 12, 4, 3), remind: 0),
      ];
      expect(planTaskReminders(tasks, now: now, viewerTz: tz).map((r) => r.eventId).toList(), ['task:future']);
    });
    test('bỏ việc quá chân trời, việc xong, việc không nhắc', () {
      final tasks = [
        timed('far', DateTime.utc(2027, 3, 1), remind: 0),
        timed('done', DateTime.utc(2026, 12, 5), remind: 0, done: true),
        timed('none', DateTime.utc(2026, 12, 5)),
        timed('ok', DateTime.utc(2026, 12, 5), remind: 0),
      ];
      expect(planTaskReminders(tasks, now: now, viewerTz: tz).map((r) => r.eventId).toList(), ['task:ok']);
    });
    test('sắp theo giờ nhắc rồi id; giữ limit lần gần nhất', () {
      final tasks = [
        timed('c', DateTime.utc(2026, 12, 7), remind: 0),
        timed('a', DateTime.utc(2026, 12, 5), remind: 0),
        timed('b', DateTime.utc(2026, 12, 5), remind: 0),
      ];
      expect(planTaskReminders(tasks, now: now, viewerTz: tz).map((r) => r.eventId).toList(), ['task:a', 'task:b', 'task:c']);
      expect(planTaskReminders(tasks, now: now, viewerTz: tz, limit: 2).map((r) => r.eventId).toList(), ['task:a', 'task:b']);
    });
    test('danh sách rỗng thì rỗng', () => expect(planTaskReminders(const [], now: now, viewerTz: tz), isEmpty));
  });
}

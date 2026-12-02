import 'package:best_note/data/calendar/event_time.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/reminders/event_reminders.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
final _s = DateTime.utc(2026, 11, 21, 2); // 09:00 giờ Việt Nam
final now = DateTime.utc(2026, 11, 20, 8);

CalendarEvent timed({String id = 'a', List<int> reminders = const [], DateTime? start, String? rrule, List<DateTime> ex = const []}) {
  final s = start ?? _s;
  return CalendarEvent.timed(id: id, title: 'Họp $id', startUtc: s, endUtc: s.add(const Duration(hours: 1)), tz: vn, reminders: reminders, rrule: rrule, exdates: ex, revision: 2);
}

CalendarEvent allDay({List<int> reminders = const []}) => CalendarEvent.allDay(id: 'd', title: 'Sinh nhật', startDate: DateTime.utc(2026, 11, 22), reminders: reminders);

void main() {
  group('mô hình', () {
    test('mặc định không có lời nhắc; hai dạng mang lời nhắc; copyWith đổi/giữ', () {
      expect(timed().reminders, isEmpty);
      expect(timed(reminders: [10, 60]).reminders, [10, 60]);
      expect(allDay(reminders: [0]).reminders, [0]);
      final e = timed(reminders: [10]);
      expect(e.copyWith(title: 'x').reminders, [10]);
      expect(e.copyWith(reminders: const [5, 30]).reminders, [5, 30]);
      expect(e.copyWith(reminders: const []).reminders, isEmpty);
      expect(allDay(reminders: [0]).copyWith(reminders: const [60]).reminders, [60]);
      expect(allDay(reminders: [0]).copyWith(title: 'y').reminders, [0]);
    });
    test('một lần xảy ra mang lời nhắc của chuỗi', () {
      final o = timed(reminders: [10], rrule: 'FREQ=WEEKLY').asOccurrence(DateTime.utc(2026, 11, 28, 2));
      expect(o.reminders, [10]);
    });
    test('đổi múi giờ và sửa theo phạm vi giữ/áp dụng lời nhắc', () {
      expect(changeEventTimeZone(timed(reminders: [10, 60]), 'Asia/Tokyo').event.reminders, [10, 60]);
      final series = timed(reminders: [10], rrule: 'FREQ=WEEKLY;COUNT=8');
      final at = DateTime.utc(2026, 11, 28, 2);
      CalendarEvent edited() => CalendarEvent.timed(id: 'a', title: 'Họp a', startUtc: at, endUtc: at.add(const Duration(hours: 1)), tz: vn, rrule: series.rrule, reminders: const [5, 1440], revision: 2);
      var n = 0;
      String newId() => 'n${n++}';
      expect(applyScopedEdit(series, at, edited(), EditScope.thisOnly, newId: newId).upserts.firstWhere((e) => e.id == 'n0').reminders, [5, 1440]);
      expect(applyScopedEdit(series, at, edited(), EditScope.thisOnly, newId: newId).upserts.firstWhere((e) => e.id == 'a').reminders, [10]);
      expect(applyScopedEdit(series, at, edited(), EditScope.all, newId: newId).upserts.single.reminders, [5, 1440]);
      final fut = applyScopedEdit(series, at, edited(), EditScope.thisAndFollowing, newId: newId);
      expect(fut.upserts.firstWhere((e) => e.id == 'a').reminders, [10]);
      expect(fut.upserts.firstWhere((e) => e.id != 'a').reminders, [5, 1440]);
    });
    test('sửa tất cả của sự kiện cả ngày áp dụng lời nhắc mới', () {
      final s = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 11, 2), rrule: 'FREQ=DAILY;COUNT=5', reminders: const [0]);
      final e = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 11, 3), rrule: 'FREQ=DAILY;COUNT=5', reminders: const [60, 1440]);
      expect(applyScopedEdit(s, DateTime.utc(2026, 11, 3), e, EditScope.all, newId: () => 'z').upserts.single.reminders, [60, 1440]);
    });
    test('payload đồng bộ có reminders', () {
      expect(eventPayload(timed(reminders: [10, 60]))['reminders'], [10, 60]);
      expect(eventPayload(timed())['reminders'], isEmpty);
    });
  });

  group('normalizeReminders', () {
    test('bỏ trùng, sắp tăng dần, âm → 0, kẹp tối đa 4 tuần', () {
      expect(normalizeReminders([60, 10, 60, 0, -5]), [0, 10, 60]);
      expect(normalizeReminders([maxReminderMinutes + 1, 1]), [1, maxReminderMinutes]);
      expect(normalizeReminders(const []), isEmpty);
    });
    test('tối đa $maxRemindersPerEvent lời nhắc, giữ các lần nhắc gần giờ bắt đầu nhất', () {
      expect(normalizeReminders([1440, 10, 60, 30, 5, 0, 120]), [0, 5, 10, 30, 60]);
    });
  });

  group('reminderLabel', () {
    test('khi bắt đầu, phút, giờ, ngày, tuần; số không tròn đơn vị lớn thì giữ phút', () {
      expect(reminderLabel(0), 'Khi bắt đầu');
      expect(reminderLabel(1), '1 phút');
      expect(reminderLabel(10), '10 phút');
      expect(reminderLabel(59), '59 phút');
      expect(reminderLabel(60), '1 giờ');
      expect(reminderLabel(120), '2 giờ');
      expect(reminderLabel(90), '90 phút');
      expect(reminderLabel(1440), '1 ngày');
      expect(reminderLabel(2880), '2 ngày');
      expect(reminderLabel(1500), '25 giờ');
      expect(reminderLabel(10080), '1 tuần');
      expect(reminderLabel(20160), '2 tuần');
      expect(reminderLabel(-3), 'Khi bắt đầu');
    });
  });

  group('planEventReminders', () {
    test('mỗi sự kiện nhắc theo danh sách riêng; nhiều lời nhắc → nhiều lần nhắc (id khác nhau); sự kiện không có lời nhắc thì bỏ qua', () {
      final plan = planEventReminders([timed(reminders: [10, 60]), timed(id: 'b', start: DateTime.utc(2026, 11, 22, 2))], now: now, viewerTz: vn);
      expect(plan.map((r) => (r.eventId, r.minutesBefore)).toList(), [('a', 60), ('a', 10)]);
      expect(plan.map((r) => r.fireAtUtc).toList(), [DateTime.utc(2026, 11, 21, 1), DateTime.utc(2026, 11, 21, 1, 50)]);
      expect(plan.map((r) => r.id).toSet().length, 2);
    });
    test('sự kiện lặp: mỗi lần xảy ra tương lai nhắc đủ các lời nhắc; bỏ lần bị loại', () {
      final e = timed(reminders: [0, 30], rrule: 'FREQ=WEEKLY;COUNT=3', ex: [DateTime.utc(2026, 11, 28, 2)]);
      final plan = planEventReminders([e], now: now, viewerTz: vn);
      expect(plan.length, 4);
      expect({for (final r in plan) r.occurrenceStartUtc}, {DateTime.utc(2026, 11, 21, 2), DateTime.utc(2026, 12, 5, 2)});
    });
    test('cả ngày nhắc lúc 09:00 giờ người xem trừ số phút', () {
      final plan = planEventReminders([allDay(reminders: [0, 60])], now: now, viewerTz: vn);
      expect(plan.map((r) => r.fireAtUtc).toList(), [DateTime.utc(2026, 11, 22, 1), DateTime.utc(2026, 11, 22, 2)]);
    });
    test('chỉ tương lai nghiêm ngặt; giới hạn số lần nhắc giữ các lần gần nhất; sắp theo giờ rồi theo id', () {
      final many = [for (var i = 0; i < 10; i++) timed(id: 'e$i', start: DateTime.utc(2026, 11, 21, 2).add(Duration(days: i)), reminders: [10])];
      final plan = planEventReminders(many, now: now, viewerTz: vn, limit: 4);
      expect(plan.map((r) => r.eventId).toList(), ['e0', 'e1', 'e2', 'e3']);
      final past = timed(start: DateTime.utc(2026, 11, 20, 8, 5), reminders: [10]);
      expect(planEventReminders([past], now: now, viewerTz: vn), isEmpty);
    });
    test('hai lần nhắc cùng giờ: thứ tự theo id, không phụ thuộc thứ tự đầu vào', () {
      final b = timed(id: 'b', reminders: [10]), a = timed(id: 'a', reminders: [10]);
      expect(planEventReminders([b, a], now: now, viewerTz: vn).map((r) => r.eventId).toList(), ['a', 'b']);
      expect(planEventReminders([a, b], now: now, viewerTz: vn).map((r) => r.eventId).toList(), ['a', 'b']);
    });
    test('lời nhắc bị chuẩn hóa trước khi lập (trùng/âm không sinh lần nhắc thừa)', () {
      final plan = planEventReminders([timed(reminders: [10, 10, -1, 10])], now: now, viewerTz: vn);
      expect(plan.map((r) => r.minutesBefore).toList(), [0, 10].reversed.toList());
    });
  });
}

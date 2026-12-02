import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEvent timed(String id, DateTime startUtc, {Duration len = const Duration(hours: 1), String tz = 'Asia/Ho_Chi_Minh', String? rrule, List<DateTime> exdates = const [], String title = 'Họp'}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(len), tz: tz, rrule: rrule, exdates: exdates);

void main() {
  const vn = 'Asia/Ho_Chi_Minh';
  final now = DateTime.utc(2026, 11, 20, 8); // 15:00 giờ Việt Nam

  List<DateTime> fires(List<Reminder> l) => [for (final r in l) r.fireAtUtc];

  group('sự kiện không lặp', () {
    test('có giờ, còn ở tương lai: một lần nhắc đúng "trước N phút", mang id, tiêu đề và giờ bắt đầu', () {
      final e = timed('e1', DateTime.utc(2026, 11, 21, 2), title: 'Khách Nhật: demo');
      final r = computeReminders(e, minutesBefore: 10, after: now, viewerTz: vn).single;
      expect(r.fireAtUtc, DateTime.utc(2026, 11, 21, 1, 50));
      expect((r.eventId, r.title, r.occurrenceStartUtc, r.minutesBefore), ('e1', 'Khách Nhật: demo', DateTime.utc(2026, 11, 21, 2), 10));
      expect(r.id, 'e1@${DateTime.utc(2026, 11, 21, 2).millisecondsSinceEpoch}@10@${contentFingerprint('Khách Nhật: demo')}');
    });

    test('giờ nhắc đã qua hoặc đúng bằng "bây giờ" thì không nhắc (chỉ nhắc tương lai nghiêm ngặt)', () {
      final past = timed('e1', DateTime.utc(2026, 11, 20, 7));
      expect(computeReminders(past, minutesBefore: 10, after: now, viewerTz: vn), isEmpty);
      final exact = timed('e2', DateTime.utc(2026, 11, 20, 8, 10));
      expect(computeReminders(exact, minutesBefore: 10, after: now, viewerTz: vn), isEmpty, reason: 'fireAt == now');
      final justAfter = timed('e3', DateTime.utc(2026, 11, 20, 8, 11));
      expect(fires(computeReminders(justAfter, minutesBefore: 10, after: now, viewerTz: vn)), [DateTime.utc(2026, 11, 20, 8, 1)]);
    });

    test('đã bắt đầu nhưng sự kiện còn đang diễn ra: không nhắc nữa', () {
      final running = timed('e1', DateTime.utc(2026, 11, 20, 7, 30), len: const Duration(hours: 2));
      expect(computeReminders(running, minutesBefore: 10, after: now, viewerTz: vn), isEmpty);
    });

    test('0 phút: nhắc đúng lúc bắt đầu; số phút âm coi như 0', () {
      final e = timed('e1', DateTime.utc(2026, 11, 21, 2));
      expect(fires(computeReminders(e, minutesBefore: 0, after: now, viewerTz: vn)), [DateTime.utc(2026, 11, 21, 2)]);
      expect(fires(computeReminders(e, minutesBefore: -15, after: now, viewerTz: vn)), [DateTime.utc(2026, 11, 21, 2)]);
    });

    test('cả ngày: nhắc lúc 09:00 giờ người xem của ngày đầu, trừ số phút; nhiều ngày chỉ nhắc một lần', () {
      final e = CalendarEvent.allDay(id: 'd1', title: 'Hội thảo', startDate: DateTime.utc(2026, 11, 25), endDate: DateTime.utc(2026, 11, 27));
      final r = computeReminders(e, minutesBefore: 60, after: now, viewerTz: vn);
      expect(fires(r), [DateTime.utc(2026, 11, 25, 1)], reason: '09:00 VN = 02:00Z, trừ 60 phút');
      expect(r.single.occurrenceStartUtc, DateTime.utc(2026, 11, 25, 2));
    });

    test('cả ngày: theo múi giờ người xem (Tokyo 09:00 = 00:00Z)', () {
      final e = CalendarEvent.allDay(id: 'd1', title: 'x', startDate: DateTime.utc(2026, 11, 25));
      expect(fires(computeReminders(e, minutesBefore: 0, after: now, viewerTz: 'Asia/Tokyo')), [DateTime.utc(2026, 11, 25, 0)]);
    });
  });

  group('sự kiện lặp', () {
    test('hằng tuần: các lần kế tiếp theo thứ tự, mỗi lần đều ở tương lai, tối đa [max]', () {
      final e = timed('r1', DateTime.utc(2026, 10, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=FR');
      final r = computeReminders(e, minutesBefore: 10, after: now, viewerTz: vn, max: 3);
      expect(fires(r), [DateTime.utc(2026, 11, 27, 1, 50), DateTime.utc(2026, 12, 4, 1, 50), DateTime.utc(2026, 12, 11, 1, 50)], reason: 'lần 20/11 02:00Z đã qua');
      expect(r.every((x) => x.fireAtUtc.isAfter(now)), isTrue);
      expect(fires(r), [...fires(r)]..sort());
    });

    test('giờ mùa hè: lặp theo giờ tường New York, giờ nhắc UTC dịch đúng khi qua 8/3/2026', () {
      // Thứ Sáu 09:00 New York. 6/3: EST (UTC-5) = 14:00Z. 13/3: EDT (UTC-4) = 13:00Z.
      final e = timed('ny', DateTime.utc(2026, 2, 27, 14), tz: 'America/New_York', rrule: 'FREQ=WEEKLY;BYDAY=FR');
      final r = computeReminders(e, minutesBefore: 10, after: DateTime.utc(2026, 3, 5), viewerTz: 'America/New_York', max: 2);
      expect(fires(r), [DateTime.utc(2026, 3, 6, 13, 50), DateTime.utc(2026, 3, 13, 12, 50)]);
    });

    test('lần bị loại (EXDATE) không được nhắc', () {
      final skip = DateTime.utc(2026, 11, 27, 2);
      final e = timed('r1', DateTime.utc(2026, 11, 20, 2), rrule: 'FREQ=WEEKLY', exdates: [skip]);
      final r = computeReminders(e, minutesBefore: 0, after: now, viewerTz: vn, max: 3);
      expect(r.map((x) => x.occurrenceStartUtc), [DateTime.utc(2026, 12, 4, 2), DateTime.utc(2026, 12, 11, 2), DateTime.utc(2026, 12, 18, 2)], reason: '20/11 đã qua, 27/11 bị loại');
    });

    test('COUNT và UNTIL được tôn trọng: không nhắc quá số lần', () {
      final c = timed('r1', DateTime.utc(2026, 11, 21, 2), rrule: 'FREQ=DAILY;COUNT=2');
      expect(computeReminders(c, minutesBefore: 0, after: now, viewerTz: vn).length, 2);
      final u = timed('r2', DateTime.utc(2026, 11, 21, 2), rrule: 'FREQ=DAILY;UNTIL=20261123T235959Z');
      expect(computeReminders(u, minutesBefore: 0, after: now, viewerTz: vn).length, 3);
    });

    test('chuỗi bắt đầu từ nhiều năm trước vẫn cho các lần sắp tới (không duyệt từ đầu)', () {
      final e = timed('old', DateTime.utc(2015, 1, 5, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO');
      final r = computeReminders(e, minutesBefore: 0, after: now, viewerTz: vn, max: 2);
      expect(r.map((x) => x.occurrenceStartUtc), [DateTime.utc(2026, 11, 23, 2), DateTime.utc(2026, 11, 30, 2)]);
    });

    test('chỉ trong tầm nhìn [horizonDays] (mặc định 60 ngày)', () {
      final e = timed('r1', DateTime.utc(2026, 11, 21, 2), rrule: 'FREQ=DAILY');
      final r = computeReminders(e, minutesBefore: 0, after: now, viewerTz: vn, max: 1000, horizonDays: 5);
      expect(r.length, lessThanOrEqualTo(6));
      expect(r.length, greaterThanOrEqualTo(5));
      expect(computeReminders(e, minutesBefore: 0, after: now, viewerTz: vn, max: 1000).length, lessThanOrEqualTo(62));
    });

    test('luật hỏng: coi như không lặp, không sập', () {
      final e = timed('bad', DateTime.utc(2026, 11, 21, 2), rrule: 'KHÔNG-PHẢI-RRULE');
      expect(computeReminders(e, minutesBefore: 0, after: now, viewerTz: vn).length, 1);
    });
  });

  group('id', () {
    test('mỗi lần xảy ra một id riêng; cùng lần nhưng số phút khác thì id khác', () {
      final e = timed('r1', DateTime.utc(2026, 11, 21, 2), rrule: 'FREQ=DAILY;COUNT=3');
      final a = computeReminders(e, minutesBefore: 10, after: now, viewerTz: vn).map((r) => r.id).toList();
      final b = computeReminders(e, minutesBefore: 30, after: now, viewerTz: vn).map((r) => r.id).toList();
      expect(a.toSet().length, 3);
      expect({...a, ...b}.length, 6);
    });
  });

  group('planReminders: gom nhiều sự kiện', () {
    test('sắp theo giờ nhắc, hòa thì theo id; chỉ giữ [limit] lần gần nhất (giới hạn số thông báo của hệ điều hành)', () {
      final events = [for (var i = 0; i < 5; i++) timed('e$i', DateTime.utc(2026, 11, 21 + i, 2), rrule: 'FREQ=DAILY')];
      final p = planReminders(events, minutesBefore: 0, now: now, viewerTz: vn, limit: 12);
      expect(p.length, 12);
      expect([for (final r in p) r.fireAtUtc], [for (final r in p) r.fireAtUtc]..sort());
      expect(p.map((r) => r.id).toSet().length, 12);
      final tie = planReminders([timed('b', DateTime.utc(2026, 11, 21, 2)), timed('a', DateTime.utc(2026, 11, 21, 2))], minutesBefore: 0, now: now, viewerTz: vn);
      expect(tie.map((r) => r.eventId), ['a', 'b']);
    });

    test('hiệu năng: 1000 sự kiện lặp hằng tuần, hoàn tất dưới 3 giây', () {
      final events = [for (var i = 0; i < 1000; i++) timed('e$i', DateTime.utc(2025, 1, 1 + i % 28, 2), rrule: 'FREQ=WEEKLY')];
      final sw = Stopwatch()..start();
      final p = planReminders(events, minutesBefore: 10, now: now, viewerTz: vn, limit: 60);
      expect(p.length, 60);
      expect(sw.elapsedMilliseconds, lessThan(3000));
    });
  });
}

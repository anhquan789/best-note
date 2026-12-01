import 'dart:convert';
import 'dart:math';

import 'package:best_note/data/export/ics.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEvent timed(String id, DateTime s, {Duration len = const Duration(hours: 1), String tz = 'Asia/Ho_Chi_Minh', String title = 'Họp', String? rrule, List<DateTime> ex = const []}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: s, endUtc: s.add(len), tz: tz, rrule: rrule, exdates: ex);

final now = DateTime.utc(2026, 11, 20, 8);
List<String> lines(String ics) => ics.split('\r\n');

void same(CalendarEvent a, CalendarEvent b) {
  expect((b.id, b.title, b.allDay, b.rrule), (a.id, a.title, a.allDay, a.rrule));
  if (a.allDay) {
    expect((b.startDate, b.endDate), (a.startDate, a.endDate));
  } else {
    expect((b.startUtc, b.endUtc, b.tz), (a.startUtc, a.endUtc, a.tz));
  }
  expect(b.exdates, a.exdates);
}

void main() {
  group('cấu trúc', () {
    test('lịch rỗng vẫn là VCALENDAR hợp lệ, kết thúc bằng CRLF', () {
      final ics = eventsToIcs(const [], now: now);
      expect(ics, startsWith('BEGIN:VCALENDAR\r\n'));
      expect(ics, endsWith('END:VCALENDAR\r\n'));
      expect(ics, contains('VERSION:2.0\r\n'));
      expect(ics, contains('PRODID:'));
      expect(ics, isNot(contains('BEGIN:VEVENT')));
      expect(icsToEvents(ics), isEmpty);
    });

    test('mọi dòng kết thúc bằng CRLF (không có LF trần)', () {
      final ics = eventsToIcs([timed('e1', DateTime.utc(2026, 11, 21, 2))], now: now);
      expect(ics.replaceAll('\r\n', ''), isNot(contains('\n')));
      expect(ics.replaceAll('\r\n', ''), isNot(contains('\r')));
    });

    test('sự kiện có giờ: UID, DTSTAMP UTC, DTSTART/DTEND giờ tường theo múi giờ sự kiện (TZID)', () {
      final ics = eventsToIcs([timed('e1', DateTime.utc(2026, 11, 21, 2))], now: now);
      final l = lines(ics);
      expect(l, contains('UID:e1@best-note'));
      expect(l, contains('DTSTAMP:20261120T080000Z'));
      expect(l, contains('DTSTART;TZID=Asia/Ho_Chi_Minh:20261121T090000'));
      expect(l, contains('DTEND;TZID=Asia/Ho_Chi_Minh:20261121T100000'));
      expect(l, contains('SUMMARY:Họp'));
    });

    test('cả ngày: VALUE=DATE, DTEND là ngày SAU ngày cuối (không bao gồm) theo RFC 5545', () {
      final one = eventsToIcs([CalendarEvent.allDay(id: 'd1', title: 'Sinh nhật', startDate: DateTime.utc(2026, 11, 22))], now: now);
      expect(lines(one), containsAll(['DTSTART;VALUE=DATE:20261122', 'DTEND;VALUE=DATE:20261123']));
      final multi = eventsToIcs([CalendarEvent.allDay(id: 'd2', title: 'Hội thảo', startDate: DateTime.utc(2026, 11, 30), endDate: DateTime.utc(2026, 12, 2))], now: now);
      expect(lines(multi), containsAll(['DTSTART;VALUE=DATE:20261130', 'DTEND;VALUE=DATE:20261203']), reason: 'qua tháng: 2/12 → DTEND 3/12');
    });

    test('múi giờ lạ không sập: xuất giờ UTC', () {
      final e = CalendarEvent.timed(id: 'z', title: 'x', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: 'Khong/Co');
      final ics = eventsToIcs([e], now: now);
      expect(lines(ics), contains('DTSTART:20261121T020000Z'));
      expect(icsToEvents(ics).single.tz, 'Khong/Co', reason: 'giữ nguyên múi giờ gốc dù không dùng được');
    });
  });

  group('lặp và ngoại lệ', () {
    test('RRULE và EXDATE (giờ tường theo múi giờ sự kiện) được xuất và đọc lại đúng', () {
      final e = timed('r1', DateTime.utc(2026, 11, 20, 2), rrule: 'FREQ=WEEKLY;BYDAY=FR;COUNT=10', ex: [DateTime.utc(2026, 11, 27, 2), DateTime.utc(2026, 12, 11, 2)]);
      final ics = eventsToIcs([e], now: now);
      expect(lines(ics), contains('RRULE:FREQ=WEEKLY;BYDAY=FR;COUNT=10'));
      expect(lines(ics), contains('EXDATE;TZID=Asia/Ho_Chi_Minh:20261127T090000,20261211T090000'));
      same(e, icsToEvents(ics).single);
    });

    test('giờ mùa hè: chuỗi New York 09:00 giữ giờ tường (DTSTART theo TZID), đọc lại ra đúng thời điểm UTC', () {
      final e = timed('ny', DateTime.utc(2026, 2, 27, 14), tz: 'America/New_York', rrule: 'FREQ=WEEKLY;BYDAY=FR');
      final ics = eventsToIcs([e], now: now);
      expect(lines(ics), contains('DTSTART;TZID=America/New_York:20260227T090000'));
      same(e, icsToEvents(ics).single);
    });

    test('cả ngày lặp hằng năm với EXDATE kiểu ngày', () {
      final e = CalendarEvent.allDay(id: 'a', title: 'Kỷ niệm', startDate: DateTime.utc(2026, 11, 22), rrule: 'FREQ=YEARLY', exdates: [DateTime.utc(2027, 11, 22)]);
      final ics = eventsToIcs([e], now: now);
      expect(lines(ics), contains('EXDATE;VALUE=DATE:20271122'));
      same(e, icsToEvents(ics).single);
    });
  });

  group('văn bản: thoát ký tự và gập dòng', () {
    test('dấu phẩy, chấm phẩy, gạch chéo ngược và xuống dòng được thoát; đọc lại giống hệt', () {
      const title = 'Họp; phần 1, phần 2 \\ ghi chú\nDòng hai';
      final ics = eventsToIcs([timed('e1', DateTime.utc(2026, 11, 21, 2), title: title)], now: now);
      expect(lines(ics), contains(r'SUMMARY:Họp\; phần 1\, phần 2 \\ ghi chú\nDòng hai'));
      expect(icsToEvents(ics).single.title, title);
    });

    test('dòng dài được gập ở tối đa 75 byte (UTF-8), không cắt giữa ký tự (tiếng Nhật, emoji), đọc lại giống hệt', () {
      final title = '顧客インタビューまとめ🎯 ' * 12;
      final ics = eventsToIcs([timed('e1', DateTime.utc(2026, 11, 21, 2), title: title)], now: now);
      for (final l in lines(ics)) {
        expect(utf8.encode(l).length, lessThanOrEqualTo(75), reason: l);
        expect(() => utf8.decode(utf8.encode(l)), returnsNormally);
      }
      expect(lines(ics).where((l) => l.startsWith(' ')), isNotEmpty, reason: 'phải có dòng nối tiếp');
      expect(icsToEvents(ics).single.title, title);
    });

    test('đọc: dòng nối tiếp bằng khoảng trắng hoặc tab, kết thúc dòng bằng LF cũng được', () {
      const ics = 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:x@best-note\nDTSTART:20261121T020000Z\nDTEND:20261121T030000Z\nSUMMARY:Rất dài\n  nối tiếp\n\tvà nữa\nEND:VEVENT\nEND:VCALENDAR\n';
      expect(icsToEvents(ics).single.title, 'Rất dài nối tiếpvà nữa');
    });
  });

  group('đọc ICS từ nơi khác (khoan dung, không sập)', () {
    test('giờ UTC (Z), không có DTEND: sự kiện dài 0; múi giờ thành UTC', () {
      const ics = 'BEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:g1\r\nDTSTART:20261121T020000Z\r\nSUMMARY:Từ Google\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n';
      final e = icsToEvents(ics).single;
      expect((e.id, e.title, e.startUtc, e.endUtc, e.tz), ('g1', 'Từ Google', DateTime.utc(2026, 11, 21, 2), DateTime.utc(2026, 11, 21, 2), 'UTC'));
    });

    test('cả ngày không có DTEND: một ngày; TZID đặt trong dấu ngoặc kép; thuộc tính lạ bị bỏ qua', () {
      const ics = 'BEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:g2\r\nDTSTART;VALUE=DATE:20261125\r\nSUMMARY:Nghỉ\r\nX-LẠ:abc\r\nEND:VEVENT\r\n'
          'BEGIN:VEVENT\r\nUID:g3\r\nDTSTART;TZID="Asia/Tokyo":20261121T090000\r\nDTEND;TZID="Asia/Tokyo":20261121T100000\r\nSUMMARY:東京\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n';
      final es = icsToEvents(ics);
      expect((es[0].allDay, es[0].startDate, es[0].endDate), (true, DateTime.utc(2026, 11, 25), DateTime.utc(2026, 11, 25)));
      expect((es[1].startUtc, es[1].tz), (DateTime.utc(2026, 11, 21, 0), 'Asia/Tokyo'));
    });

    test('VEVENT thiếu DTSTART hoặc hỏng bị bỏ qua, các sự kiện khác vẫn đọc được; không có UID thì sinh id ổn định', () {
      const ics = 'BEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:hong\r\nSUMMARY:Thiếu giờ\r\nEND:VEVENT\r\n'
          'BEGIN:VEVENT\r\nDTSTART:20261121T020000Z\r\nDTEND:20261121T030000Z\r\nSUMMARY:Không UID\r\nEND:VEVENT\r\n'
          'BEGIN:VEVENT\r\nUID:x\r\nDTSTART:không-phải-ngày\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n';
      final es = icsToEvents(ics);
      expect(es.length, 1);
      expect(es.single.title, 'Không UID');
      expect(es.single.id, isNotEmpty);
      expect(icsToEvents(ics).single.id, es.single.id);
    });

    test('rác hoặc rỗng: trả danh sách rỗng, không ném lỗi', () {
      expect(icsToEvents(''), isEmpty);
      expect(icsToEvents('không phải ics'), isEmpty);
    });
  });

  group('giờ mơ hồ khi lùi giờ (giờ tường xuất hiện hai lần)', () {
    test('1:30 sáng 1/11/2026 ở New York xảy ra hai lần (05:30Z và 06:30Z): cả hai khứ hồi đúng thời điểm, không lệch một giờ', () {
      for (final utc in [DateTime.utc(2026, 11, 1, 5, 30), DateTime.utc(2026, 11, 1, 6, 30)]) {
        final e = timed('amb', utc, tz: 'America/New_York', len: const Duration(minutes: 15));
        final back = icsToEvents(eventsToIcs([e], now: now)).single;
        expect(back.startUtc, utc);
        expect(back.endUtc, utc.add(const Duration(minutes: 15)));
        expect(back.tz, 'America/New_York', reason: 'chuyển sang UTC để tránh mơ hồ nhưng không được mất múi giờ của sự kiện');
      }
    });

    test('giờ không mơ hồ vẫn dùng TZID (chỉ giờ mơ hồ mới chuyển sang UTC)', () {
      final l = lines(eventsToIcs([timed('ok', DateTime.utc(2026, 11, 1, 12), tz: 'America/New_York')], now: now));
      expect(l.any((x) => x.startsWith('DTSTART;TZID=America/New_York:')), isTrue);
    });
  });

  test('khứ hồi ngẫu nhiên (seed cố định): 200 sự kiện đủ loại đọc lại giống hệt, UID duy nhất', () {
    final rng = Random(42);
    const zones = ['Asia/Ho_Chi_Minh', 'Asia/Tokyo', 'America/New_York', 'Europe/Berlin', 'UTC'];
    const titles = ['Họp', '顧客インタビュー', 'Retro; sprint, 12', 'Dòng\nhai', '🎯 Mục tiêu', 'a\\b'];
    final rules = [null, 'FREQ=DAILY;COUNT=5', 'FREQ=WEEKLY;BYDAY=MO,WE', 'FREQ=MONTHLY;BYMONTHDAY=-1', 'FREQ=YEARLY'];
    final events = <CalendarEvent>[];
    for (var i = 0; i < 200; i++) {
      final rule = rules[rng.nextInt(rules.length)];
      final title = titles[rng.nextInt(titles.length)];
      if (rng.nextInt(4) == 0) {
        final s = DateTime.utc(2026, 1 + rng.nextInt(12), 1 + rng.nextInt(28));
        events.add(CalendarEvent.allDay(id: 'ev$i', title: title, startDate: s, endDate: s.add(Duration(days: rng.nextInt(3))), rrule: rule));
      } else {
        final s = DateTime.utc(2026, 1 + rng.nextInt(12), 1 + rng.nextInt(28), rng.nextInt(24), rng.nextInt(4) * 15);
        events.add(timed('ev$i', s, len: Duration(minutes: 15 * (1 + rng.nextInt(12))), tz: zones[rng.nextInt(zones.length)], title: title, rrule: rule));
      }
    }
    final back = icsToEvents(eventsToIcs(events, now: now));
    expect(back.length, 200);
    expect({for (final e in back) e.id}.length, 200);
    for (var i = 0; i < 200; i++) {
      same(events[i], back[i]);
    }
  });
}

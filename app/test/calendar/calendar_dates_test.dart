import 'dart:ui' show Locale;

import 'package:best_note/core/utils/calendar_dates.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tuần bắt đầu Thứ Hai: 26/10/2026 là Thứ Hai, 1/11/2026 (Chủ Nhật) thuộc tuần bắt đầu 26/10', () {
    expect(weekStart(DateTime(2026, 10, 26)), DateTime(2026, 10, 26));
    expect(weekStart(DateTime(2026, 11, 1)), DateTime(2026, 10, 26));
    expect(weekStart(DateTime(2026, 10, 27, 15, 30)), DateTime(2026, 10, 26));
  });

  test('lưới tháng: 42 ngày, ô đầu là Thứ Hai, chứa trọn tháng', () {
    for (final m in [DateTime(2026, 10), DateTime(2026, 2), DateTime(2027, 2), DateTime(2026, 12), DateTime(2024, 2)]) {
      final g = monthGrid(m);
      expect(g, hasLength(42));
      expect(g.first.weekday, DateTime.monday, reason: '$m');
      expect(g.where((d) => d.month == m.month && d.year == m.year), hasLength(daysInMonth(m)), reason: '$m');
      for (var i = 1; i < g.length; i++) {
        expect(g[i].difference(g[i - 1]).inDays, 1, reason: 'không nhảy ngày (kể cả đổi giờ)');
      }
    }
  });

  test('cộng tháng qua ranh giới năm; số ngày của tháng nhuận', () {
    expect(addMonths(DateTime(2026, 12, 15), 1), DateTime(2027, 1, 1));
    expect(addMonths(DateTime(2026, 1, 31), -1), DateTime(2025, 12, 1));
    expect(daysInMonth(DateTime(2024, 2)), 29);
    expect(daysInMonth(DateTime(2026, 2)), 28);
    expect(daysInMonth(DateTime(2026, 10)), 31);
  });

  group('ngày đầu tuần (firstDay)', () {
    test('Chủ nhật: 1/11/2026 (Chủ Nhật) bắt đầu tuần của chính nó, 31/10 thuộc tuần bắt đầu 25/10', () {
      expect(weekStart(DateTime(2026, 11, 1), firstDay: DateTime.sunday), DateTime(2026, 11, 1));
      expect(weekStart(DateTime(2026, 10, 31), firstDay: DateTime.sunday), DateTime(2026, 10, 25));
      expect(weekStart(DateTime(2026, 11, 1)), DateTime(2026, 10, 26), reason: 'mặc định Thứ Hai');
    });

    test('lưới tháng 10/2026 bắt đầu Chủ nhật: ô đầu 27/9, 42 ngày, ô đầu là Chủ nhật, chứa trọn tháng', () {
      final g = monthGrid(DateTime(2026, 10, 15), firstDay: DateTime.sunday);
      expect(g, hasLength(42));
      expect(g.first, DateTime(2026, 9, 27));
      expect(g.first.weekday, DateTime.sunday);
      expect(g.contains(DateTime(2026, 10, 1)) && g.contains(DateTime(2026, 10, 31)), isTrue);
    });

    test('thứ của từng cột', () {
      expect([for (var c = 0; c < 7; c++) weekdayOfColumn(c)], [1, 2, 3, 4, 5, 6, 7]);
      expect([for (var c = 0; c < 7; c++) weekdayOfColumn(c, firstDay: DateTime.sunday)], [7, 1, 2, 3, 4, 5, 6]);
      expect([for (var c = 0; c < 7; c++) weekdayOfColumn(c, firstDay: DateTime.saturday)], [6, 7, 1, 2, 3, 4, 5]);
    });
  });

  group('CalendarLabels', () {
    const vi = CalendarLabels(Locale('vi')), en = CalendarLabels(Locale('en')), ja = CalendarLabels(Locale('ja'));
    final mon = DateTime(2026, 10, 26), sun = DateTime(2026, 11, 1);

    test('tiếng Việt', () {
      expect(vi.monthTitle(mon), 'Tháng 10, 2026');
      expect(vi.dayLabel(mon), 'Thứ Hai, 26/10');
      expect(vi.dayLabel(sun), 'Chủ Nhật, 1/11');
      expect([for (var w = 1; w <= 7; w++) vi.dowShort(w)], ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']);
      expect(vi.hm(DateTime(2026, 1, 1, 9, 5)), '09:05');
    });

    test('tiếng Anh và tiếng Nhật', () {
      expect(en.monthTitle(mon), 'October 2026');
      expect(en.dayLabel(mon), 'Monday, 10/26');
      expect(ja.monthTitle(mon), '2026年10月');
      expect(ja.dayLabel(sun), '11月1日 日曜日');
      expect(ja.dowShort(7), '日');
    });

    test('tiêu đề cột theo firstDay Chủ nhật', () {
      final cols = [for (var c = 0; c < 7; c++) vi.dowShort(weekdayOfColumn(c, firstDay: DateTime.sunday))];
      expect(cols, ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7']);
    });

    test('ngôn ngữ lạ rơi về tiếng Việt', () {
      expect(const CalendarLabels(Locale('fr')).dowShort(1), 'T2');
    });
  });

  const hcm = 'Asia/Ho_Chi_Minh', ny = 'America/New_York', utc = 'UTC', plus7 = 'Asia/Bangkok', minus5 = 'America/Bogota';

  CalendarEvent timed(DateTime startUtc, DateTime endUtc, {String tz = hcm}) => CalendarEvent.timed(id: 'x', title: 'x', startUtc: startUtc, endUtc: endUtc, tz: tz);
  CalendarEvent allDay(DateTime s, [DateTime? e]) => CalendarEvent.allDay(id: 'x', title: 'x', startDate: s, endDate: e);

  group('CalendarEvent.occursOn — cả ngày (ngày thuần, end bao gồm)', () {
    test('một ngày: chỉ ngày đó, không tràn sang ngày kế', () {
      final ev = allDay(DateTime(2026, 10, 28));
      expect(ev.occursOn(DateTime(2026, 10, 28), tz: hcm), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 27), tz: hcm), isFalse);
      expect(ev.occursOn(DateTime(2026, 10, 29), tz: hcm), isFalse);
    });

    test('nhiều ngày qua tháng: 31/10 đến 1/11 (bao gồm)', () {
      final ev = allDay(DateTime(2026, 10, 31), DateTime(2026, 11, 1));
      expect(ev.occursOn(DateTime(2026, 10, 31), tz: hcm), isTrue);
      expect(ev.occursOn(DateTime(2026, 11, 1), tz: hcm), isTrue);
      expect(ev.occursOn(DateTime(2026, 11, 2), tz: hcm), isFalse);
      expect(ev.occursOn(DateTime(2026, 10, 30), tz: hcm), isFalse);
    });

    test('người xem ở UTC+7 và UTC-5 thấy cùng một sự kiện cả ngày vào cùng một ngày', () {
      final ev = allDay(DateTime(2026, 10, 28));
      for (final z in [plus7, minus5, utc, 'Pacific/Kiritimati', 'Pacific/Pago_Pago']) {
        expect(ev.occursOn(DateTime(2026, 10, 28), tz: z), isTrue, reason: z);
        expect(ev.occursOn(DateTime(2026, 10, 27), tz: z), isFalse, reason: z);
        expect(ev.occursOn(DateTime(2026, 10, 29), tz: z), isFalse, reason: z);
      }
    });

    test('giờ và múi giờ của đầu vào bị bỏ: chỉ giữ năm/tháng/ngày', () {
      final ev = CalendarEvent.allDay(id: 'x', title: 'x', startDate: DateTime(2026, 10, 28, 23, 59));
      expect(ev.startDate, DateTime.utc(2026, 10, 28));
      expect(ev.endDate, DateTime.utc(2026, 10, 28));
    });
  });

  group('CalendarEvent.occursOn — có giờ (UTC + tz, tính theo người xem)', () {
    test('trong một ngày', () {
      final ev = timed(utcFromWall(DateTime(2026, 10, 26, 9), hcm), utcFromWall(DateTime(2026, 10, 26, 10, 30), hcm));
      expect(ev.occursOn(DateTime(2026, 10, 26), tz: hcm), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 25), tz: hcm), isFalse);
      expect(ev.occursOn(DateTime(2026, 10, 27), tz: hcm), isFalse);
    });

    test('kết thúc đúng 00:00 của người xem thì không tính sang ngày kế (end loại trừ)', () {
      final ev = timed(utcFromWall(DateTime(2026, 10, 26, 22), hcm), utcFromWall(DateTime(2026, 10, 27), hcm));
      expect(ev.occursOn(DateTime(2026, 10, 26), tz: hcm), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 27), tz: hcm), isFalse);
    });

    test('qua nửa đêm thì tính cả hai ngày', () {
      final ev = timed(utcFromWall(DateTime(2026, 10, 26, 23), hcm), utcFromWall(DateTime(2026, 10, 27, 1), hcm));
      expect(ev.occursOn(DateTime(2026, 10, 26), tz: hcm), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 27), tz: hcm), isTrue);
    });

    test('cùng một sự kiện rơi vào ngày khác nhau tùy múi giờ người xem', () {
      // 20:00 ngày 26/10 giờ Việt Nam = 13:00 UTC = 08:00 ngày 26/10 ở Bogotá = 02:00 ngày 27/10 ở Auckland.
      final ev = timed(utcFromWall(DateTime(2026, 10, 26, 20), hcm), utcFromWall(DateTime(2026, 10, 26, 21), hcm));
      expect(ev.occursOn(DateTime(2026, 10, 26), tz: minus5), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 27), tz: minus5), isFalse);
      expect(ev.occursOn(DateTime(2026, 10, 27), tz: 'Pacific/Auckland'), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 26), tz: 'Pacific/Auckland'), isFalse);
    });

    test('giờ hiển thị đổi theo múi giờ của người xem', () {
      final ev = timed(utcFromWall(DateTime(2026, 10, 26, 9), hcm), utcFromWall(DateTime(2026, 10, 26, 10, 30), hcm));
      expect(ev.startIn(hcm), DateTime(2026, 10, 26, 9));
      expect(ev.startIn(minus5), DateTime(2026, 10, 25, 21));
      expect(ev.endIn(utc), DateTime(2026, 10, 26, 3, 30));
    });

    test('chuyển giờ mùa hè New York: 8/3/2026 02:00 nhảy sang 03:00 — sự kiện 01:30–03:30 dài 1 giờ', () {
      final s = utcFromWall(DateTime(2026, 3, 8, 1, 30), ny), e = utcFromWall(DateTime(2026, 3, 8, 3, 30), ny);
      expect(e.difference(s), const Duration(hours: 1));
      expect(s, DateTime.utc(2026, 3, 8, 6, 30)); // EST = UTC−5
      expect(e, DateTime.utc(2026, 3, 8, 7, 30)); // EDT = UTC−4
      final ev = timed(s, e, tz: ny);
      expect(ev.occursOn(DateTime(2026, 3, 8), tz: ny), isTrue);
      expect(ev.occursOn(DateTime(2026, 3, 9), tz: ny), isFalse);
    });

    test('hết giờ mùa hè New York: 1/11/2026 01:30 xuất hiện hai lần; ngày dài 25 giờ vẫn là một ngày', () {
      final start = DateTime.utc(2026, 11, 1, 4); // 00:00 EDT
      final end = DateTime.utc(2026, 11, 2, 5); // 00:00 EST ngày 2/11 (loại trừ)
      expect(end.difference(start), const Duration(hours: 25));
      final ev = timed(start, end, tz: ny);
      expect(ev.occursOn(DateTime(2026, 11, 1), tz: ny), isTrue);
      expect(ev.occursOn(DateTime(2026, 11, 2), tz: ny), isFalse);
      expect(wallTime(DateTime.utc(2026, 11, 1, 5, 30), ny), DateTime(2026, 11, 1, 1, 30));
      expect(wallTime(DateTime.utc(2026, 11, 1, 6, 30), ny), DateTime(2026, 11, 1, 1, 30));
    });

    test('sự kiện kéo dài nhiều ngày và sự kiện không có độ dài', () {
      final multi = timed(utcFromWall(DateTime(2026, 10, 26, 10), hcm), utcFromWall(DateTime(2026, 10, 28, 9), hcm));
      for (final d in [26, 27, 28]) {
        expect(multi.occursOn(DateTime(2026, 10, d), tz: hcm), isTrue, reason: '$d');
      }
      expect(multi.occursOn(DateTime(2026, 10, 29), tz: hcm), isFalse);
      final point = timed(utcFromWall(DateTime(2026, 10, 26, 10), hcm), utcFromWall(DateTime(2026, 10, 26, 10), hcm));
      expect(point.occursOn(DateTime(2026, 10, 26), tz: hcm), isTrue);
      expect(point.occursOn(DateTime(2026, 10, 27), tz: hcm), isFalse);
    });
  });

  test('CalendarData.on: cả ngày đứng trước, rồi theo giờ bắt đầu; loaded theo khoảng', () {
    final d = CalendarData(
      events: [
        CalendarEvent.timed(id: 'b', title: 'B', startUtc: utcFromWall(DateTime(2026, 10, 26, 14), hcm), endUtc: utcFromWall(DateTime(2026, 10, 26, 15), hcm), tz: hcm),
        CalendarEvent.timed(id: 'a', title: 'A', startUtc: utcFromWall(DateTime(2026, 10, 26, 9), hcm), endUtc: utcFromWall(DateTime(2026, 10, 26, 10), hcm), tz: hcm),
        CalendarEvent.allDay(id: 'c', title: 'C', startDate: DateTime(2026, 10, 26)),
      ],
      from: DateTime(2026, 8, 1),
      to: DateTime(2026, 12, 31),
    );
    expect(d.on(DateTime(2026, 10, 26), tz: hcm).map((e) => e.id), ['c', 'a', 'b']);
    expect(d.loaded(DateTime(2026, 8, 1)), isTrue);
    expect(d.loaded(DateTime(2026, 7, 31)), isFalse);
    expect(d.loaded(DateTime(2027, 1, 1)), isFalse);
  });
}

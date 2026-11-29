import 'package:best_note/core/utils/calendar_dates.dart';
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

  test('định dạng tiếng Việt', () {
    expect(monthTitle(DateTime(2026, 10, 26)), 'Tháng 10, 2026');
    expect(dayLabel(DateTime(2026, 10, 26)), 'Thứ Hai, 26/10');
    expect(dayLabel(DateTime(2026, 11, 1)), 'Chủ Nhật, 1/11');
    expect([for (var i = 0; i < 7; i++) dowShort(i)], ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']);
    expect(hm(DateTime(2026, 1, 1, 9, 5)), '09:05');
  });

  group('CalendarEvent.occursOn', () {
    CalendarEvent e(DateTime s, DateTime en, {bool allDay = false}) => CalendarEvent(id: 'x', title: 'x', start: s, end: en, allDay: allDay);

    test('sự kiện trong một ngày', () {
      final ev = e(DateTime(2026, 10, 26, 9), DateTime(2026, 10, 26, 10));
      expect(ev.occursOn(DateTime(2026, 10, 26)), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 25)), isFalse);
      expect(ev.occursOn(DateTime(2026, 10, 27)), isFalse);
    });

    test('kết thúc đúng 00:00 thì không tính sang ngày kế', () {
      final ev = e(DateTime(2026, 10, 26, 22), DateTime(2026, 10, 27));
      expect(ev.occursOn(DateTime(2026, 10, 26)), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 27)), isFalse);
    });

    test('qua nửa đêm thì tính cả hai ngày', () {
      final ev = e(DateTime(2026, 10, 26, 22), DateTime(2026, 10, 27, 1));
      expect(ev.occursOn(DateTime(2026, 10, 26)), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 27)), isTrue);
    });

    test('cả ngày nhiều ngày: 2 ngày từ 31/10 sang 1/11, qua tháng', () {
      final ev = e(DateTime(2026, 10, 31), DateTime(2026, 11, 2), allDay: true);
      expect(ev.occursOn(DateTime(2026, 10, 31)), isTrue);
      expect(ev.occursOn(DateTime(2026, 11, 1)), isTrue);
      expect(ev.occursOn(DateTime(2026, 11, 2)), isFalse, reason: 'cả ngày kết thúc lúc 00:00 ngày 2/11 loại trừ');
      expect(ev.occursOn(DateTime(2026, 10, 30)), isFalse);
    });

    test('cả ngày một ngày: end là 00:00 ngày kế', () {
      final ev = e(DateTime(2026, 10, 28), DateTime(2026, 10, 29), allDay: true);
      expect(ev.occursOn(DateTime(2026, 10, 28)), isTrue);
      expect(ev.occursOn(DateTime(2026, 10, 29)), isFalse, reason: 'không tràn sang ngày kế');
      expect(ev.occursOn(DateTime(2026, 10, 27)), isFalse);
    });
  });

  test('CalendarData.on: cả ngày đứng trước, rồi theo giờ bắt đầu; loaded theo khoảng', () {
    final d = CalendarData(from: DateTime(2026, 8, 1), to: DateTime(2027, 1, 31), events: [
      CalendarEvent(id: 'b', title: 'B', start: DateTime(2026, 10, 26, 14), end: DateTime(2026, 10, 26, 15)),
      CalendarEvent(id: 'a', title: 'A', start: DateTime(2026, 10, 26, 9), end: DateTime(2026, 10, 26, 10)),
      CalendarEvent(id: 'c', title: 'C', start: DateTime(2026, 10, 26), end: DateTime(2026, 10, 27), allDay: true),
    ]);
    expect(d.on(DateTime(2026, 10, 26)).map((e) => e.id), ['c', 'a', 'b']);
    expect(d.loaded(DateTime(2026, 8, 1)), isTrue);
    expect(d.loaded(DateTime(2027, 1, 31)), isTrue);
    expect(d.loaded(DateTime(2026, 7, 31)), isFalse);
    expect(d.loaded(DateTime(2027, 2, 1)), isFalse);
  });
}

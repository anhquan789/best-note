import 'package:best_note/data/db/calendar_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tokyo: một ngày 2/3/2026 = [1/3 15:00Z, 2/3 15:00Z); ngày thuần giữ nguyên', () {
    final w = CalendarWindow.days(DateTime(2026, 3, 2), DateTime(2026, 3, 2), 'Asia/Tokyo');
    expect(w.fromUtc, DateTime.utc(2026, 3, 1, 15));
    expect(w.toUtc, DateTime.utc(2026, 3, 2, 15));
    expect(w.fromDay, DateTime.utc(2026, 3, 2));
    expect(w.toDay, DateTime.utc(2026, 3, 2));
  });

  test('Hà Nội: nhiều ngày, đầu mốc bao gồm và cuối mốc loại trừ', () {
    final w = CalendarWindow.days(DateTime(2026, 10, 19), DateTime(2026, 10, 25), 'Asia/Ho_Chi_Minh');
    expect(w.fromUtc, DateTime.utc(2026, 10, 18, 17));
    expect(w.toUtc, DateTime.utc(2026, 10, 25, 17));
    expect((w.fromDay, w.toDay), (DateTime.utc(2026, 10, 19), DateTime.utc(2026, 10, 25)));
  });

  test('New York ngày chuyển sang giờ mùa hè 8/3/2026: ngày dài 23 giờ', () {
    final w = CalendarWindow.days(DateTime(2026, 3, 8), DateTime(2026, 3, 8), 'America/New_York');
    expect(w.fromUtc, DateTime.utc(2026, 3, 8, 5)); // 00:00 EST (UTC-5)
    expect(w.toUtc, DateTime.utc(2026, 3, 9, 4)); // 00:00 EDT (UTC-4)
    expect(w.toUtc.difference(w.fromUtc), const Duration(hours: 23));
  });

  test('New York ngày kết thúc giờ mùa hè 1/11/2026: ngày dài 25 giờ', () {
    final w = CalendarWindow.days(DateTime(2026, 11, 1), DateTime(2026, 11, 1), 'America/New_York');
    expect(w.fromUtc, DateTime.utc(2026, 11, 1, 4));
    expect(w.toUtc, DateTime.utc(2026, 11, 2, 5));
    expect(w.toUtc.difference(w.fromUtc), const Duration(hours: 25));
  });

  test('qua ranh giới tháng và năm; toDay trước fromDay ném lỗi', () {
    final w = CalendarWindow.days(DateTime(2026, 12, 31), DateTime(2027, 1, 1), 'UTC');
    expect(w.toUtc, DateTime.utc(2027, 1, 2));
    expect(() => CalendarWindow.days(DateTime(2026, 3, 5), DateTime(2026, 3, 4), 'UTC'), throwsA(isA<ArgumentError>()));
  });
}

import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/perf_stats.dart';

/// Q118: lọc 5.000 sự kiện (tiêu đề, địa điểm, bỏ dấu) trong ngân sách 100 ms một lần lọc, theo mẫu nhanh nhất trong N lần của Q106/Q112
/// (1 làm nóng + 7 lần đo). Lý do 100 ms: gõ phím là tương tác liên tục, chậm hơn khoảng đó thì thấy giật.
const budgetFilter = Duration(milliseconds: 100);
const _n = 5000, _runs = 7, _warmup = 1;

List<CalendarEvent> events() => [
      for (var i = 0; i < _n; i++)
        CalendarEvent.timed(
          id: 'e$i',
          title: i % 7 == 0 ? 'Họp kế hoạch ngân sách quý ${i % 4 + 1} số $i' : 'Sự kiện số $i',
          startUtc: DateTime.utc(2026, 1 + i % 12, 1 + i % 28, 2),
          endUtc: DateTime.utc(2026, 1 + i % 12, 1 + i % 28, 3),
          tz: 'Asia/Ho_Chi_Minh',
          location: i % 5 == 0 ? 'Phòng Sen · tầng ${i % 9}' : '',
        ),
    ];

int measureMs(void Function() body) {
  final ms = <int>[];
  for (var i = 0; i < _warmup + _runs; i++) {
    final sw = Stopwatch()..start();
    body();
    sw.stop();
    ms.add(sw.elapsedMicroseconds ~/ 1000);
  }
  return fastest(ms.sublist(_warmup));
}

void main() {
  test('lọc 5.000 sự kiện: mỗi phím của chuỗi gõ, nhanh nhất trong $_runs lần, trong ngân sách', () {
    final data = events();
    final results = <String, int>{};
    for (final q in ['h', 'ho', 'hop', 'hop ke', 'hop ke hoach', 'phong sen', 'khong-co-tu-nay']) {
      var hits = 0;
      results[q] = measureMs(() => hits = searchEvents(data, q).length);
      expect(q == 'khong-co-tu-nay' ? hits == 0 : hits > 0, isTrue, reason: '"$q" trả $hits kết quả');
    }
    // ignore: avoid_print
    print('PERF search-events-5000 (nhanh nhất trong $_runs lần sau $_warmup làm nóng, ms): $results');
    final worst = results.entries.reduce((a, b) => a.value >= b.value ? a : b);
    expect(worst.value, lessThan(budgetFilter.inMilliseconds), reason: 'lọc "${worst.key}" mất ${worst.value}ms (ngân sách ${budgetFilter.inMilliseconds}ms); số đo từng truy vấn ở dòng PERF phía trên');
  });
}

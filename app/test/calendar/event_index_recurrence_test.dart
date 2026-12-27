import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/perf_stats.dart';

const hcm = 'Asia/Ho_Chi_Minh';
const ny = 'America/New_York';
const tokyo = 'Asia/Tokyo';

CalendarData data(List<CalendarEvent> e, {DateTime? from, DateTime? to}) => CalendarData(events: e, from: from ?? DateTime(2026, 9, 1), to: to ?? DateTime(2026, 12, 31));

CalendarEvent timed(String id, DateTime wall, {Duration len = const Duration(hours: 1), String tz = hcm, String? rrule, List<DateTime> exdates = const []}) {
  final s = utcFromWall(wall, tz);
  return CalendarEvent.timed(id: id, title: id, startUtc: s, endUtc: s.add(len), tz: tz, rrule: rrule, exdates: exdates);
}

List<int> daysWith(EventIndex idx, String id, DateTime from, DateTime to) => [
      for (var d = from; !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1))
        if (idx.on(d).any((e) => e.id == id)) d.day + d.month * 100,
    ];

void main() {
  group('mô hình', () {
    test('isRecurring theo rrule; copyWith giữ rrule và exdates; bản gốc không phải lần lặp', () {
      final e = timed('a', DateTime(2026, 10, 5, 9), rrule: 'FREQ=WEEKLY', exdates: [DateTime.utc(2026, 10, 12, 2)]);
      expect(e.isRecurring, isTrue);
      expect(e.isOccurrence, isFalse);
      final c = e.copyWith(title: 'đổi tên');
      expect((c.rrule, c.isRecurring), ('FREQ=WEEKLY', true));
      expect(c.exdates, [DateTime.utc(2026, 10, 12, 2)]);
      expect(timed('b', DateTime(2026, 10, 5, 9)).isRecurring, isFalse);
      expect(timed('b', DateTime(2026, 10, 5, 9)).exdates, isEmpty);
    });

    test('luật hỏng không làm sập: sự kiện chỉ xuất hiện ở lần đầu', () {
      final e = timed('bad', DateTime(2026, 10, 5, 9), rrule: 'FREQ=NONSENSE');
      final idx = EventIndex.build(data([e]), hcm);
      expect(daysWith(idx, 'bad', DateTime(2026, 10, 1), DateTime(2026, 10, 31)), [1005]);
    });
  });

  group('EventIndex trải sự kiện lặp', () {
    test('hằng tuần thứ hai 09:00 (cùng múi giờ): đúng các thứ hai, mỗi lần là một bản sao cùng id', () {
      final e = timed('w', DateTime(2026, 10, 5, 9), rrule: 'FREQ=WEEKLY');
      final idx = EventIndex.build(data([e]), hcm);
      expect(daysWith(idx, 'w', DateTime(2026, 10, 1), DateTime(2026, 11, 8)), [1005, 1012, 1019, 1026, 1102]);
      final occ = idx.on(DateTime(2026, 10, 12)).single;
      expect(occ.id, 'w');
      expect(occ.isOccurrence, isTrue);
      expect(occ.startUtc, utcFromWall(DateTime(2026, 10, 12, 9), hcm));
      expect(occ.endUtc!.difference(occ.startUtc!), const Duration(hours: 1));
      expect(idx.on(DateTime(2026, 10, 5)).single.isOccurrence, isTrue, reason: 'lần đầu cũng là một lần xảy ra (bản sao có cùng thời điểm)');
    });

    test('múi giờ người xem khác múi giờ sự kiện: thứ hai 21:00 New York hiện ở thứ ba của người xem ở Tokyo', () {
      final e = timed('ny', DateTime(2026, 10, 5, 21), tz: ny, rrule: 'FREQ=WEEKLY');
      final idx = EventIndex.build(data([e]), tokyo);
      expect(daysWith(idx, 'ny', DateTime(2026, 10, 1), DateTime(2026, 10, 31)), [1006, 1013, 1020, 1027]);
    });

    test('giờ mùa hè: 09:00-10:00 New York hằng ngày giữ giờ tường và độ dài 1 giờ qua 1/11', () {
      final e = timed('dst', DateTime(2026, 10, 30, 9), tz: ny, rrule: 'FREQ=DAILY;COUNT=5');
      final idx = EventIndex.build(data([e]), ny);
      for (final d in [DateTime(2026, 10, 30), DateTime(2026, 10, 31), DateTime(2026, 11, 1), DateTime(2026, 11, 2), DateTime(2026, 11, 3)]) {
        final o = idx.on(d).single;
        expect(wallTime(o.startUtc!, ny), DateTime(d.year, d.month, d.day, 9), reason: '$d');
        expect(wallTime(o.endUtc!, ny), DateTime(d.year, d.month, d.day, 10), reason: '$d');
      }
      expect(idx.on(DateTime(2026, 11, 4)), isEmpty);
    });

    test('cả ngày nhiều ngày lặp hằng tuần: mỗi lần chiếm đúng 2 ngày', () {
      final e = CalendarEvent.allDay(id: 'ad', title: 'ad', startDate: DateTime.utc(2026, 10, 5), endDate: DateTime.utc(2026, 10, 6), rrule: 'FREQ=WEEKLY');
      final idx = EventIndex.build(data([e]), hcm);
      expect(daysWith(idx, 'ad', DateTime(2026, 10, 1), DateTime(2026, 10, 20)), [1005, 1006, 1012, 1013, 1019, 1020]);
      final o = idx.on(DateTime(2026, 10, 13)).single;
      expect((o.startDate, o.endDate, o.isOccurrence), (DateTime.utc(2026, 10, 12), DateTime.utc(2026, 10, 13), true));
    });

    test('lần lặp bắt đầu TRƯỚC khoảng đã tải nhưng còn kéo dài vào trong vẫn được lấy', () {
      // Hằng ngày 22:00-02:00 hôm sau (HCM); khoảng tải bắt đầu 6/10 → lần của 5/10 (kết thúc 02:00 ngày 6/10) phải hiện ở 6/10.
      final e = timed('night', DateTime(2026, 10, 3, 22), len: const Duration(hours: 4), rrule: 'FREQ=DAILY');
      final idx = EventIndex.build(data([e], from: DateTime(2026, 10, 6), to: DateTime(2026, 10, 8)), hcm);
      final o = idx.on(DateTime(2026, 10, 6)).map((x) => wallTime(x.startUtc!, hcm)).toList();
      expect(o, [DateTime(2026, 10, 5, 22), DateTime(2026, 10, 6, 22)].map((w) => w).toList()..sort());
    });

    test('EXDATE loại đúng lần được chỉ định (có giờ và cả ngày)', () {
      final e = timed('x', DateTime(2026, 10, 5, 9), rrule: 'FREQ=WEEKLY', exdates: [utcFromWall(DateTime(2026, 10, 12, 9), hcm)]);
      final idx = EventIndex.build(data([e]), hcm);
      expect(daysWith(idx, 'x', DateTime(2026, 10, 1), DateTime(2026, 10, 31)), [1005, 1019, 1026]);
      final ad = CalendarEvent.allDay(id: 'xa', title: 'xa', startDate: DateTime.utc(2026, 10, 5), rrule: 'FREQ=DAILY;COUNT=4', exdates: [DateTime.utc(2026, 10, 7)]);
      final idx2 = EventIndex.build(data([ad]), hcm);
      expect(daysWith(idx2, 'xa', DateTime(2026, 10, 1), DateTime(2026, 10, 31)), [1005, 1006, 1008]);
    });

    test('giới hạn số lần trải mỗi sự kiện (maxOccurrencesPerEvent)', () {
      final e = timed('d', DateTime(2026, 9, 1, 9), rrule: 'FREQ=DAILY');
      final idx = EventIndex.build(data([e]), hcm, maxOccurrencesPerEvent: 10);
      expect(daysWith(idx, 'd', DateTime(2026, 9, 1), DateTime(2026, 12, 31)).length, 10);
      expect(idx.on(DateTime(2026, 9, 10)), isNotEmpty);
      expect(idx.on(DateTime(2026, 9, 11)), isEmpty);
    });

    test('mặc định cho phép trải trọn khoảng ±vài tháng (hằng ngày 4 tháng)', () {
      final e = timed('d', DateTime(2026, 9, 1, 9), rrule: 'FREQ=DAILY');
      final idx = EventIndex.build(data([e]), hcm);
      expect(daysWith(idx, 'd', DateTime(2026, 9, 1), DateTime(2026, 12, 31)).length, 122);
    });

    test('mỗi ngày: cả ngày trước, rồi theo giờ bắt đầu; sự kiện thường và sự kiện lặp trộn đúng', () {
      final plain = timed('p', DateTime(2026, 10, 5, 8));
      final rec = timed('r', DateTime(2026, 10, 5, 7), rrule: 'FREQ=DAILY;COUNT=3');
      final ad = CalendarEvent.allDay(id: 'a', title: 'a', startDate: DateTime.utc(2026, 10, 5), rrule: 'FREQ=DAILY;COUNT=3');
      final idx = EventIndex.build(data([plain, rec, ad]), hcm);
      expect(idx.on(DateTime(2026, 10, 5)).map((e) => e.id), ['a', 'r', 'p']);
      expect(idx.on(DateTime(2026, 10, 6)).map((e) => e.id), ['a', 'r']);
    });

    test('CalendarData.on cho cùng kết quả với EventIndex trên sự kiện lặp', () {
      final events = [
        timed('w', DateTime(2026, 10, 5, 9), rrule: 'FREQ=WEEKLY;BYDAY=MO,WE'),
        timed('n', DateTime(2026, 10, 5, 21), tz: ny, rrule: 'FREQ=DAILY;INTERVAL=2'),
        CalendarEvent.allDay(id: 'ad', title: 'ad', startDate: DateTime.utc(2026, 10, 5), endDate: DateTime.utc(2026, 10, 6), rrule: 'FREQ=WEEKLY'),
      ];
      final d = data(events);
      final idx = EventIndex.build(d, tokyo);
      for (var day = DateTime(2026, 10, 1); day.isBefore(DateTime(2026, 11, 15)); day = DateTime(day.year, day.month, day.day + 1)) {
        expect(d.on(day, tz: tokyo).map((e) => (e.id, e.startUtc, e.startDate)).toList(), idx.on(day).map((e) => (e.id, e.startUtc, e.startDate)).toList(), reason: '$day');
      }
    });
  });

  test('hiệu năng: 1000 sự kiện (đa số lặp) dựng chỉ mục cho 4 tháng trong dưới 2 giây', () async {
    final events = <CalendarEvent>[];
    for (var i = 0; i < 1000; i++) {
      final wall = DateTime(2026, 9, 1 + i % 28, 6 + i % 14, (i % 4) * 15);
      final rule = switch (i % 5) {
        0 => 'FREQ=DAILY',
        1 => 'FREQ=WEEKLY;BYDAY=MO,WE,FR',
        2 => 'FREQ=MONTHLY;BYMONTHDAY=${1 + i % 28}',
        3 => 'FREQ=YEARLY;BYMONTH=${9 + i % 4}',
        _ => null,
      };
      events.add(timed('e$i', wall, tz: i.isEven ? hcm : ny, rrule: rule));
    }
    // Dựng ba lần, lấy lần nhanh nhất (Q337): máy đang bận chỉ làm chậm đi.
    late EventIndex idx;
    final elapsed = await fastestOf(3, () async {
      final sw = Stopwatch()..start();
      idx = EventIndex.build(data(events), hcm);
      sw.stop();
      return sw.elapsed;
    });
    expect(elapsed.inMilliseconds, lessThan(2000), reason: 'mất ${elapsed.inMilliseconds} ms');
    var total = 0;
    for (var d = DateTime(2026, 9, 1); !d.isAfter(DateTime(2026, 12, 31)); d = DateTime(d.year, d.month, d.day + 1)) {
      total += idx.on(d).length;
    }
    expect(total, greaterThan(20000), reason: '200 sự kiện hằng ngày x ~122 ngày đã cho ~24 000 lần xảy ra');
  });
}

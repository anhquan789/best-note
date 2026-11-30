import 'dart:math';

import 'package:best_note/core/utils/rrule.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rrule_reference.dart';
import 'rrule_rfc_table.dart';

const ny = 'America/New_York';
final far = DateTime.utc(2100); // cửa sổ rộng: các ca bảng tự giới hạn bằng COUNT/UNTIL/take

List<DateTime> walls(List<DateTime> utc, String tz) => [for (final u in utc) wallTime(u, tz)];

void main() {
  group('RRule.parse', () {
    test('đọc đủ các phần được hỗ trợ', () {
      final r = RRule.parse('FREQ=MONTHLY;INTERVAL=2;COUNT=10;BYDAY=1SU,-1SU,MO;BYMONTHDAY=1,-1;BYMONTH=3,4;BYSETPOS=-1;WKST=SU');
      expect(r.freq, RFreq.monthly);
      expect(r.interval, 2);
      expect(r.count, 10);
      expect([for (final d in r.byDay) (d.weekday, d.ordinal)], [(DateTime.sunday, 1), (DateTime.sunday, -1), (DateTime.monday, null)]);
      expect(r.byMonthDay, [1, -1]);
      expect(r.byMonth, [3, 4]);
      expect(r.bySetPos, [-1]);
      expect(r.wkst, DateTime.sunday);
    });

    test('chấp nhận tiền tố RRULE: và mặc định interval=1, wkst=thứ hai', () {
      final r = RRule.parse('RRULE:FREQ=DAILY');
      expect((r.freq, r.interval, r.count, r.until, r.wkst), (RFreq.daily, 1, null, null, DateTime.monday));
    });

    test('UNTIL dạng ngày và dạng UTC', () {
      final d = RRule.parse('FREQ=DAILY;UNTIL=19971224');
      expect((d.until, d.untilIsDate), (DateTime.utc(1997, 12, 24), true));
      final t = RRule.parse('FREQ=DAILY;UNTIL=19971224T170000Z');
      expect((t.until, t.untilIsDate), (DateTime.utc(1997, 12, 24, 17), false));
    });

    test('toRfc ra dạng chuẩn và parse lại cho cùng luật', () {
      final r = RRule.parse('FREQ=WEEKLY;BYDAY=MO,WE;INTERVAL=2;COUNT=6;WKST=SU');
      final again = RRule.parse(r.toRfc());
      expect(again.toRfc(), r.toRfc());
      expect(r.toRfc(), 'FREQ=WEEKLY;INTERVAL=2;COUNT=6;BYDAY=MO,WE;WKST=SU');
    });

    test('BYDAY có thứ tự chỉ hợp lệ với MONTHLY/YEARLY (RFC 5545)', () {
      expect(() => RRule.parse('FREQ=WEEKLY;BYDAY=1MO'), throwsFormatException);
      expect(() => RRule.parse('FREQ=DAILY;BYDAY=-1FR'), throwsFormatException);
      expect(RRule.parse('FREQ=YEARLY;BYDAY=20MO').byDay.single.ordinal, 20);
    });

    test('khóa không phân biệt hoa thường; khoảng trắng hai đầu được bỏ', () {
      final r = RRule.parse('  rrule:freq=weekly;byday=mo,fr  ');
      expect((r.freq, r.byDay.length), (RFreq.weekly, 2));
    });

    for (final bad in [
      '',
      'INTERVAL=2',
      'FREQ=HOURLY',
      'FREQ=DAILY;INTERVAL=0',
      'FREQ=DAILY;INTERVAL=x',
      'FREQ=DAILY;COUNT=0',
      'FREQ=DAILY;COUNT=3;UNTIL=19971224',
      'FREQ=WEEKLY;BYDAY=XX',
      'FREQ=WEEKLY;BYDAY=54MO',
      'FREQ=MONTHLY;BYMONTHDAY=0',
      'FREQ=MONTHLY;BYMONTHDAY=32',
      'FREQ=YEARLY;BYMONTH=13',
      'FREQ=MONTHLY;BYSETPOS=0',
      'FREQ=DAILY;UNTIL=zzz',
      'FREQ=DAILY;WKST=XX',
      'FREQ=YEARLY;BYYEARDAY=100', // chưa hỗ trợ: phải báo lỗi, không im lặng bỏ qua
      'FREQ=YEARLY;BYWEEKNO=20',
      'FREQ=DAILY;BYHOUR=9',
      'FREQ=DAILY;FREQ=WEEKLY',
      'FREQ=DAILY;;',
    ]) {
      test('từ chối "$bad"', () => expect(() => RRule.parse(bad), throwsFormatException));
    }
  });

  group('ví dụ RFC 5545 (kỳ vọng sinh bằng python-dateutil), giờ tường New York', () {
    for (final c in rfcCases) {
      test(c.name, () {
        final rule = RRule.parse(c.rrule);
        final start = utcFromWall(c.dtstart, ny);
        final got = expandTimed(rule, startUtc: start, tz: ny, fromUtc: start, toUtc: far, exdates: [for (final e in c.exdates) utcFromWall(e, ny)], limit: 100000);
        final w = walls(got, ny).take(c.take).toList();
        expect(w, c.expected);
        // Giờ tường luôn giữ nguyên qua giờ mùa hè.
        for (final x in w) {
          expect((x.hour, x.minute), (c.dtstart.hour, c.dtstart.minute));
        }
      });
    }
  });

  group('giờ mùa hè (New York 8/3 và 1/11/2026)', () {
    test('hằng tuần 09:00: 14:00Z trước 8/3, 13:00Z sau đó', () {
      final start = utcFromWall(DateTime(2026, 3, 1, 9), ny);
      final got = expandTimed(RRule.parse('FREQ=WEEKLY;COUNT=3'), startUtc: start, tz: ny, fromUtc: start, toUtc: far);
      expect(got, [DateTime.utc(2026, 3, 1, 14), DateTime.utc(2026, 3, 8, 13), DateTime.utc(2026, 3, 15, 13)]);
    });

    test('hằng ngày 09:00 qua 1/11 (giờ mùa hè kết thúc lúc 02:00 ngày 1/11): 13:00Z đến 31/10, 14:00Z từ 1/11', () {
      final start = utcFromWall(DateTime(2026, 10, 30, 9), ny);
      final got = expandTimed(RRule.parse('FREQ=DAILY;COUNT=4'), startUtc: start, tz: ny, fromUtc: start, toUtc: far);
      expect(got, [DateTime.utc(2026, 10, 30, 13), DateTime.utc(2026, 10, 31, 13), DateTime.utc(2026, 11, 1, 14), DateTime.utc(2026, 11, 2, 14)]);
      expect(walls(got, ny).map((w) => w.hour).toSet(), {9});
    });

    test('giờ rơi vào khoảng nhảy 02:30 ngày 8/3: đẩy tới sau khoảng nhảy; tuần sau về 02:30', () {
      final start = utcFromWall(DateTime(2026, 3, 1, 2, 30), ny);
      final got = expandTimed(RRule.parse('FREQ=WEEKLY;COUNT=3'), startUtc: start, tz: ny, fromUtc: start, toUtc: far);
      expect(got[0], DateTime.utc(2026, 3, 1, 7, 30)); // 02:30 EST
      expect(got[1], DateTime.utc(2026, 3, 8, 7, 30)); // 02:30 không tồn tại → 03:30 EDT
      expect(got[2], DateTime.utc(2026, 3, 15, 6, 30)); // 02:30 EDT
    });

    test('Tokyo (không có giờ mùa hè) giữ nguyên khoảng cách 24 giờ', () {
      final start = utcFromWall(DateTime(2026, 3, 1, 9), 'Asia/Tokyo');
      final got = expandTimed(RRule.parse('FREQ=DAILY;COUNT=10'), startUtc: start, tz: 'Asia/Tokyo', fromUtc: start, toUtc: far);
      for (var i = 1; i < got.length; i++) {
        expect(got[i].difference(got[i - 1]), const Duration(hours: 24));
      }
    });
  });

  group('ca biên', () {
    final s0 = utcFromWall(DateTime(2026, 1, 31, 9), 'UTC');
    List<DateTime> utcExp(String rule, {int limit = 1000, DateTime? from, DateTime? to}) => expandTimed(RRule.parse(rule), startUtc: s0, tz: 'UTC', fromUtc: from ?? s0, toUtc: to ?? DateTime.utc(2027, 12, 31), limit: limit);

    test('ngày 31 hằng tháng bỏ tháng không có ngày 31', () {
      expect(utcExp('FREQ=MONTHLY;COUNT=6').map((d) => d.month), [1, 3, 5, 7, 8, 10]);
    });

    test('29/2 hằng năm chỉ rơi vào năm nhuận (2024, 2028, 2032)', () {
      final start = DateTime.utc(2024, 2, 29, 9);
      final got = expandTimed(RRule.parse('FREQ=YEARLY;COUNT=3'), startUtc: start, tz: 'UTC', fromUtc: start, toUtc: DateTime.utc(2100));
      expect(got.map((d) => d.year), [2024, 2028, 2032]);
    });

    test('BYMONTHDAY=-1: ngày cuối tháng kể cả 29/2/2028 và 28/2/2027', () {
      final got = expandTimed(RRule.parse('FREQ=MONTHLY;BYMONTHDAY=-1;COUNT=26'), startUtc: DateTime.utc(2026, 1, 31, 9), tz: 'UTC', fromUtc: DateTime.utc(2026), toUtc: DateTime.utc(2100));
      expect(got.firstWhere((d) => d.year == 2027 && d.month == 2).day, 28);
      expect(got.firstWhere((d) => d.year == 2028 && d.month == 2).day, 29);
    });

    test('UNTIL dạng UTC: bao gồm đúng mốc, loại sau mốc 1 giây', () {
      final start = DateTime.utc(2026, 10, 5, 9);
      final got = expandTimed(RRule.parse('FREQ=DAILY;UNTIL=20261007T090000Z'), startUtc: start, tz: 'UTC', fromUtc: start, toUtc: DateTime.utc(2027));
      expect(got.last, DateTime.utc(2026, 10, 7, 9));
      final before = expandTimed(RRule.parse('FREQ=DAILY;UNTIL=20261007T085959Z'), startUtc: start, tz: 'UTC', fromUtc: start, toUtc: DateTime.utc(2027));
      expect(before.last, DateTime.utc(2026, 10, 6, 9));
    });

    test('UNTIL dạng ngày với sự kiện có giờ: so theo NGÀY tường (bao gồm cả ngày đó)', () {
      final start = utcFromWall(DateTime(2026, 10, 5, 23, 30), 'Asia/Tokyo'); // 14:30Z
      final got = expandTimed(RRule.parse('FREQ=DAILY;UNTIL=20261007'), startUtc: start, tz: 'Asia/Tokyo', fromUtc: start, toUtc: DateTime.utc(2027));
      expect(walls(got, 'Asia/Tokyo').map((w) => w.day), [5, 6, 7]);
    });

    test('COUNT tính cả lần bị EXDATE loại', () {
      final start = DateTime.utc(2026, 10, 5, 9);
      final got = expandTimed(RRule.parse('FREQ=DAILY;COUNT=5'), startUtc: start, tz: 'UTC', fromUtc: start, toUtc: DateTime.utc(2027), exdates: [DateTime.utc(2026, 10, 7, 9)]);
      expect(got.map((d) => d.day), [5, 6, 8, 9]);
    });

    test('cửa sổ [from, to): đúng mốc from được lấy, đúng mốc to bị loại', () {
      final start = DateTime.utc(2026, 10, 5, 9);
      final got = expandTimed(RRule.parse('FREQ=DAILY'), startUtc: start, tz: 'UTC', fromUtc: DateTime.utc(2026, 10, 7, 9), toUtc: DateTime.utc(2026, 10, 9, 9));
      expect(got, [DateTime.utc(2026, 10, 7, 9), DateTime.utc(2026, 10, 8, 9)]);
    });

    test('cửa sổ trước dtstart: rỗng; sau khi COUNT/UNTIL hết: rỗng', () {
      final start = DateTime.utc(2026, 10, 5, 9);
      expect(expandTimed(RRule.parse('FREQ=DAILY'), startUtc: start, tz: 'UTC', fromUtc: DateTime.utc(2026, 1, 1), toUtc: DateTime.utc(2026, 10, 5, 9)), isEmpty);
      expect(expandTimed(RRule.parse('FREQ=DAILY;COUNT=3'), startUtc: start, tz: 'UTC', fromUtc: DateTime.utc(2026, 11, 1), toUtc: DateTime.utc(2027)), isEmpty);
      expect(expandTimed(RRule.parse('FREQ=DAILY;UNTIL=20261010'), startUtc: start, tz: 'UTC', fromUtc: DateTime.utc(2026, 11, 1), toUtc: DateTime.utc(2027)), isEmpty);
    });

    test('limit cắt số lần trả về (giữ các lần đầu trong cửa sổ)', () {
      final got = utcExp('FREQ=DAILY', limit: 100);
      expect(got.length, 100);
      expect(got.first, s0);
      expect(got[99], s0.add(const Duration(days: 99)));
    });

    test('luật không bao giờ khớp (30/2) kết thúc và trả rỗng, không lặp vô hạn', () {
      final start = DateTime.utc(2026, 1, 1, 9);
      final sw = Stopwatch()..start();
      final got = expandTimed(RRule.parse('FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=30'), startUtc: start, tz: 'UTC', fromUtc: start, toUtc: DateTime.utc(2100));
      expect(got, isEmpty);
      expect(sw.elapsedMilliseconds, lessThan(1500));
    });

    test('dtstart rất xa trong quá khứ + hằng ngày: nhảy thẳng tới cửa sổ, không duyệt 13 000 ngày', () {
      final start = DateTime.utc(1990, 1, 1, 9);
      final from = DateTime.utc(2026, 10, 1);
      final sw = Stopwatch()..start();
      final got = expandTimed(RRule.parse('FREQ=DAILY;INTERVAL=3'), startUtc: start, tz: 'UTC', fromUtc: from, toUtc: DateTime.utc(2026, 10, 15));
      expect(sw.elapsedMilliseconds, lessThan(200));
      // (2026-10-01 - 1990-01-01) = 13 422 ngày; 13422 % 3 == 0 → 1/10 là một lần xảy ra.
      expect(got.map((d) => d.toIso8601String()), ['2026-10-01T09:00:00.000Z', '2026-10-04T09:00:00.000Z', '2026-10-07T09:00:00.000Z', '2026-10-10T09:00:00.000Z', '2026-10-13T09:00:00.000Z']);
    });

    test('hằng tuần với dtstart xa trong quá khứ vẫn khớp tuần cách nhau (INTERVAL=2)', () {
      final start = DateTime.utc(1990, 1, 1, 9); // thứ hai
      final got = expandTimed(RRule.parse('FREQ=WEEKLY;INTERVAL=2'), startUtc: start, tz: 'UTC', fromUtc: DateTime.utc(2026, 10, 1), toUtc: DateTime.utc(2026, 11, 1));
      for (final d in got) {
        expect(d.weekday, DateTime.monday);
        expect(d.difference(start).inDays % 14, 0);
      }
      expect(got, isNotEmpty);
    });
  });

  group('cả ngày (ngày thuần, không múi giờ)', () {
    test('hằng tuần thứ hai và thứ sáu', () {
      final got = expandDates(RRule.parse('FREQ=WEEKLY;BYDAY=MO,FR;COUNT=4'), startDate: DateTime.utc(2026, 10, 5), fromDay: DateTime.utc(2026, 10, 1), toDay: DateTime.utc(2026, 12, 31));
      expect(got, [DateTime.utc(2026, 10, 5), DateTime.utc(2026, 10, 9), DateTime.utc(2026, 10, 12), DateTime.utc(2026, 10, 16)]);
    });

    test('ngày 31 hằng tháng và cửa sổ bao gồm hai đầu', () {
      final got = expandDates(RRule.parse('FREQ=MONTHLY'), startDate: DateTime.utc(2026, 1, 31), fromDay: DateTime.utc(2026, 3, 31), toDay: DateTime.utc(2026, 7, 31));
      expect(got, [DateTime.utc(2026, 3, 31), DateTime.utc(2026, 5, 31), DateTime.utc(2026, 7, 31)]);
    });

    test('EXDATE và UNTIL (UNTIL có Z cũng so theo ngày)', () {
      final got = expandDates(RRule.parse('FREQ=DAILY;UNTIL=20261008T000000Z'), startDate: DateTime.utc(2026, 10, 5), fromDay: DateTime.utc(2026, 10, 1), toDay: DateTime.utc(2026, 12, 31), exdates: [DateTime.utc(2026, 10, 6)]);
      expect(got, [DateTime.utc(2026, 10, 5), DateTime.utc(2026, 10, 7), DateTime.utc(2026, 10, 8)]);
    });

    test('limit và cửa sổ trước dtstart', () {
      expect(expandDates(RRule.parse('FREQ=DAILY'), startDate: DateTime.utc(2026, 10, 5), fromDay: DateTime.utc(2026, 1, 1), toDay: DateTime.utc(2026, 10, 4)), isEmpty);
      expect(expandDates(RRule.parse('FREQ=DAILY'), startDate: DateTime.utc(2026, 10, 5), fromDay: DateTime.utc(2026, 10, 5), toDay: DateTime.utc(2030), limit: 7).length, 7);
    });
  });

  group('so với bản tham chiếu viết riêng trong test (ngẫu nhiên có seed)', () {
    const zones = ['America/New_York', 'Asia/Tokyo', 'Asia/Ho_Chi_Minh', 'UTC', 'Europe/London', 'Australia/Sydney'];

    for (final seed in [20261130, 7, 42, 1999]) {
      test('seed $seed: 150 luật ngẫu nhiên trùng khớp', () {
        final r = Random(seed);
        for (var i = 0; i < 150; i++) {
          final startDay = DateTime.utc(2020 + r.nextInt(10), 1 + r.nextInt(12), 1 + r.nextInt(28));
          final wall = DateTime(startDay.year, startDay.month, startDay.day, r.nextInt(24), r.nextInt(4) * 15);
          final tz = zones[r.nextInt(zones.length)];
          final spec = randomSpec(r, startDay);
          final startUtc = utcFromWall(wall, tz);
          final windowFromDay = startDay.add(Duration(days: r.nextInt(400)));
          final windowToDay = windowFromDay.add(Duration(days: 20 + r.nextInt(700)));

          final all = referenceDays(spec, startDay, windowToDay.add(const Duration(days: 2)));
          // Áp EXDATE ngẫu nhiên trên các lần có thật.
          final ex = [for (final d in all) if (r.nextInt(6) == 0) d];
          final fromUtc = utcFromWall(DateTime(windowFromDay.year, windowFromDay.month, windowFromDay.day), tz);
          final toUtc = utcFromWall(DateTime(windowToDay.year, windowToDay.month, windowToDay.day), tz);
          DateTime at(DateTime d) => utcFromWall(DateTime(d.year, d.month, d.day, wall.hour, wall.minute), tz);
          // UNTIL dạng ngày so theo ngày tường: bản tham chiếu đã cắt theo ngày.
          final expected = [for (final d in all) if (!ex.contains(d)) at(d)].where((u) => !u.isBefore(fromUtc) && u.isBefore(toUtc)).toList();

          final rule = spec.toRule();
          final got = expandTimed(RRule.parse(rule), startUtc: startUtc, tz: tz, fromUtc: fromUtc, toUtc: toUtc, exdates: [for (final d in ex) at(d)], limit: 100000);
          expect(got, expected, reason: 'seed=$seed #$i rule=$rule start=$wall tz=$tz window=$fromUtc..$toUtc ex=${ex.length}');
        }
      });
    }

    test('cả ngày: 200 luật ngẫu nhiên trùng khớp', () {
      final r = Random(99);
      for (var i = 0; i < 200; i++) {
        final startDay = DateTime.utc(2020 + r.nextInt(10), 1 + r.nextInt(12), 1 + r.nextInt(28));
        final spec = randomSpec(r, startDay);
        final fromDay = startDay.add(Duration(days: r.nextInt(300)));
        final toDay = fromDay.add(Duration(days: 20 + r.nextInt(600)));
        final expected = [for (final d in referenceDays(spec, startDay, toDay)) if (!d.isBefore(fromDay)) d];
        final got = expandDates(RRule.parse(spec.toRule()), startDate: startDay, fromDay: fromDay, toDay: toDay, limit: 100000);
        expect(got, expected, reason: '#$i rule=${spec.toRule()} start=$startDay window=$fromDay..$toDay');
      }
    });
  });
}

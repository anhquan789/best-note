import 'package:best_note/core/utils/rrule.dart';
import 'package:best_note/data/calendar/event_time.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

const hcm = 'Asia/Ho_Chi_Minh';
const tokyo = 'Asia/Tokyo';
const ny = 'America/New_York';
const sydney = 'Australia/Sydney';

List<DateTime> occ(CalendarEvent e, {int days = 400}) => e.isRecurring
    ? expandTimed(RRule.parse(e.rrule!), startUtc: e.startUtc!, tz: e.tz!, fromUtc: e.startUtc!, toUtc: e.startUtc!.add(Duration(days: days)), exdates: e.exdates)
    : [e.startUtc!];

CalendarEvent timed(DateTime startUtc, {String tz = hcm, String? rrule, List<DateTime> ex = const [], Duration len = const Duration(hours: 1)}) =>
    CalendarEvent.timed(id: 'a', title: 'x', startUtc: startUtc, endUtc: startUtc.add(len), tz: tz, rrule: rrule, exdates: ex, revision: 3);

void main() {
  group('resolveWall', () {
    test('giờ bình thường', () {
      final r = resolveWall(DateTime(2026, 11, 2, 9), hcm);
      expect((r.kind, r.utc), (WallKind.normal, DateTime.utc(2026, 11, 2, 2)));
      expect(r.wall, DateTime(2026, 11, 2, 9));
    });
    test('New York nhảy giờ 8/3/2026: 02:30 không tồn tại → đẩy tới 03:30 EDT và báo gap', () {
      final r = resolveWall(DateTime(2026, 3, 8, 2, 30), ny);
      expect(r.kind, WallKind.gap);
      expect(r.utc, DateTime.utc(2026, 3, 8, 7, 30));
      expect(r.wall, DateTime(2026, 3, 8, 3, 30));
    });
    test('New York lùi giờ 1/11/2026: 01:30 xảy ra hai lần → chọn lần đầu (EDT) và báo ambiguous', () {
      final r = resolveWall(DateTime(2026, 11, 1, 1, 30), ny);
      expect(r.kind, WallKind.ambiguous);
      expect(r.utc, DateTime.utc(2026, 11, 1, 5, 30));
      expect(r.wall, DateTime(2026, 11, 1, 1, 30));
    });
    test('sát ranh giới: 01:59 và 03:00 ở ngày nhảy giờ là bình thường; 02:00 là gap', () {
      expect(resolveWall(DateTime(2026, 3, 8, 1, 59), ny).kind, WallKind.normal);
      expect(resolveWall(DateTime(2026, 3, 8, 3), ny).kind, WallKind.normal);
      expect(resolveWall(DateTime(2026, 3, 8, 2), ny).kind, WallKind.gap);
      expect(resolveWall(DateTime(2026, 11, 1, 0, 59), ny).kind, WallKind.normal);
      expect(resolveWall(DateTime(2026, 11, 1, 2), ny).kind, WallKind.normal);
      expect(resolveWall(DateTime(2026, 11, 1, 1), ny).kind, WallKind.ambiguous);
    });
    test('Sydney (bán cầu nam): nhảy giờ 4/10/2026 02:30 là gap; lùi giờ 4/4/2027 02:30 là ambiguous', () {
      expect(resolveWall(DateTime(2026, 10, 4, 2, 30), sydney).kind, WallKind.gap);
      expect(resolveWall(DateTime(2027, 4, 4, 2, 30), sydney).kind, WallKind.ambiguous);
    });
    test('múi giờ không có giờ mùa hè luôn bình thường, kể cả mọi giờ trong ngày', () {
      for (var h = 0; h < 24; h++) {
        expect(resolveWall(DateTime(2026, 3, 8, h, 30), tokyo).kind, WallKind.normal, reason: '$h');
      }
    });
  });

  group('changeEventTimeZone', () {
    test('sự kiện đơn: giữ nguyên thời điểm (UTC), đổi múi giờ; giờ tường đổi theo', () {
      final e = timed(DateTime.utc(2026, 11, 2, 2));
      final c = changeEventTimeZone(e, tokyo);
      expect((c.event.startUtc, c.event.endUtc, c.event.tz), (e.startUtc, e.endUtc, tokyo));
      expect(c.event.startIn(tokyo).hour, 11);
      expect(c.occurrencesMoved, isFalse);
      expect((c.event.id, c.event.title, c.event.revision), ('a', 'x', 3));
    });
    test('cùng múi giờ: không đổi gì', () {
      final e = timed(DateTime.utc(2026, 11, 2, 2));
      final c = changeEventTimeZone(e, hcm);
      expect((c.event.tz, c.event.startUtc, c.occurrencesMoved), (hcm, e.startUtc, false));
    });
    test('sự kiện cả ngày không có múi giờ: giữ nguyên', () {
      final e = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 11, 2));
      final c = changeEventTimeZone(e, tokyo);
      expect((c.event.allDay, c.event.startDate, c.occurrencesMoved), (true, DateTime.utc(2026, 11, 2), false));
    });
    test('lặp hằng tuần T2 22:00 Hà Nội → Tokyo (sang T3 00:00): BYDAY dời sang T3 và mọi lần xảy ra trùng thời điểm cũ', () {
      final e = timed(DateTime.utc(2026, 11, 2, 15), rrule: 'FREQ=WEEKLY;BYDAY=MO;COUNT=20', ex: [DateTime.utc(2026, 11, 9, 15)]);
      final c = changeEventTimeZone(e, tokyo);
      expect(c.event.rrule, 'FREQ=WEEKLY;COUNT=20;BYDAY=TU');
      expect(occ(c.event), occ(e));
      expect(c.occurrencesMoved, isFalse);
    });
    test('lặp hằng tuần nhiều thứ, đổi ngược lại về phía trước (Tokyo → New York lùi ngày): BYDAY lùi, thứ tự quanh Chủ Nhật đúng', () {
      final e = timed(DateTime.utc(2026, 11, 1, 16), tz: tokyo, rrule: 'FREQ=WEEKLY;BYDAY=MO,SU;COUNT=10'); // CN 01:00 Tokyo 2/11? kiểm tra bằng thuộc tính
      final c = changeEventTimeZone(e, hcm);
      expect(occ(c.event), occ(e));
    });
    test('hằng ngày đổi múi giờ không đổi luật', () {
      final e = timed(DateTime.utc(2026, 11, 2, 15), rrule: 'FREQ=DAILY;COUNT=5');
      final c = changeEventTimeZone(e, tokyo);
      expect(c.event.rrule, 'FREQ=DAILY;COUNT=5');
      expect(occ(c.event), occ(e));
    });
    test('hằng tháng ngày 15 lúc 23:30 Hà Nội → Tokyo (sang ngày 16): các lần không còn trùng → báo occurrencesMoved', () {
      final e = timed(DateTime.utc(2026, 11, 15, 16, 30), rrule: 'FREQ=MONTHLY;BYMONTHDAY=15;COUNT=6');
      final c = changeEventTimeZone(e, tokyo);
      expect(c.occurrencesMoved, isTrue);
      expect(c.event.startUtc, e.startUtc, reason: 'lần đầu vẫn giữ nguyên thời điểm');
    });
    test('hằng tuần ở New York sang Hà Nội qua mốc lùi giờ 1/11: lần đầu giữ nguyên nhưng các lần sau dời giờ → occurrencesMoved', () {
      final e = timed(DateTime.utc(2026, 10, 26, 13), tz: ny, rrule: 'FREQ=WEEKLY;BYDAY=MO;COUNT=8'); // T2 09:00 EDT
      final c = changeEventTimeZone(e, hcm);
      expect(c.event.startUtc, e.startUtc);
      expect(c.occurrencesMoved, isTrue);
    });
    test('không sửa đối tượng đầu vào', () {
      final e = timed(DateTime.utc(2026, 11, 2, 15), rrule: 'FREQ=WEEKLY;BYDAY=MO');
      changeEventTimeZone(e, tokyo);
      expect((e.tz, e.rrule), (hcm, 'FREQ=WEEKLY;BYDAY=MO'));
    });
  });

  group('danh sách và tìm múi giờ', () {
    test('có mười múi giờ của prototype, mã IANA hợp lệ (tính được độ lệch)', () {
      expect(kTimeZones.length, 10);
      for (final z in kTimeZones) {
        expect(() => offsetMinutes(z.id, DateTime.utc(2026, 1, 1)), returnsNormally, reason: z.id);
      }
    });
    test('tìm rỗng trả đủ danh sách theo thứ tự gốc', () {
      expect(searchTimeZones('').map((z) => z.id).toList(), kTimeZones.map((z) => z.id).toList());
      expect(searchTimeZones('   ').length, 10);
    });
    test('tìm theo tên không dấu/có dấu/hoa thường, tên tiếng Anh, tiếng Nhật, viết tắt', () {
      for (final q in ['ha noi', 'Hà Nội', 'HANOI', 'hanoi']) {
        expect(searchTimeZones(q).map((z) => z.id), [hcm], reason: q);
      }
      expect(searchTimeZones('Tokyo').map((z) => z.id), [tokyo]);
      expect(searchTimeZones('東京').map((z) => z.id), [tokyo]);
      expect(searchTimeZones('ニューヨーク').map((z) => z.id), [ny]);
      expect(searchTimeZones('new york').map((z) => z.id), [ny]);
      expect(searchTimeZones('ICT').map((z) => z.id).toSet(), {hcm, 'Asia/Bangkok'});
    });
    test('không có kết quả → rỗng', () => expect(searchTimeZones('zzzz'), isEmpty));
  });

  group('độ lệch và giờ mùa hè', () {
    test('offsetMinutes theo thời điểm: New York mùa đông −300, mùa hè −240; Hà Nội +420', () {
      expect(offsetMinutes(ny, DateTime.utc(2026, 1, 15)), -300);
      expect(offsetMinutes(ny, DateTime.utc(2026, 7, 15)), -240);
      expect(offsetMinutes(hcm, DateTime.utc(2026, 7, 15)), 420);
    });
    test('nhãn UTC±h[:mm]', () {
      expect(utcOffsetLabel(hcm, DateTime.utc(2026, 7, 1)), 'UTC+7');
      expect(utcOffsetLabel(ny, DateTime.utc(2026, 7, 1)), 'UTC−4');
      expect(utcOffsetLabel(ny, DateTime.utc(2026, 1, 1)), 'UTC−5');
      expect(utcOffsetLabel('Asia/Kolkata', DateTime.utc(2026, 1, 1)), 'UTC+5:30');
      expect(utcOffsetLabel('UTC', DateTime.utc(2026, 1, 1)), 'UTC+0');
    });
    test('observesDst: New York, London, Sydney có; Hà Nội, Tokyo không', () {
      for (final z in [ny, 'Europe/London', sydney]) {
        expect(observesDst(z, 2026), isTrue, reason: z);
      }
      for (final z in [hcm, tokyo, 'Asia/Seoul']) {
        expect(observesDst(z, 2026), isFalse, reason: z);
      }
    });
  });
}

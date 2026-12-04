import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
final nov2 = DateTime.utc(2026, 11, 2, 2); // thứ Hai 09:00 giờ Việt Nam
final nov9 = DateTime.utc(2026, 11, 9, 2);
final nov16 = DateTime.utc(2026, 11, 16, 2);
final nov23 = DateTime.utc(2026, 11, 23, 2);

CalendarEvent weekly({String id = 's', String rule = 'FREQ=WEEKLY'}) => CalendarEvent.timed(id: id, title: 'Họp tuần', startUtc: nov2, endUtc: nov2.add(const Duration(hours: 1)), tz: vn, rrule: rule, revision: 4);

CalendarEvent edited(CalendarEvent s, {DateTime? start, String? rrule, bool clearRule = false}) => CalendarEvent.timed(
      id: s.id,
      title: s.title,
      startUtc: start ?? nov16,
      endUtc: (start ?? nov16).add(const Duration(hours: 1)),
      tz: s.tz!,
      rrule: clearRule ? null : (rrule ?? s.rrule),
      revision: s.revision,
    );

void main() {
  var n = 0;
  setUp(() => n = 0);
  String newId() => 'new-${n++}';

  group('sửa theo phạm vi', () {
    test('chỉ lần này: liên kết của lần đó chuyển sang sự kiện đơn mới (tờ riêng của lần đó)', () {
      final c = applyScopedEdit(weekly(), nov16, edited(weekly()), EditScope.thisOnly, newId: newId);
      final op = c.linkOps.single as MoveLink;
      expect([op.fromEvent, op.fromOccurrence, op.toEvent, op.toOccurrence], ['s', nov16, 'new-0', null]);
    });

    test('từ đây trở đi (vẫn lặp): liên kết các lần ≥ lần này chuyển sang chuỗi mới, tờ cả chuỗi được sao chép sang', () {
      final c = applyScopedEdit(weekly(), nov16, edited(weekly()), EditScope.thisAndFollowing, newId: newId);
      final op = c.linkOps.single as MoveLinksFrom;
      expect([op.fromEvent, op.cut, op.toEvent], ['s', nov16, 'new-0']);
    });

    test('từ đây trở đi và đổi thành không lặp: liên kết của lần này thành tờ của sự kiện đơn mới, các lần sau bị gỡ', () {
      final c = applyScopedEdit(weekly(), nov16, edited(weekly(), clearRule: true), EditScope.thisAndFollowing, newId: newId);
      expect(c.linkOps.length, 2);
      final move = c.linkOps[0] as MoveLink;
      expect([move.fromEvent, move.fromOccurrence, move.toEvent, move.toOccurrence], ['s', nov16, 'new-0', null]);
      final drop = c.linkOps[1] as DropLinksFrom;
      expect([drop.eventId, drop.cut], ['s', nov16]);
    });

    test('từ đây trở đi tại lần ĐẦU tiên = sửa tất cả: không chuyển liên kết', () {
      final c = applyScopedEdit(weekly(), nov2, edited(weekly(), start: nov2), EditScope.thisAndFollowing, newId: newId);
      expect(c.linkOps, isEmpty);
    });

    test('tất cả, đổi thành không lặp: gỡ liên kết theo lần, giữ tờ cả chuỗi', () {
      final c = applyScopedEdit(weekly(), nov16, edited(weekly(), start: nov16, clearRule: true), EditScope.all, newId: newId);
      expect(c.linkOps.single, isA<DropOccurrenceLinks>().having((o) => o.eventId, 'eventId', 's'));
    });

    test('tất cả, đổi giờ bắt đầu +1 giờ: liên kết theo lần được dời theo +1 giờ để vẫn khớp lần xảy ra', () {
      final c = applyScopedEdit(weekly(), nov16, edited(weekly(), start: nov16.add(const Duration(hours: 1))), EditScope.all, newId: newId);
      final op = c.linkOps.single as ShiftLinks;
      expect(op.eventId, 's');
      expect(op.shift(nov9), nov9.add(const Duration(hours: 1)));
      expect(op.shift(nov23), nov23.add(const Duration(hours: 1)));
    });

    test('tất cả, không đổi giờ và vẫn lặp: không có việc với liên kết', () {
      final c = applyScopedEdit(weekly(), nov16, edited(weekly()), EditScope.all, newId: newId);
      expect(c.linkOps, isEmpty);
    });

    test('sự kiện không lặp: sửa không động tới liên kết', () {
      final single = CalendarEvent.timed(id: 'x', title: 'Một lần', startUtc: nov2, endUtc: nov2.add(const Duration(hours: 1)), tz: vn, revision: 1);
      expect(applyScopedEdit(single, nov2, edited(single, start: nov2), EditScope.all, newId: newId).linkOps, isEmpty);
    });
  });

  group('xóa theo phạm vi', () {
    test('chỉ lần này: gỡ đúng liên kết của lần đó', () {
      final op = applyScopedDelete(weekly(), nov16, EditScope.thisOnly).linkOps.single as DropLink;
      expect([op.eventId, op.occurrence], ['s', nov16]);
    });

    test('từ lần này trở đi (không phải lần đầu): gỡ liên kết theo lần từ đó trở đi, giữ các lần trước và tờ cả chuỗi', () {
      final op = applyScopedDelete(weekly(), nov16, EditScope.thisAndFollowing).linkOps.single as DropLinksFrom;
      expect([op.eventId, op.cut], ['s', nov16]);
    });

    test('xóa cả chuỗi (tất cả, từ lần đầu, không lặp): để lớp dữ liệu gỡ mọi liên kết của sự kiện bị xóa; không có LinkOp riêng', () {
      expect(applyScopedDelete(weekly(), nov16, EditScope.all).linkOps, isEmpty);
      expect(applyScopedDelete(weekly(), nov2, EditScope.thisAndFollowing).linkOps, isEmpty);
    });
  });
}

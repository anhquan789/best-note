import 'package:best_note/data/calendar/event_fields.dart';
import 'package:best_note/data/calendar/event_time.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

final _s = DateTime.utc(2026, 11, 2, 2);
CalendarEvent timed({String location = '', List<String> attendees = const [], String? rrule}) => CalendarEvent.timed(id: 'a', title: 'Họp', startUtc: _s, endUtc: _s.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', location: location, attendees: attendees, rrule: rrule, revision: 2);
CalendarEvent allDay({String location = '', List<String> attendees = const []}) => CalendarEvent.allDay(id: 'd', title: 'Hội thảo', startDate: DateTime.utc(2026, 11, 2), location: location, attendees: attendees);

void main() {
  group('mô hình', () {
    test('mặc định: không địa điểm, không người tham gia', () {
      expect(timed().location, '');
      expect(timed().attendees, isEmpty);
      expect(allDay().location, '');
    });
    test('hai dạng (có giờ, cả ngày) mang địa điểm và người tham gia', () {
      expect(timed(location: 'Phòng Sen', attendees: ['u1', 'u2']).attendees, ['u1', 'u2']);
      expect(allDay(location: 'Đà Lạt', attendees: ['u3']).location, 'Đà Lạt');
    });
    test('copyWith đổi/giữ địa điểm và người tham gia', () {
      final e = timed(location: 'A', attendees: ['u1']);
      expect(e.copyWith(title: 'Mới').location, 'A');
      expect(e.copyWith(title: 'Mới').attendees, ['u1']);
      expect(e.copyWith(location: 'B').location, 'B');
      expect(e.copyWith(attendees: ['u2', 'u3']).attendees, ['u2', 'u3']);
      expect(e.copyWith(location: '').location, '');
      expect(e.copyWith(attendees: const []).attendees, isEmpty);
      final d = allDay(location: 'A', attendees: ['u1']);
      expect(d.copyWith(location: 'B').location, 'B');
      expect(d.copyWith(title: 'x').attendees, ['u1']);
    });
    test('một lần xảy ra mang địa điểm và người tham gia của chuỗi', () {
      final o = timed(location: 'Phòng Sen', attendees: ['u1'], rrule: 'FREQ=WEEKLY').asOccurrence(DateTime.utc(2026, 11, 9, 2));
      expect(o.location, 'Phòng Sen');
      expect(o.attendees, ['u1']);
      final occ = timed(location: 'Phòng Sen', attendees: ['u1'], rrule: 'FREQ=WEEKLY').occurrencesBetween(DateTime(2026, 11, 8), DateTime(2026, 11, 16), viewerTz: 'Asia/Ho_Chi_Minh');
      expect(occ.every((e) => e.location == 'Phòng Sen'), isTrue);
    });
  });

  group('giữ nguyên qua các thao tác logic', () {
    test('đổi múi giờ giữ địa điểm và người tham gia', () {
      final c = changeEventTimeZone(timed(location: 'Phòng Sen', attendees: ['u1', 'u2']), 'Asia/Tokyo').event;
      expect(c.location, 'Phòng Sen');
      expect(c.attendees, ['u1', 'u2']);
    });
    test('sửa theo phạm vi: chỉ lần này / từ đây / tất cả đều mang giá trị của bản sửa', () {
      final series = timed(location: 'Cũ', attendees: ['u1'], rrule: 'FREQ=WEEKLY;COUNT=8');
      final at = DateTime.utc(2026, 11, 16, 2);
      CalendarEvent edited() => CalendarEvent.timed(id: 'a', title: 'Họp', startUtc: at, endUtc: at.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: series.rrule, location: 'Mới', attendees: ['u1', 'u2'], revision: 2);
      var n = 0;
      String newId() => 'n${n++}';
      final one = applyScopedEdit(series, at, edited(), EditScope.thisOnly, newId: newId);
      expect(one.upserts.firstWhere((e) => e.id == 'n0').location, 'Mới');
      expect(one.upserts.firstWhere((e) => e.id == 'a').location, 'Cũ', reason: 'chuỗi giữ nguyên');
      final fut = applyScopedEdit(series, at, edited(), EditScope.thisAndFollowing, newId: newId);
      expect(fut.upserts.firstWhere((e) => e.id == 'a').location, 'Cũ');
      expect(fut.upserts.firstWhere((e) => e.id != 'a').attendees, ['u1', 'u2']);
      final all = applyScopedEdit(series, at, edited(), EditScope.all, newId: newId);
      expect(all.upserts.single.location, 'Mới');
      expect(all.upserts.single.attendees, ['u1', 'u2']);
    });
    test('sửa tất cả của sự kiện cả ngày cũng mang giá trị mới', () {
      final s = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 11, 2), rrule: 'FREQ=DAILY;COUNT=5', location: 'Cũ');
      final e = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 11, 3), rrule: 'FREQ=DAILY;COUNT=5', location: 'Mới', attendees: ['u9']);
      final r = applyScopedEdit(s, DateTime.utc(2026, 11, 3), e, EditScope.all, newId: () => 'z').upserts.single;
      expect(r.location, 'Mới');
      expect(r.attendees, ['u9']);
    });
    test('payload đồng bộ có địa điểm và người tham gia', () {
      final p = eventPayload(timed(location: 'Phòng Sen', attendees: ['u1', 'u2']));
      expect(p['location'], 'Phòng Sen');
      expect(p['attendees'], ['u1', 'u2']);
      expect(eventPayload(timed())['attendees'], isEmpty);
    });
  });

  group('kiểm địa điểm', () {
    test('cắt khoảng trắng; rỗng hợp lệ; tối đa 200 ký tự (đếm theo ký tự, kể cả emoji)', () {
      expect(validateEventLocation(''), isNull);
      expect(validateEventLocation('   '), isNull);
      expect(validateEventLocation('a' * maxEventLocation), isNull);
      expect(validateEventLocation(' ${'a' * maxEventLocation} '), isNull, reason: 'khoảng trắng đầu cuối không tính');
      expect(validateEventLocation('a' * (maxEventLocation + 1)), isNotNull);
      expect(validateEventLocation('😀' * maxEventLocation), isNull);
      expect(validateEventLocation('😀' * (maxEventLocation + 1)), isNotNull);
    });
  });

  group('người tham gia chỉ trong danh sách thành viên', () {
    test('invalidAttendees trả các mã không phải thành viên (giữ thứ tự, không trùng)', () {
      expect(invalidAttendees(['u1', 'x', 'u2', 'x', 'y'], {'u1', 'u2'}), ['x', 'y']);
      expect(invalidAttendees(['u1'], {'u1'}), isEmpty);
      expect(invalidAttendees(const [], {'u1'}), isEmpty);
      expect(invalidAttendees(['u1'], const {}), ['u1']);
    });
    test('normalizeAttendees bỏ trùng và mã rỗng, giữ thứ tự xuất hiện đầu tiên', () {
      expect(normalizeAttendees(['u2', 'u1', 'u2', '', ' ', 'u1']), ['u2', 'u1']);
      expect(normalizeAttendees(const []), isEmpty);
    });
  });
}

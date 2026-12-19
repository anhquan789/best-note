import 'package:best_note/data/meeting/event_note_source.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';

// Họp hằng tuần thứ Sáu 09:00 (giờ Việt Nam = 02:00 UTC), bắt đầu 2026-10-02.
CalendarEvent weekly({List<DateTime> exdates = const []}) => CalendarEvent.timed(id: 'e1', title: 'Họp tuần', startUtc: DateTime.utc(2026, 10, 2, 2), endUtc: DateTime.utc(2026, 10, 2, 3), tz: vn, rrule: 'FREQ=WEEKLY;BYDAY=FR', exdates: exdates);
CalendarEvent single({String noteId = ''}) => CalendarEvent.timed(id: 'e2', title: 'Phỏng vấn', startUtc: DateTime.utc(2026, 11, 3, 3), endUtc: DateTime.utc(2026, 11, 3, 4), tz: vn, noteId: noteId);
CalendarEvent daily() => CalendarEvent.allDay(id: 'e3', title: 'Nghỉ', startDate: DateTime.utc(2026, 10, 5), rrule: 'FREQ=DAILY');

DateTime fri(int n) => DateTime.utc(2026, 10, 2 + 7 * (n - 1), 2);

/// SCR-EVN-NOTE: ghi chú này thuộc sự kiện/lần họp nào (dùng bảng liên kết `event_notes` đã có).
void main() {
  test('tờ của một lần họp: trả sự kiện, lần họp và số thứ tự trong chuỗi', () {
    final s = eventNoteSource('n3', [weekly()], [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(3), noteId: 'n3')], viewerTz: vn)!;
    expect(s.event.id, 'e1');
    expect(s.occurrenceStartUtc, fri(3));
    expect(s.ordinal, 3);
    expect(s.isSeriesNote, isFalse);
  });

  test('lần đầu là lần 1; lần ở xa vẫn đếm đúng', () {
    List<EventNoteLink> l(int n) => [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(n), noteId: 'x')];
    expect(eventNoteSource('x', [weekly()], l(1), viewerTz: vn)!.ordinal, 1);
    expect(eventNoteSource('x', [weekly()], l(40), viewerTz: vn)!.ordinal, 40);
  });

  test('lần bị loại khỏi chuỗi không được đếm', () {
    final s = eventNoteSource('x', [weekly(exdates: [fri(2)])], [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(4), noteId: 'x')], viewerTz: vn)!;
    expect(s.ordinal, 3, reason: 'lần 2 đã bị loại nên lần thứ 4 theo lịch là lần thứ 3 thật sự diễn ra');
  });

  test('tờ của cả chuỗi: không có lần họp và không có số thứ tự', () {
    final s = eventNoteSource('n9', [weekly()], [const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n9')], viewerTz: vn)!;
    expect((s.isSeriesNote, s.occurrenceStartUtc, s.ordinal), (true, null, null));
  });

  test('sự kiện không lặp có noteId trùng (không có liên kết): vẫn nhận ra, không có số thứ tự', () {
    final s = eventNoteSource('n5', [single(noteId: 'n5')], const [], viewerTz: vn)!;
    expect((s.event.id, s.occurrenceStartUtc, s.ordinal), ('e2', null, null));
  });

  test('sự kiện cả ngày lặp theo ngày: đếm theo ngày', () {
    final s = eventNoteSource('x', [daily()], [EventNoteLink(eventId: 'e3', occurrenceStartUtc: DateTime.utc(2026, 10, 9), noteId: 'x')], viewerTz: vn)!;
    expect(s.ordinal, 5);
  });

  test('ghi chú thường (không thuộc sự kiện nào) → null', () {
    expect(eventNoteSource('n1', [weekly(), single()], [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(1), noteId: 'n9')], viewerTz: vn), isNull);
  });

  test('sự kiện đã bị xóa (liên kết còn trỏ tới sự kiện không có): ghi chú không còn "từ sự kiện" → null', () {
    expect(eventNoteSource('n3', [single()], [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(3), noteId: 'n3')], viewerTz: vn), isNull);
  });

  test('lần họp không còn trong chuỗi (giờ không theo luật lặp): vẫn trả sự kiện nhưng không có số thứ tự', () {
    final s = eventNoteSource('n3', [weekly()], [EventNoteLink(eventId: 'e1', occurrenceStartUtc: DateTime.utc(2026, 10, 3, 5), noteId: 'n3')], viewerTz: vn)!;
    expect(s.event.id, 'e1');
    expect(s.ordinal, isNull);
  });
}

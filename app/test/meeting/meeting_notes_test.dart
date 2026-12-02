import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEvent timed(String id, DateTime s, {String title = 'Họp kế hoạch', String tz = 'Asia/Ho_Chi_Minh', String? rrule}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: s, endUtc: s.add(const Duration(hours: 1)), tz: tz, rrule: rrule);

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph, bool done = false}) => DocBlock(id: id, kind: kind, text: text, done: done);

void main() {
  var ids = 0;
  setUp(() => ids = 0);
  String newId() => 'id-${ids++}';
  final now = DateTime.utc(2026, 11, 20, 8);
  final occ = DateTime.utc(2026, 11, 20, 2); // 09:00 20/11 giờ Việt Nam

  group('tên và nội dung tờ họp', () {
    test('tờ của MỘT lần: "<tên sự kiện> · dd/MM/yyyy" theo ngày ở múi giờ của sự kiện', () {
      final r = buildMeetingNote(timed('e1', occ), occurrenceStartUtc: occ, newId: newId, now: now, actorId: 'u1');
      expect(r.doc.title, 'Họp kế hoạch · 20/11/2026');
    });

    test('ngày theo múi giờ sự kiện, không theo UTC: 18:00Z ngày 20 là ngày 21 ở Việt Nam, ngày 20 ở New York', () {
      final late = DateTime.utc(2026, 11, 20, 18);
      expect(buildMeetingNote(timed('e', late), occurrenceStartUtc: late, newId: newId, now: now, actorId: 'u').doc.title, endsWith('21/11/2026'));
      expect(buildMeetingNote(timed('e', late, tz: 'America/New_York'), occurrenceStartUtc: late, newId: newId, now: now, actorId: 'u').doc.title, endsWith('20/11/2026'));
    });

    test('sự kiện cả ngày dùng ngày của lần xảy ra; tên tiếng Nhật giữ nguyên; tên rỗng vẫn có ngày', () {
      final all = CalendarEvent.allDay(id: 'a', title: '顧客訪問', startDate: DateTime.utc(2026, 12, 5));
      expect(buildMeetingNote(all, occurrenceStartUtc: DateTime.utc(2026, 12, 5), newId: newId, now: now, actorId: 'u').doc.title, '顧客訪問 · 05/12/2026');
      expect(buildMeetingNote(timed('e', occ, title: ''), occurrenceStartUtc: occ, newId: newId, now: now, actorId: 'u').doc.title, 'Cuộc họp · 20/11/2026');
    });

    test('tờ của CẢ CHUỖI (không có lần xảy ra): "<tên> (cả chuỗi)"', () {
      final r = buildMeetingNote(timed('e1', occ, rrule: 'FREQ=WEEKLY'), newId: newId, now: now, actorId: 'u1');
      expect(r.doc.title, 'Họp kế hoạch (cả chuỗi)');
    });

    test('khung nội dung: Chương trình, Ghi chú, Việc cần làm (có một việc trống); id duy nhất; ghi chú mới revision 1, tác giả và thời điểm đúng', () {
      final r = buildMeetingNote(timed('e1', occ), occurrenceStartUtc: occ, newId: newId, now: now, actorId: 'u7');
      expect(r.doc.blocks.where((x) => x.kind == DocBlockKind.heading).map((x) => x.text), ['Chương trình', 'Ghi chú', 'Việc cần làm']);
      expect(r.doc.blocks.last.kind, DocBlockKind.task);
      expect({r.doc.id, ...r.doc.blocks.map((x) => x.id)}.length, r.doc.blocks.length + 1);
      expect((r.doc.revision, r.authorId, r.updatedAt, r.pinned, r.deletedAt), (1, 'u7', now, false, null));
    });
  });

  group('chuyển việc chưa xong từ buổi trước', () {
    final prev = NoteDocument(id: 'p', title: 'Họp · 13/11/2026', blocks: [
      b('a', 'Chương trình', kind: DocBlockKind.heading),
      b('b', 'Chốt phạm vi', kind: DocBlockKind.task, done: true),
      b('c', 'Gửi báo giá', kind: DocBlockKind.task),
      b('d', 'ghi chú thường'),
      b('e', 'Đặt phòng họp', kind: DocBlockKind.task),
      b('f', '', kind: DocBlockKind.task),
    ]);

    test('chỉ mang sang các việc CHƯA xong và có chữ, dưới đề mục "Từ buổi trước", id mới', () {
      final r = buildMeetingNote(timed('e1', occ), occurrenceStartUtc: occ, previous: prev, newId: newId, now: now, actorId: 'u1');
      final i = r.doc.blocks.indexWhere((x) => x.text == 'Từ buổi trước');
      expect(i, isNonNegative);
      expect(r.doc.blocks[i].kind, DocBlockKind.heading);
      final carried = r.doc.blocks.skip(i + 1).takeWhile((x) => x.kind == DocBlockKind.task).map((x) => (x.text, x.done)).toList();
      expect(carried, [('Gửi báo giá', false), ('Đặt phòng họp', false)]);
      expect({for (final x in r.doc.blocks) x.id}.intersection({'a', 'b', 'c', 'd', 'e', 'f'}), isEmpty);
    });

    test('buổi trước không có việc nào chưa xong: không thêm mục "Từ buổi trước"', () {
      final clean = NoteDocument(id: 'p', title: 'x', blocks: [b('a', 'xong', kind: DocBlockKind.task, done: true)]);
      final r = buildMeetingNote(timed('e1', occ), occurrenceStartUtc: occ, previous: clean, newId: newId, now: now, actorId: 'u1');
      expect(r.doc.blocks.any((x) => x.text == 'Từ buổi trước'), isFalse);
    });

    test('không làm thay đổi ghi chú của buổi trước', () {
      buildMeetingNote(timed('e1', occ), occurrenceStartUtc: occ, previous: prev, newId: newId, now: now, actorId: 'u1');
      expect(prev.blocks.map((x) => x.id), ['a', 'b', 'c', 'd', 'e', 'f']);
      expect(prev.blocks[2].done, isFalse);
    });
  });

  group('liên kết sự kiện ↔ ghi chú', () {
    final d = [for (var i = 0; i < 4; i++) DateTime.utc(2026, 11, 6 + 7 * i, 2)]; // 6, 13, 20, 27/11
    List<EventNoteLink> links() => [
          EventNoteLink(eventId: 'e1', occurrenceStartUtc: d[2], noteId: 'n20'),
          EventNoteLink(eventId: 'e1', occurrenceStartUtc: d[0], noteId: 'n06'),
          EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'nSeries'),
          EventNoteLink(eventId: 'e2', occurrenceStartUtc: d[1], noteId: 'x13'),
        ];

    test('tờ của đúng lần xảy ra; tờ cả chuỗi; không có thì null', () {
      expect(noteForOccurrence(links(), 'e1', d[2]), 'n20');
      expect(noteForOccurrence(links(), 'e1', d[1]), isNull);
      expect(seriesNoteFor(links(), 'e1'), 'nSeries');
      expect(seriesNoteFor(links(), 'e2'), isNull);
      expect(noteForOccurrence(links(), 'e2', d[2]), isNull, reason: 'không lẫn sự kiện khác');
    });

    test('tờ của lần TRƯỚC: lần gần nhất sớm hơn có tờ (bỏ qua lần không có tờ), bất kể thứ tự danh sách; lần đầu thì null', () {
      expect(previousOccurrenceNote(links(), 'e1', d[3]), 'n20');
      expect(previousOccurrenceNote(links(), 'e1', d[2]), 'n06', reason: 'lần 13/11 không có tờ nên lùi tiếp về 06/11');
      expect(previousOccurrenceNote(links(), 'e1', d[0]), isNull);
      expect(previousOccurrenceNote(links(), 'e2', d[2]), 'x13');
      expect(previousOccurrenceNote(links(), 'khong-co', d[2]), isNull);
    });

    test('gắn tờ: thay liên kết cũ của CÙNG (sự kiện, lần xảy ra), không nhân đôi; không đụng liên kết khác; không sửa danh sách gốc', () {
      final before = links();
      final after = addLink(before, const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'nMoi'));
      expect(seriesNoteFor(after, 'e1'), 'nMoi');
      expect(after.length, before.length);
      expect(noteForOccurrence(after, 'e1', d[2]), 'n20');
      expect(seriesNoteFor(before, 'e1'), 'nSeries');
      final added = addLink(before, EventNoteLink(eventId: 'e1', occurrenceStartUtc: d[3], noteId: 'n27'));
      expect(added.length, before.length + 1);
    });

    test('XÓA SỰ KIỆN: gỡ mọi liên kết của sự kiện nhưng GIỮ các ghi chú (chỉ trả danh sách liên kết, không có thao tác xóa ghi chú)', () {
      final after = removeLinksForEvent(links(), 'e1');
      expect(after.map((l) => l.noteId), ['x13']);
      expect(removeLinksForEvent(links(), 'khong-co').length, 4);
    });

    test('XÓA GHI CHÚ: gỡ mọi liên kết trỏ tới ghi chú đó, sự kiện vẫn còn', () {
      final after = removeLinksForNote(links(), 'n20');
      expect(noteForOccurrence(after, 'e1', d[2]), isNull);
      expect(after.length, 3);
    });

    test('hiệu năng: 20000 liên kết, tra tờ lần trước dưới 50 ms', () {
      final big = [for (var i = 0; i < 20000; i++) EventNoteLink(eventId: 'e${i % 50}', occurrenceStartUtc: DateTime.utc(2026, 1, 1).add(Duration(days: i)), noteId: 'n$i')];
      final sw = Stopwatch()..start();
      for (var i = 0; i < 10; i++) {
        previousOccurrenceNote(big, 'e7', DateTime.utc(2027, 6, 1));
      }
      expect(sw.elapsedMilliseconds / 10, lessThan(50));
    });
  });
}

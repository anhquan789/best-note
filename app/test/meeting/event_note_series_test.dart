import 'package:best_note/data/meeting/event_note_series.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
const ny = 'America/New_York';

// Họp thứ Sáu hằng tuần 09:00 giờ VN (02:00 UTC), bắt đầu 2026-10-02.
CalendarEvent weekly({List<DateTime> exdates = const []}) => CalendarEvent.timed(id: 'e1', title: 'Họp tuần', startUtc: DateTime.utc(2026, 10, 2, 2), endUtc: DateTime.utc(2026, 10, 2, 3), tz: vn, rrule: 'FREQ=WEEKLY;BYDAY=FR', exdates: exdates);
DateTime fri(int n) => DateTime.utc(2026, 10, 2 + 7 * (n - 1), 2);

int _n = 0;
String nid() => 'id${_n++}';
DocBlock task(String t, {bool done = false}) => DocBlock(id: nid(), kind: DocBlockKind.task, text: t, done: done);
NoteDocument doc(List<DocBlock> b) => NoteDocument(id: 'd', title: 'Họp', revision: 1, blocks: b);

void main() {
  group('seriesSessions', () {
    test('mốc "bây giờ" chia các lần đã họp và sắp tới; số thứ tự tính từ lần đầu của chuỗi', () {
      final s = seriesSessions(weekly(), const [], viewerTz: vn, nowUtc: fri(5).add(const Duration(hours: 6)), past: 3, future: 2);
      expect(s.map((x) => x.ordinal).toList(), [3, 4, 5, 6, 7]);
      expect(s.map((x) => x.state).toList(), [SessionState.held, SessionState.held, SessionState.held, SessionState.upcoming, SessionState.upcoming]);
      expect(s.first.startUtc, fri(3));
    });

    test('lần đang diễn ra tính là sắp tới/đang họp (chưa kết thúc) chứ không phải đã họp', () {
      final s = seriesSessions(weekly(), const [], viewerTz: vn, nowUtc: fri(2).add(const Duration(minutes: 30)), past: 2, future: 1);
      expect(s.firstWhere((x) => x.ordinal == 2).state, SessionState.upcoming);
      expect(s.firstWhere((x) => x.ordinal == 1).state, SessionState.held);
    });

    test('gắn đúng ghi chú theo từng lần; lần không có ghi chú để null', () {
      final links = [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(2), noteId: 'n2'), EventNoteLink(eventId: 'other', occurrenceStartUtc: fri(3), noteId: 'x'), const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'series')];
      final s = seriesSessions(weekly(), links, viewerTz: vn, nowUtc: fri(4), past: 3, future: 0);
      expect({for (final x in s) x.ordinal: x.noteId}, {1: null, 2: 'n2', 3: null});
    });

    test('lần bị loại ("chỉ lần này" bị xóa) không có trong chuỗi và không được đếm', () {
      final s = seriesSessions(weekly(exdates: [fri(2)]), const [], viewerTz: vn, nowUtc: fri(5), past: 10, future: 0);
      expect(s.map((x) => x.startUtc).toList(), [fri(1), fri(3), fri(4)]);
      expect(s.map((x) => x.ordinal).toList(), [1, 2, 3]);
    });

    test('qua giờ mùa hè: vẫn 09:00 giờ địa phương, giờ UTC dịch đúng', () {
      final e = CalendarEvent.timed(id: 'ny', title: 'Họp NY', startUtc: DateTime.utc(2026, 3, 2, 14), endUtc: DateTime.utc(2026, 3, 2, 15), tz: ny, rrule: 'FREQ=WEEKLY;BYDAY=MO');
      final s = seriesSessions(e, const [], viewerTz: ny, nowUtc: DateTime.utc(2026, 3, 20), past: 5, future: 0);
      expect(s.map((x) => x.startUtc).toList(), [DateTime.utc(2026, 3, 2, 14), DateTime.utc(2026, 3, 9, 13), DateTime.utc(2026, 3, 16, 13)]);
    });

    test('giờ bắt đầu luôn là UTC thuần (an toàn để lưu liên kết và so sánh ==)', () {
      final s = seriesSessions(weekly(), const [], viewerTz: vn, nowUtc: fri(3), past: 2, future: 1);
      expect(s.every((x) => x.startUtc.isUtc && x.startUtc.runtimeType == DateTime), isTrue);
    });

    test('sự kiện không lặp: một lần duy nhất', () {
      final e = CalendarEvent.timed(id: 's', title: 'Một lần', startUtc: DateTime.utc(2026, 10, 2, 2), endUtc: DateTime.utc(2026, 10, 2, 3), tz: vn);
      final s = seriesSessions(e, const [], viewerTz: vn, nowUtc: DateTime.utc(2026, 11, 1));
      expect(s.length, 1);
      expect((s.single.ordinal, s.single.state), (1, SessionState.held));
    });
  });

  group('carryOverCandidates / applyCarryOver', () {
    test('chỉ việc chưa xong, có chữ, và chưa có ở buổi này (so không phân biệt hoa thường, bỏ khoảng trắng)', () {
      final prev = doc([task('Gửi báo giá'), task('Đặt phòng', done: true), task('  '), task('Chốt ngân sách')]);
      final cur = doc([task('gửi báo giá  ')]);
      expect(carryOverCandidates(prev, cur), ['Chốt ngân sách']);
    });
    test('không có gì để mang → rỗng', () => expect(carryOverCandidates(doc([task('x', done: true)]), doc(const [])), isEmpty));

    test('thêm đề mục "Từ buổi trước" và các việc ở đầu, id mới, không sửa tài liệu gốc', () {
      final cur = doc([const DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'nội dung')]);
      final out = applyCarryOver(cur, ['A', 'B'], nid);
      expect(out.blocks.map((b) => (b.kind, b.text)).toList().take(3), [(DocBlockKind.heading, carryHeading), (DocBlockKind.task, 'A'), (DocBlockKind.task, 'B')]);
      expect(out.blocks.last.id, 'p');
      expect(cur.blocks.length, 1);
      expect(out.blocks.map((b) => b.id).toSet().length, out.blocks.length);
    });
    test('đã có đề mục "Từ buổi trước": việc mới xếp ngay dưới đề mục đó, không nhân đôi đề mục', () {
      final cur = doc([const DocBlock(id: 'h', kind: DocBlockKind.heading, text: carryHeading), task('cũ'), const DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'x')]);
      final out = applyCarryOver(cur, ['mới'], nid);
      expect(out.blocks.where((b) => b.kind == DocBlockKind.heading).length, 1);
      expect(out.blocks[1].text, 'mới');
    });
    test('danh sách rỗng → tài liệu không đổi', () {
      final cur = doc([task('a')]);
      expect(identical(applyCarryOver(cur, const [], nid), cur), isTrue);
    });
  });

  group('eventNoteLinkState', () {
    final ev = weekly();
    test('liên kết tới sự kiện còn: linked', () => expect(eventNoteLinkState('n', [ev], [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(1), noteId: 'n')]), EventNoteLinkState.linked));
    test('liên kết tới sự kiện đã mất: deleted (ghi chú vẫn còn)', () => expect(eventNoteLinkState('n', [ev], [EventNoteLink(eventId: 'gone', occurrenceStartUtc: fri(1), noteId: 'n')]), EventNoteLinkState.deleted));
    test('không liên kết nào: none', () => expect(eventNoteLinkState('n', [ev], const []), EventNoteLinkState.none));
    test('tờ đơn của sự kiện không lặp (noteId trên sự kiện): linked', () {
      final single = CalendarEvent.timed(id: 's', title: 'x', startUtc: DateTime.utc(2026, 10, 2, 2), endUtc: DateTime.utc(2026, 10, 2, 3), tz: vn, noteId: 'n');
      expect(eventNoteLinkState('n', [single], const []), EventNoteLinkState.linked);
    });
  });
}

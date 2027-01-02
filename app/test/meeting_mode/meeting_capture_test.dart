import 'package:best_note/data/meeting/meeting_capture.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

int _n = 0;
String nid() => 'n${_n++}';
DocBlock b(DocBlockKind k, [String t = '']) => DocBlock(id: nid(), kind: k, text: t);
NoteDocument frame() => NoteDocument(id: 'd', title: 'Họp', revision: 3, blocks: [
      b(DocBlockKind.heading, 'Chương trình'),
      b(DocBlockKind.paragraph),
      b(DocBlockKind.heading, 'Ghi chú'),
      b(DocBlockKind.paragraph, 'abc'),
      b(DocBlockKind.heading, 'Việc cần làm'),
      b(DocBlockKind.task),
    ]);
List<String> texts(NoteDocument d) => [for (final x in d.blocks) '${x.kind.name}:${x.text}'];

/// SCR-EVN-MEETING: quyết định/việc ghi đúng khối.
void main() {
  setUp(() => _n = 100);
  test('quyết định đầu tiên: tạo đề mục "Quyết định" ngay trước "Việc cần làm", đoạn chứa chữ đã cắt khoảng trắng', () {
    final d = addDecision(frame(), '  Chốt ngân sách 200 triệu  ', newId: nid);
    expect(texts(d), ['heading:Chương trình', 'paragraph:', 'heading:Ghi chú', 'paragraph:abc', 'heading:Quyết định', 'paragraph:Chốt ngân sách 200 triệu', 'heading:Việc cần làm', 'task:']);
    expect(d.revision, 3);
  });
  test('quyết định thứ hai: nối sau quyết định trước, cùng một đề mục', () {
    var d = addDecision(frame(), 'Một', newId: nid);
    d = addDecision(d, 'Hai', newId: nid);
    expect(texts(d).sublist(4, 8), ['heading:Quyết định', 'paragraph:Một', 'paragraph:Hai', 'heading:Việc cần làm']);
  });
  test('đã có đề mục Quyết định ở cuối tài liệu: nối vào cuối', () {
    final base = NoteDocument(id: 'd', title: 't', blocks: [b(DocBlockKind.heading, 'Quyết định'), b(DocBlockKind.paragraph, 'cũ')]);
    expect(texts(addDecision(base, 'mới', newId: nid)), ['heading:Quyết định', 'paragraph:cũ', 'paragraph:mới']);
  });
  test('tài liệu không có khung (không có Việc cần làm): đề mục Quyết định thêm vào cuối', () {
    final base = NoteDocument(id: 'd', title: 't', blocks: [b(DocBlockKind.paragraph, 'x')]);
    expect(texts(addDecision(base, 'y', newId: nid)), ['paragraph:x', 'heading:Quyết định', 'paragraph:y']);
  });
  test('chữ trống: trả đúng tài liệu cũ', () {
    final d = frame();
    expect(identical(addDecision(d, '   ', newId: nid), d), isTrue);
    expect(identical(addMeetingTask(d, '', newId: nid), d), isTrue);
  });
  test('việc đầu tiên thay ô việc trống cuối khung; không để lại ô trống thừa', () {
    final d = addMeetingTask(frame(), 'Gửi báo giá', newId: nid);
    expect(texts(d).sublist(4), ['heading:Việc cần làm', 'task:Gửi báo giá']);
    expect(d.blocks.last.done, isFalse);
  });
  test('việc thứ hai: nối sau việc cuối; có người nhận và hạn thì ghi vào chữ', () {
    var d = addMeetingTask(frame(), 'Gửi báo giá', newId: nid);
    d = addMeetingTask(d, 'Chốt hợp đồng', assignee: 'Hà', due: DateTime(2026, 12, 10), newId: nid);
    expect(texts(d).sublist(4), ['heading:Việc cần làm', 'task:Gửi báo giá', 'task:Chốt hợp đồng — @Hà · hạn 10/12/2026']);
  });
  test('chỉ có hạn hoặc chỉ có người nhận', () {
    expect(addMeetingTask(frame(), 'A', assignee: 'Hà', newId: nid).blocks.last.text, 'A — @Hà');
    expect(addMeetingTask(frame(), 'A', due: DateTime(2026, 1, 2), newId: nid).blocks.last.text, 'A — hạn 02/01/2026');
  });
  test('không có đề mục Việc cần làm: thêm đề mục rồi việc ở cuối', () {
    final base = NoteDocument(id: 'd', title: 't', blocks: [b(DocBlockKind.paragraph, 'x')]);
    expect(texts(addMeetingTask(base, 'y', newId: nid)), ['paragraph:x', 'heading:Việc cần làm', 'task:y']);
  });
  test('không sửa tài liệu gốc; mã khối mới không trùng', () {
    final d = frame();
    final before = texts(d);
    final r = addMeetingTask(addDecision(d, 'q', newId: nid), 'v', newId: nid);
    expect(texts(d), before);
    expect(r.blocks.map((x) => x.id).toSet().length, r.blocks.length);
  });
}

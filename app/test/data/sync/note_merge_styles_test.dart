import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock table(String id, List<List<String>> cells, {bool header = true}) => DocBlock(id: id, kind: DocBlockKind.table, cells: cells, headerRow: header);
NoteDocument doc(List<DocBlock> blocks, {int revision = 1}) => NoteDocument(id: 'n1', title: 'Họp', blocks: blocks, revision: revision);

/// Kiểu chữ, tô sáng và bảng trong payload đồng bộ và gộp khi xung đột.
void main() {
  final cells = [
    ['Hạng mục', 'Giá'],
    ['In ấn', '45.000'],
  ];

  group('payload', () {
    test('khứ hồi giữ kiểu chữ (tiêu đề phụ, mono), tô sáng, bảng (ô, hàng tiêu đề)', () {
      final d = doc([
        const DocBlock(id: 'a', kind: DocBlockKind.subheading, text: 'Phụ', highlight: 2),
        const DocBlock(id: 'b', kind: DocBlockKind.mono, text: 'flutter test'),
        const DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: 'Nội dung', highlight: 5),
        table('d', cells, header: false),
      ]);
      final back = documentFromPayload(documentPayload(d), revision: 3);
      expect([for (final b in back.blocks) (b.id, b.kind, b.text, b.highlight)], [('a', DocBlockKind.subheading, 'Phụ', 2), ('b', DocBlockKind.mono, 'flutter test', 0), ('c', DocBlockKind.paragraph, 'Nội dung', 5), ('d', DocBlockKind.table, '', 0)]);
      expect(back.blocks[3].cells, cells);
      expect(back.blocks[3].headerRow, isFalse);
    });

    test('payload cũ (không có highlight/cells) vẫn đọc được với mặc định', () {
      final d = documentFromPayload({'id': 'n', 'blocks': [{'id': 'a', 'kind': 'heading', 'text': 'Cũ', 'done': false}]}, revision: 0);
      expect((d.blocks.single.highlight, d.blocks.single.headerRow), (0, true));
      expect(d.blocks.single.cells, isEmpty);
    });

    test('tô sáng ngoài khoảng bị đưa về 0; ô sai kiểu không làm sập', () {
      final d = documentFromPayload({
        'id': 'n',
        'blocks': [
          {'id': 'a', 'kind': 'paragraph', 'text': 'x', 'highlight': 99},
          {'id': 'b', 'kind': 'paragraph', 'text': 'x', 'highlight': -1},
          {'id': 'c', 'kind': 'paragraph', 'text': 'x', 'highlight': 'đỏ'},
          {'id': 't', 'kind': 'table', 'cells': 'rác', 'header': 'có'},
          {'id': 'u', 'kind': 'table', 'cells': [['a', 1], 5, ['b']]},
        ],
      }, revision: 0);
      expect(d.blocks.take(3).map((b) => b.highlight), [0, 0, 0]);
      expect(d.blocks[3].cells, [
        ['']
      ], reason: 'bảng hỏng về 1 × 1 trống');
      expect(d.blocks[4].cells, [
        ['a', ''],
        ['b', ''],
      ]);
    });
  });

  group('mergeDocuments', () {
    test('hai bảng giống hệt: không xung đột', () {
      final r = mergeDocuments(doc([table('t', cells)]), doc([table('t', cells)]));
      expect(r.conflictCount, 0);
    });

    test('hai bảng khác ô: một chỗ trùng; chọn "cả hai" giữ nguyên ô của mỗi bảng', () {
      final mine = table('t', [
        ['a'],
        ['mine'],
      ]);
      final theirs = table('t', [
        ['a'],
        ['theirs'],
      ]);
      final r = mergeDocuments(doc([mine]), doc([theirs]));
      expect(r.conflictCount, 1);
      final merged = applyMerge(r, const {});
      expect(merged.blocks.length, 2);
      expect(merged.blocks[0].cells[1], ['mine']);
      expect(merged.blocks[1].kind, DocBlockKind.table);
      expect(merged.blocks[1].cells[1], ['theirs']);
      expect(merged.blocks[1].id, 't~theirs');
    });

    test('chỉ khác tô sáng, hoặc chỉ khác kiểu chữ: vẫn là xung đột (không mất thay đổi)', () {
      const a = DocBlock(id: 'x', kind: DocBlockKind.paragraph, text: 'Giống');
      expect(mergeDocuments(doc([a]), doc([a.copyWith(highlight: 3)])).conflictCount, 1);
      expect(mergeDocuments(doc([a]), doc([a.copyWith(kind: DocBlockKind.mono)])).conflictCount, 1);
      expect(mergeDocuments(doc([a]), doc([a])).conflictCount, 0);
    });

    test('chọn bên nào thì giữ trọn kiểu chữ và tô sáng của bên đó', () {
      const mine = DocBlock(id: 'x', kind: DocBlockKind.paragraph, text: 'Giống', highlight: 1);
      const theirs = DocBlock(id: 'x', kind: DocBlockKind.subheading, text: 'Giống', highlight: 4);
      final r = mergeDocuments(doc([mine]), doc([theirs]));
      final m = applyMerge(r, const {'x': MergeChoice.mine}).blocks.single;
      final t = applyMerge(r, const {'x': MergeChoice.theirs}).blocks.single;
      expect((m.kind, m.highlight), (DocBlockKind.paragraph, 1));
      expect((t.kind, t.highlight), (DocBlockKind.subheading, 4));
    });

    test('khối trùng id phải đổi id mà không mất bảng/tô sáng', () {
      final r = mergeDocuments(doc([table('t', cells), const DocBlock(id: 't', kind: DocBlockKind.paragraph, text: 'a', highlight: 2)]), doc([table('t', cells)]));
      final merged = applyMerge(r, const {});
      expect(merged.blocks.map((b) => b.id).toSet().length, merged.blocks.length);
      expect(merged.blocks.where((b) => b.kind == DocBlockKind.table).every((b) => b.cells.isNotEmpty), isTrue);
    });
  });
}

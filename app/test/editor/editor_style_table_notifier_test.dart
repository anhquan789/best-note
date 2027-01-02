import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/utils/note_table.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements NoteDocumentsRepository {
  final docs = <String, NoteDocument>{
    'n1': const NoteDocument(id: 'n1', revision: 1, title: 'Cũ', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Việc', done: true)]),
  };
  @override
  Future<NoteDocument> load(String id) async => docs[id]!;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d.copyWith(revision: d.revision + 1);
  @override
  Future<void> discard(String id) async {}
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

const args = EditorArgs(noteId: 'n1');

Future<(ProviderContainer, EditorNotifier)> open({WorkspaceRole role = WorkspaceRole.owner}) async {
  final c = ProviderContainer(overrides: [noteDocumentsRepositoryProvider.overrideWithValue(_Repo()), currentRoleProvider.overrideWith(() => _Role(role))]);
  addTearDown(c.dispose);
  c.listen(editorProvider(args), (_, _) {});
  await c.read(editorProvider(args).future);
  return (c, c.read(editorProvider(args).notifier));
}

List<DocBlock> blocks(ProviderContainer c) => c.read(editorProvider(args)).requireValue.doc.blocks;

/// Kiểu chữ, tô sáng và bảng trong trình soạn thảo (SCR-NOTE-TEXTSTYLE, SCR-NOTE-TABLE).
void main() {
  group('kiểu chữ và tô sáng', () {
    test('setKind đổi sang tiêu đề phụ / mono, giữ chữ và tô sáng', () async {
      final (c, n) = await open();
      n.setHighlight('a', 2);
      n.setKind('a', DocBlockKind.subheading);
      expect((blocks(c)[0].kind, blocks(c)[0].text, blocks(c)[0].highlight), (DocBlockKind.subheading, 'Một', 2));
      n.setKind('a', DocBlockKind.mono);
      expect(blocks(c)[0].kind, DocBlockKind.mono);
    });

    test('setHighlight đặt, đổi và bỏ (0); ngoài khoảng bị kẹp', () async {
      final (c, n) = await open();
      n.setHighlight('a', 3);
      expect(blocks(c)[0].highlight, 3);
      n.setHighlight('a', 99);
      expect(blocks(c)[0].highlight, highlightColors);
      n.setHighlight('a', -4);
      expect(blocks(c)[0].highlight, 0);
    });

    test('đổi sang việc rồi về đoạn: tô sáng vẫn còn; "xong" của việc bị xóa khi không còn là việc (như trước)', () async {
      final (c, n) = await open();
      n.setHighlight('b', 4);
      n.setKind('b', DocBlockKind.paragraph);
      expect((blocks(c)[1].highlight, blocks(c)[1].done), (4, false));
    });

    test('không thể đổi một đoạn thành bảng bằng setKind (bảng chỉ tạo bằng insertTable); và bảng không đổi sang kiểu chữ', () async {
      final (c, n) = await open();
      n.setKind('a', DocBlockKind.table);
      expect(blocks(c)[0].kind, DocBlockKind.paragraph);
      final id = n.insertTable('a');
      n.setKind(id, DocBlockKind.paragraph);
      expect(blocks(c).firstWhere((b) => b.id == id).kind, DocBlockKind.table);
    });

    test('bảng không nhận tô sáng', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      n.setHighlight(id, 2);
      expect(blocks(c).firstWhere((b) => b.id == id).highlight, 0);
    });

    test('vai trò chỉ xem: không đổi kiểu, tô sáng hay chèn bảng', () async {
      final (c, n) = await open(role: WorkspaceRole.viewer);
      expect(() => n.setHighlight('a', 1), throwsA(anything));
      expect(() => n.insertTable('a'), throwsA(anything));
      expect(blocks(c).length, 2);
    });
  });

  group('bảng', () {
    test('insertTable chèn bảng 3 × 3 trống sau khối chỉ định và trả id mới', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      final list = blocks(c);
      expect(list.map((b) => b.id), ['a', id, 'b']);
      expect(list[1].kind, DocBlockKind.table);
      expect(list[1].cells, newTable());
      expect(list[1].headerRow, isTrue);
    });

    test('insertTable với afterId null thì chèn cuối', () async {
      final (c, n) = await open();
      final id = n.insertTable(null);
      expect(blocks(c).last.id, id);
    });

    test('thêm/xóa hàng cột đúng vị trí và báo false khi chạm giới hạn', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      DocBlock t() => blocks(c).firstWhere((b) => b.id == id);
      n.tableSetCell(id, 1, 1, 'giữa');
      expect(n.tableAddRow(id, 0), isTrue);
      expect(t().cells.length, 4);
      expect(t().cells[2][1], 'giữa', reason: 'hàng mới chèn sau hàng 0 nên hàng cũ dịch xuống');
      expect(n.tableAddCol(id, 0), isTrue);
      expect(t().cells.first.length, 4);
      expect(n.tableDeleteRow(id, 1), isTrue);
      expect(t().cells.length, 3);
      expect(n.tableDeleteCol(id, 1), isTrue);
      expect(t().cells.first.length, 3);
      while (n.tableAddRow(id, 0)) {}
      expect(t().cells.length, tableMaxRows);
      expect(n.tableAddRow(id, 0), isFalse);
      while (n.tableAddCol(id, 0)) {}
      expect(t().cells.first.length, tableMaxCols);
      expect(n.tableAddCol(id, 0), isFalse);
      while (n.tableDeleteRow(id, 0)) {}
      expect(t().cells.length, 1);
      expect(n.tableDeleteRow(id, 0), isFalse);
      while (n.tableDeleteCol(id, 0)) {}
      expect(t().cells.first.length, 1);
      expect(n.tableDeleteCol(id, 0), isFalse);
    });

    test('tableSetCell sửa đúng ô; ô ngoài bảng bị bỏ qua', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      n.tableSetCell(id, 2, 2, '45.000');
      n.tableSetCell(id, 9, 9, 'x');
      expect(blocks(c)[1].cells[2][2], '45.000');
      expect(blocks(c)[1].cells.expand((r) => r).where((v) => v.isNotEmpty), ['45.000']);
    });

    test('tableSetHeader bật/tắt hàng tiêu đề', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      n.tableSetHeader(id, false);
      expect(blocks(c)[1].headerRow, isFalse);
      n.tableSetHeader(id, true);
      expect(blocks(c)[1].headerRow, isTrue);
    });

    test('thao tác bảng trên khối không phải bảng hoặc id lạ: không làm gì, trả false', () async {
      final (c, n) = await open();
      expect(n.tableAddRow('a', 0), isFalse);
      expect(n.tableAddCol('zzz', 0), isFalse);
      n.tableSetCell('a', 0, 0, 'x');
      expect(blocks(c)[0].text, 'Một');
    });

    test('xóa bảng (remove) bỏ khối; bảng là khối duy nhất thì thành đoạn văn trống (không còn là bảng)', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      n.remove(id);
      expect(blocks(c).map((b) => b.id), ['a', 'b']);
      n.remove('b');
      final t = n.insertTable('a');
      n.remove('a');
      n.remove(t);
      expect(blocks(c).single.kind, DocBlockKind.paragraph);
      expect(blocks(c).single.cells, isEmpty);
    });

    test('di chuyển bảng lên/xuống giữ nội dung bảng', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      n.tableSetCell(id, 0, 0, 'Hạng mục');
      n.move(id, 1);
      expect(blocks(c).map((b) => b.id), ['a', 'b', id]);
      expect(blocks(c).last.cells[0][0], 'Hạng mục');
    });

    test('ghi chú chỉ có bảng có chữ vẫn được lưu (không bị coi là rỗng)', () async {
      final (c, n) = await open();
      final id = n.insertTable('a');
      n.tableSetCell(id, 0, 0, 'x');
      expect(c.read(editorProvider(args)).requireValue.doc.isEmpty, isFalse);
    });
  });
}

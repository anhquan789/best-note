import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/notes/note_actions.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph, bool done = false}) => DocBlock(id: id, kind: kind, text: text, done: done);

NoteRecord rec({String title = 'Họp kế hoạch', List<DocBlock>? blocks, bool pinned = true, String folder = 'f1', List<String> tags = const ['t1', 't2'], DateTime? deletedAt}) => NoteRecord(
      doc: NoteDocument(id: 'n1', title: title, folderId: folder, revision: 9, blocks: blocks ?? [b('a', 'Mục tiêu', kind: DocBlockKind.heading), b('b', 'Việc', kind: DocBlockKind.task, done: true)]),
      updatedAt: DateTime.utc(2026, 11, 1),
      pinned: pinned,
      colorIndex: 4,
      authorId: 'u1',
      tagIds: tags,
      deletedAt: deletedAt,
      deletedBy: deletedAt == null ? '' : 'u3',
    );

void main() {
  var ids = 0;
  setUp(() => ids = 0);
  String newId() => 'id-${ids++}';
  final now = DateTime.utc(2026, 11, 20, 8);

  group('nhân đôi ghi chú', () {
    test('bản sao có UUID mới cho ghi chú VÀ cho từng khối; nội dung, thư mục, thẻ, màu giữ nguyên', () {
      final c = duplicateNote(rec(), newId: newId, now: now, actorId: 'u7');
      expect(c.doc.id, 'id-0');
      expect(c.doc.blocks.map((x) => x.id), ['id-1', 'id-2']);
      expect(c.doc.blocks.map((x) => (x.kind, x.text, x.done)), [(DocBlockKind.heading, 'Mục tiêu', false), (DocBlockKind.task, 'Việc', true)]);
      expect((c.doc.folderId, c.colorIndex), ('f1', 4));
      expect(c.tagIds, ['t1', 't2']);
    });

    test('bản sao: không ghim, chưa vào thùng rác, revision 1, tác giả là người nhân đôi, thời điểm sửa là bây giờ', () {
      final c = duplicateNote(rec(deletedAt: DateTime.utc(2026, 11, 10)), newId: newId, now: now, actorId: 'u7');
      expect((c.pinned, c.deletedAt, c.deletedBy, c.doc.revision, c.authorId, c.updatedAt), (false, null, '', 1, 'u7', now));
    });

    test('tiêu đề: thêm "(bản sao)"; nhân đôi một bản sao thành "(bản sao 2)", rồi 3...', () {
      expect(duplicateNote(rec(title: 'Họp'), newId: newId, now: now, actorId: 'u').doc.title, 'Họp (bản sao)');
      expect(duplicateNote(rec(title: 'Họp (bản sao)'), newId: newId, now: now, actorId: 'u').doc.title, 'Họp (bản sao 2)');
      expect(duplicateNote(rec(title: 'Họp (bản sao 2)'), newId: newId, now: now, actorId: 'u').doc.title, 'Họp (bản sao 3)');
      expect(duplicateNote(rec(title: ''), newId: newId, now: now, actorId: 'u').doc.title, '(bản sao)');
      expect(duplicateNote(rec(title: '顧客 (bản sao) khác'), newId: newId, now: now, actorId: 'u').doc.title, '顧客 (bản sao) khác (bản sao)');
    });

    test('không làm thay đổi ghi chú gốc; mọi id mới đều khác id gốc và khác nhau', () {
      final src = rec();
      final c = duplicateNote(src, newId: newId, now: now, actorId: 'u');
      expect(src.doc.id, 'n1');
      expect(src.doc.blocks.map((x) => x.id), ['a', 'b']);
      expect({c.doc.id, ...c.doc.blocks.map((x) => x.id)}.length, 3);
      expect({c.doc.id, ...c.doc.blocks.map((x) => x.id)}.intersection({'n1', 'a', 'b'}), isEmpty);
    });

    test('ghi chú rỗng và ghi chú 5000 khối đều nhân đôi được', () {
      expect(duplicateNote(rec(blocks: const []), newId: newId, now: now, actorId: 'u').doc.blocks, isEmpty);
      final big = rec(blocks: [for (var i = 0; i < 5000; i++) b('k$i', 'nội dung $i')]);
      final sw = Stopwatch()..start();
      final c = duplicateNote(big, newId: newId, now: now, actorId: 'u');
      expect(c.doc.blocks.length, 5000);
      expect(c.doc.blocks.map((x) => x.id).toSet().length, 5000);
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });
  });

  group('hành động khả dụng theo vai trò và trạng thái', () {
    Set<NoteAction> a(WorkspaceRole r, {bool trashed = false}) => availableNoteActions(r, trashed: trashed);

    test('Chủ sở hữu, Quản trị viên, Người chỉnh sửa: ghim, chuyển thư mục, gắn thẻ, nhân đôi, xóa vào thùng rác, chia sẻ, xuất', () {
      for (final r in [WorkspaceRole.owner, WorkspaceRole.admin, WorkspaceRole.editor]) {
        expect(a(r), containsAll([NoteAction.pin, NoteAction.moveToFolder, NoteAction.editTags, NoteAction.duplicate, NoteAction.trash, NoteAction.share, NoteAction.export]), reason: r.name);
        expect(a(r), isNot(contains(NoteAction.restore)), reason: 'ghi chú còn hoạt động');
      }
    });

    test('Người bình luận và Người xem: xuất và ghim (ghim là riêng của mỗi người), không sửa gì', () {
      for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        expect(a(r), {NoteAction.export, NoteAction.pin}, reason: r.name);
      }
    });

    test('ghi chú trong thùng rác: chỉ khôi phục (từ Người chỉnh sửa) và xóa vĩnh viễn (từ Quản trị viên); không ghim/nhân đôi/chia sẻ', () {
      expect(a(WorkspaceRole.editor, trashed: true), {NoteAction.restore});
      expect(a(WorkspaceRole.admin, trashed: true), {NoteAction.restore, NoteAction.purge});
      expect(a(WorkspaceRole.owner, trashed: true), {NoteAction.restore, NoteAction.purge});
      expect(a(WorkspaceRole.commenter, trashed: true), isEmpty);
      expect(a(WorkspaceRole.viewer, trashed: true), isEmpty);
    });

    test('xóa vĩnh viễn không bao giờ có với ghi chú còn hoạt động', () {
      for (final r in WorkspaceRole.values) {
        expect(a(r), isNot(contains(NoteAction.purge)), reason: r.name);
      }
    });

    test('quyền khớp ma trận dùng chung: ai sửa được ghi chú (canEdit) thì có hành động sửa', () {
      for (final r in WorkspaceRole.values) {
        final edits = a(r).contains(NoteAction.duplicate);
        expect(edits, r == WorkspaceRole.owner || r == WorkspaceRole.admin || r == WorkspaceRole.editor, reason: r.name);
      }
    });
  });
}

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../db/note_record.dart';
import '../models/note_document.dart';

/// Hành động trong menu của một ghi chú.
enum NoteAction { pin, moveToFolder, editTags, duplicate, trash, share, export, restore, purge }

final _copySuffix = RegExp(r'\(bản sao(?: (\d+))?\)$');

String _copyTitle(String title) {
  final t = title.trim();
  final m = _copySuffix.firstMatch(t);
  if (m != null) {
    final n = int.tryParse(m.group(1) ?? '') ?? 1;
    return '${t.substring(0, m.start)}(bản sao ${n + 1})';
  }
  return t.isEmpty ? '(bản sao)' : '$t (bản sao)';
}

/// Nhân đôi ghi chú: id mới cho ghi chú VÀ từng khối (idempotent theo id, không đụng bản gốc), giữ nội dung/thư mục/thẻ/màu; bản sao không ghim,
/// không ở thùng rác, revision 1, tác giả là người nhân đôi, tiêu đề thêm "(bản sao)" ("(bản sao 2)"... khi nhân đôi tiếp).
NoteRecord duplicateNote(NoteRecord src, {required String Function() newId, required DateTime now, required String actorId}) {
  final id = newId();
  final blocks = [for (final b in src.doc.blocks) DocBlock(id: newId(), kind: b.kind, text: b.text, done: b.done)];
  return NoteRecord(
    doc: NoteDocument(id: id, title: _copyTitle(src.doc.title), folderId: src.doc.folderId, revision: 1, blocks: blocks),
    updatedAt: now.toUtc(),
    colorIndex: src.colorIndex,
    authorId: actorId,
    tagIds: List.of(src.tagIds),
  );
}

/// Hành động khả dụng theo vai trò và trạng thái. Ghi chú còn hoạt động: sửa được (ghim, chuyển thư mục, gắn thẻ, nhân đôi, xóa vào thùng rác, chia sẻ)
/// từ Người chỉnh sửa; ai cũng xuất được. Trong thùng rác: khôi phục từ Người chỉnh sửa, xóa vĩnh viễn từ Quản trị viên.
Set<NoteAction> availableNoteActions(WorkspaceRole role, {required bool trashed}) {
  if (trashed) return {if (role.canEdit) NoteAction.restore, if (role.canAdmin) NoteAction.purge};
  return {
    NoteAction.export,
    if (role.canEdit) ...{NoteAction.pin, NoteAction.moveToFolder, NoteAction.editTags, NoteAction.duplicate, NoteAction.trash, NoteAction.share},
  };
}

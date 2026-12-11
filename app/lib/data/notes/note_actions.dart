import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../db/note_record.dart';
import '../models/note_document.dart';
import '../models/stored_texts.dart';

/// Hành động trong menu của một ghi chú.
enum NoteAction { pin, moveToFolder, editTags, duplicate, trash, share, export, restore, purge }

/// Tiêu đề bản sao: thêm "(copy)" (từ theo ngôn ngữ lúc tạo), nhân đôi tiếp thì "(copy 2)", "(copy 3)"...; hậu tố của ngôn ngữ khác coi như một phần tên.
String copyTitle(String title, StoredTexts texts) {
  final t = title.trim();
  final m = RegExp('\\(${RegExp.escape(texts.copyWord)}(?: (\\d+))?\\)\$').firstMatch(t);
  if (m != null) {
    final n = int.tryParse(m.group(1) ?? '') ?? 1;
    return '${t.substring(0, m.start)}(${texts.copyWord} ${n + 1})';
  }
  return t.isEmpty ? '(${texts.copyWord})' : '$t (${texts.copyWord})';
}

/// Nhân đôi ghi chú: id mới cho ghi chú VÀ từng khối (idempotent theo id, không đụng bản gốc), giữ nội dung/thư mục/thẻ/màu; bản sao không ghim,
/// không ở thùng rác, revision 1, tác giả là người nhân đôi, tiêu đề thêm "(bản sao)" ("(bản sao 2)"... khi nhân đôi tiếp).
NoteRecord duplicateNote(NoteRecord src, {required String Function() newId, required DateTime now, required String actorId, StoredTexts? texts}) {
  final id = newId();
  final blocks = [for (final b in src.doc.blocks) b.withId(newId())];
  return NoteRecord(
    doc: NoteDocument(id: id, title: copyTitle(src.doc.title, texts ?? StoredTexts.vi), folderId: src.doc.folderId, revision: 1, blocks: blocks),
    updatedAt: now.toUtc(),
    colorIndex: src.colorIndex,
    icon: src.icon,
    authorId: actorId,
    tagIds: List.of(src.tagIds),
  );
}

/// Hành động khả dụng theo vai trò và trạng thái. Ghi chú còn hoạt động: sửa được (chuyển thư mục, gắn thẻ, nhân đôi, xóa vào thùng rác, chia sẻ)
/// từ Người chỉnh sửa; ghim (riêng của mỗi người) và xuất thì ai cũng dùng được. Trong thùng rác: khôi phục từ Người chỉnh sửa, xóa vĩnh viễn từ Quản trị viên.
Set<NoteAction> availableNoteActions(WorkspaceRole role, {required bool trashed}) {
  if (trashed) return {if (role.canEdit) NoteAction.restore, if (role.canAdmin) NoteAction.purge};
  return {
    NoteAction.export,
    NoteAction.pin,
    if (role.canEdit) ...{NoteAction.moveToFolder, NoteAction.editTags, NoteAction.duplicate, NoteAction.trash, NoteAction.share},
  };
}

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'attachment_cleanup.dart';
import 'event_note_cleanup.dart';
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../models/note.dart';
import '../repositories/trash_repository.dart';
import '../sync/outbox_recorder.dart';

/// Thùng rác = ghi chú có `deletedAt` (xóa mềm). Giờ qua [now], người thao tác qua [actorId].
class DriftTrashRepository implements TrashRepository {
  DriftTrashRepository(this.db, {required this.now, required this.actorId, this.outbox, this.removeFiles});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final OutboxRecorder? outbox;

  /// Xóa tệp đính kèm cục bộ sau khi xóa vĩnh viễn (null = không xóa tệp).
  final LocalFileRemover? removeFiles;

  @override
  Future<List<TrashedNote>> load() async => [for (final n in await db.notes.listTrashed()) _toTrashed(n)];

  static TrashedNote _toTrashed(NoteRecord n) {
    final first = n.doc.blocks.where((b) => b.text.trim().isNotEmpty).firstOrNull;
    return TrashedNote(
      id: n.doc.id,
      title: n.doc.title,
      preview: first?.text.trim() ?? '',
      // TODO(chờ chủ dự án): đổi id người xóa sang tên hiển thị khi có hồ sơ thành viên.
      deletedBy: n.deletedBy,
      trashedAt: n.deletedAt!,
      folderId: n.doc.folderId,
      colorIndex: n.colorIndex,
    );
  }

  Future<void> _bumpRevision(String id) => db.customUpdate('UPDATE notes SET revision = revision + 1 WHERE id = ?', variables: [Variable<String>(id)], updates: {db.noteRows});

  /// Mỗi thay đổi ghi chú làm revision +1 (cùng quy ước máy chủ) để lưu tiếp sau đó không xung đột giả; cơ sở của thao tác là revision đã thấy.
  /// Ghi chú không ở thùng rác hoặc không tồn tại thì không đổi gì.
  @override
  Future<void> restore(String id) => db.transaction(() async {
        final cur = await db.notes.byId(id);
        if (cur == null || !cur.isTrashed) return;
        await db.notes.restore(id);
        await _bumpRevision(id);
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: const {'deletedAt': null}, baseRevision: cur.doc.revision);
      });

  /// Đưa lại vào thùng rác; mốc xóa gốc không được lưu nên tính lại từ [now] (hạn 30 ngày bắt đầu lại). Đã ở thùng rác thì không làm gì.
  @override
  Future<void> undoRestore(String id) => db.transaction(() async {
        final cur = await db.notes.byId(id);
        if (cur == null || cur.isTrashed) return;
        final at = now().toUtc(), by = actorId();
        await db.notes.softDelete(id, by: by, at: at);
        await _bumpRevision(id);
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: {'deletedAt': at.toIso8601String(), 'deletedBy': by}, baseRevision: cur.doc.revision);
      });

  /// Chỉ xóa ghi chú đang ở thùng rác, không bao giờ xóa nhầm ghi chú còn dùng.
  /// Liên kết sự kiện ⇄ ghi chú trỏ tới nó được gỡ trong CÙNG giao dịch (lỗi ở đâu thì không ghi gì).
  @override
  Future<void> purge(String id) async {
    final paths = await db.transaction(() async {
      final cur = await db.notes.byId(id);
      if (cur == null || !cur.isTrashed) return const <String>[];
      // Đính kèm đi TRƯỚC khi xóa ghi chú (khóa ngoài sẽ xóa hàng đính kèm mà chưa xử lý outbox); cùng giao dịch nên lỗi thì không ghi gì.
      final files = await AttachmentCleanup(db, outbox).dropForNote(id);
      await db.notes.purge(id);
      await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: cur.doc.revision);
      await EventNoteCleanup(db, outbox).dropForNote(id);
      return files;
    });
    await AttachmentCleanup.removeAfterCommit(removeFiles, paths);
  }
}

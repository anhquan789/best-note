import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/note_record.dart';
import '../models/note.dart';
import '../repositories/trash_repository.dart';
import '../sync/outbox_recorder.dart';

/// Thùng rác = ghi chú có `deletedAt` (xóa mềm). Giờ qua [now], người thao tác qua [actorId].
class DriftTrashRepository implements TrashRepository {
  DriftTrashRepository(this.db, {required this.now, required this.actorId, this.outbox});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final OutboxRecorder? outbox;

  @override
  Future<List<TrashedNote>> load() async => [for (final n in await db.notes.listTrashed()) _toTrashed(n)];

  static TrashedNote _toTrashed(NoteRecord n) {
    final first = n.doc.blocks.where((b) => b.text.trim().isNotEmpty).firstOrNull;
    return TrashedNote(
      id: n.doc.id,
      title: n.doc.title,
      preview: first?.text.trim() ?? '',
      // TODO(M1): đổi id người xóa sang tên hiển thị khi có hồ sơ thành viên.
      deletedBy: n.deletedBy,
      trashedAt: n.deletedAt!,
      folderId: n.doc.folderId,
      colorIndex: n.colorIndex,
    );
  }

  @override
  Future<void> restore(String id) => db.notes.restore(id);

  /// Đưa lại vào thùng rác; mốc xóa gốc không được lưu nên tính lại từ [now] (hạn 30 ngày bắt đầu lại).
  @override
  Future<void> undoRestore(String id) => db.notes.softDelete(id, by: actorId(), at: now());

  /// Chỉ xóa ghi chú đang ở thùng rác, không bao giờ xóa nhầm ghi chú còn dùng.
  @override
  Future<void> purge(String id) async {
    await (db.delete(db.noteRows)..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).go();
  }
}

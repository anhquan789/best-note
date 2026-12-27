import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';

/// Hàm xóa tệp cục bộ (chạy SAU khi giao dịch xóa ghi chú đã ghi xong; lỗi xóa tệp không làm hỏng việc xóa ghi chú).
typedef LocalFileRemover = Future<void> Function(List<String> paths);

/// Dọn tệp đính kèm khi ghi chú bị xóa vĩnh viễn. Gọi BÊN TRONG `db.transaction` của người gọi, TRƯỚC khi xóa ghi chú
/// (khóa ngoài sẽ xóa hàng đính kèm trước khi kịp xử lý outbox).
class AttachmentCleanup {
  AttachmentCleanup(this.db, this.outbox);
  final AppDatabase db;
  final OutboxRecorder? outbox;

  /// Gỡ mọi đính kèm của [noteId]: thao tác tạo chưa gửi thì hủy, đã gửi thì xếp thao tác xóa; xóa hàng đính kèm.
  /// Trả các đường dẫn tệp cục bộ cần xóa sau khi commit (bỏ đường dẫn rỗng và đường dẫn còn đính kèm khác đang dùng).
  Future<List<String>> dropForNote(String noteId) async {
    final list = await db.attachments.forNote(noteId);
    if (list.isEmpty) return const [];
    final rec = outbox;
    if (rec != null) {
      for (final a in list) {
        if (await db.outbox.hasUnsentCreate('attachment', a.id)) {
          await db.outbox.removeForEntity('attachment', a.id);
        } else {
          await rec.record(entity: 'attachment', entityId: a.id, kind: OutboxKind.delete, payload: const {}, baseRevision: -1);
        }
      }
    }
    await db.attachments.deleteForNote(noteId);
    return unusedPaths({for (final a in list) if (a.localPath.isNotEmpty) a.localPath});
  }

  /// Gỡ MỘT đính kèm [id] (Q341): như [dropForNote] cho một hàng. Trả đường dẫn tệp cần xóa sau commit (rỗng nếu tệp còn bản ghi khác dùng).
  /// Gọi bên trong `db.transaction` của người gọi. Không có hàng thì trả rỗng.
  Future<List<String>> dropOne(String id) async {
    final a = await db.attachments.byId(id);
    if (a == null) return const [];
    final rec = outbox;
    if (rec != null) {
      if (await db.outbox.hasUnsentCreate('attachment', id)) {
        await db.outbox.removeForEntity('attachment', id);
      } else {
        await rec.record(entity: 'attachment', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: -1);
      }
    }
    await db.attachments.delete(id);
    return unusedPaths({if (a.localPath.isNotEmpty) a.localPath});
  }

  /// Trong [paths], những đường dẫn KHÔNG còn bản ghi đính kèm nào (ở mọi ghi chú/không gian của cơ sở dữ liệu này) dùng.
  Future<List<String>> unusedPaths(Set<String> paths) async {
    final used = await db.attachments.pathsInUse(paths);
    return [for (final p in paths) if (!used.contains(p)) p];
  }

  /// Xóa tệp sau khi giao dịch đã commit; lỗi xóa tệp bị nuốt (dữ liệu đã đúng, tệp mồ côi chỉ tốn chỗ chứ không sai).
  static Future<void> removeAfterCommit(LocalFileRemover? remove, List<String> paths) async {
    if (remove == null || paths.isEmpty) return;
    try {
      await remove(paths);
    } catch (_) {}
  }
}

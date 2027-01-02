import '../../core/utils/attachment_rules.dart';
import '../db/app_database.dart';
import 'attachment_cleanup.dart';
import '../db/outbox_op.dart';
import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';

// Xóa vĩnh viễn ghi chú gỡ đính kèm qua `AttachmentCleanup` (outbox + tệp cục bộ, cùng giao dịch). TODO(chờ chủ dự án): xóa cả tệp trên Storage khi nối tải lên.
/// Tệp đính kèm lưu trong Drift (chỉ metadata + đường dẫn cục bộ; chưa tải lên Storage). Thêm/gỡ đi qua outbox.
class DriftAttachmentsRepository implements AttachmentsRepository {
  DriftAttachmentsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox, this.removeFiles});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  /// Xóa tệp cục bộ SAU khi giao dịch xong (null: không xóa, bản giả/thử nghiệm).
  final LocalFileRemover? removeFiles;

  @override
  Future<List<NoteAttachment>> list(String noteId) => db.attachments.forNote(noteId);

  @override
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''}) async {
    try {
      final problem = checkAttachment(name: name, sizeBytes: sizeBytes);
      if (problem != null) throw AttachmentException(problem);
      return await db.transaction(() async {
        final taken = [for (final a in await db.attachments.forNote(noteId)) a.name];
        final a = NoteAttachment(
          id: newId(),
          noteId: noteId,
          name: uniqueAttachmentName(cleanAttachmentName(name), taken),
          sizeBytes: sizeBytes,
          addedBy: actorId(),
          addedAt: now().toUtc(),
          localPath: localPath,
        );
        await db.attachments.insert(a);
        await outbox?.record(entity: 'attachment', entityId: a.id, kind: OutboxKind.create, payload: attachmentPayload(a), baseRevision: -1);
        return a;
      });
    } catch (_) {
      // Không có bản ghi thì bản chép vừa tạo trong kho là tệp mồ côi (Q341): dọn, trừ khi bản ghi khác đang dùng.
      if (localPath.isNotEmpty) {
        try {
          await AttachmentCleanup.removeAfterCommit(removeFiles, await AttachmentCleanup(db, outbox).unusedPaths({localPath}));
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Tệp mà máy chủ chưa biết (thao tác tạo chưa gửi) thì chỉ hủy hàng đợi của nó; đã gửi rồi thì xếp thao tác xóa.
  /// Tệp cục bộ xóa SAU khi giao dịch xong và chỉ khi không bản ghi nào khác dùng; xóa tệp lỗi không làm hỏng việc gỡ.
  @override
  Future<void> remove(String id) async {
    final paths = await db.transaction(() => AttachmentCleanup(db, outbox).dropOne(id));
    await AttachmentCleanup.removeAfterCommit(removeFiles, paths);
  }

  @override
  Future<void> markFailed(String id) => db.attachments.setStatus(id, AttachmentStatus.failed);

  @override
  Future<void> retry(String id) => db.transaction(() async {
        final a = await db.attachments.byId(id);
        if (a != null && a.status == AttachmentStatus.failed) await db.attachments.setStatus(id, AttachmentStatus.local);
      });
}

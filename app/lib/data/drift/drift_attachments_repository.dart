import '../../core/utils/attachment_rules.dart';
import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';

// TODO(M2): xóa vĩnh viễn ghi chú làm khóa ngoài xóa luôn hàng `note_attachments` nhưng chưa xếp thao tác xóa `attachment` vào outbox cho tệp đã gửi
// (góp ý review #121); làm cùng bước nối tải lên Storage.
/// Tệp đính kèm lưu trong Drift (chỉ metadata + đường dẫn cục bộ; chưa tải lên Storage). Thêm/gỡ đi qua outbox.
class DriftAttachmentsRepository implements AttachmentsRepository {
  DriftAttachmentsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<List<NoteAttachment>> list(String noteId) => db.attachments.forNote(noteId);

  @override
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''}) async {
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
  }

  /// Tệp mà máy chủ chưa biết (thao tác tạo chưa gửi) thì chỉ hủy hàng đợi của nó; đã gửi rồi thì xếp thao tác xóa.
  @override
  Future<void> remove(String id) => db.transaction(() async {
        if (await db.attachments.byId(id) == null) return;
        final rec = outbox;
        if (rec != null) {
          if (await db.outbox.hasUnsentCreate('attachment', id)) {
            await db.outbox.removeForEntity('attachment', id);
          } else {
            await rec.record(entity: 'attachment', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: -1);
          }
        }
        await db.attachments.delete(id);
      });

  @override
  Future<void> markFailed(String id) => db.attachments.setStatus(id, AttachmentStatus.failed);

  @override
  Future<void> retry(String id) => db.transaction(() async {
        final a = await db.attachments.byId(id);
        if (a != null && a.status == AttachmentStatus.failed) await db.attachments.setStatus(id, AttachmentStatus.local);
      });
}

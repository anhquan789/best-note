import 'dart:convert';

import '../errors/err_code.dart';
import '../db/app_database.dart';
import 'attachment_cleanup.dart';
import 'drift_trash_repository.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
import '../db/note_record.dart';
import '../models/note_document.dart';
import '../repositories/note_documents_repository.dart';

/// Nội dung ghi chú lưu trong Drift. Giờ qua [now], người thao tác qua [actorId], id mới qua [newId] (không gọi đồng hồ/ngẫu nhiên trực tiếp).
class DriftNoteDocumentsRepository implements NoteDocumentsRepository, NoteFateSource, BulkNoteImport {
  DriftNoteDocumentsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox, this.removeFiles});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  /// Xóa tệp đính kèm cục bộ khi bỏ ghi chú (null = không xóa tệp).
  final LocalFileRemover? removeFiles;

  @override
  Future<NoteDocument> load(String id) async {
    final rec = await db.notes.byId(id);
    if (rec == null) throw DocumentException(ErrCode.noteNotFoundDeleted.msg);
    return rec.doc;
  }

  @override
  Future<NoteFate> fate(String id) async {
    final rec = await db.notes.byId(id);
    return rec == null ? NoteFate.purged : (rec.isTrashed ? NoteFate.trashed : NoteFate.active);
  }

  @override
  Future<void> restore(String id) => DriftTrashRepository(db, now: now, actorId: actorId, outbox: outbox).restore(id);

  @override
  Future<void> createImported(List<NoteRecord> notes) => db.transaction(() async {
        final author = actorId();
        final records = [
          for (final n in notes) NoteRecord(doc: n.doc.copyWith(revision: 1), updatedAt: n.updatedAt, pinned: n.pinned, colorIndex: n.colorIndex, icon: n.icon, tagIds: n.tagIds, authorId: author),
        ];
        await db.notes.insertAll(records);
        await outbox?.recordCreates('note', [for (final r in records) (id: r.id, payload: noteCreatePayload(r), baseRevision: 0)]);
      });

  /// Id rỗng thì cấp id mới. Id đã có thì KHÔNG ghi đè, trả về bản đang lưu (idempotent thật sự: lệnh tạo phát lại không làm mất thay đổi).
  @override
  Future<NoteDocument> create(NoteDocument draft) => db.transaction(() async {
        final id = draft.id.isEmpty ? newId() : draft.id;
        final cur = await db.notes.byId(id);
        if (cur != null) return cur.doc;
        final doc = draft.copyWith(id: id, revision: draft.revision + 1);
        await db.notes.insert(NoteRecord(doc: doc, updatedAt: now().toUtc(), authorId: actorId()));
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.create, payload: documentPayload(doc), baseRevision: draft.revision);
        return doc;
      });

  /// So sánh-và-đặt trên revision, nguyên tử; giữ nguyên ghim, màu, thẻ, tác giả. Ghi chú đang ở thùng rác thì KHÔNG ghi (chữ sẽ mất khi hết hạn).
  @override
  Future<NoteDocument> save(NoteDocument doc) => db.transaction(() async {
        final cur = await db.notes.byId(doc.id);
        if (cur == null) throw DocumentException(ErrCode.noteNotFoundElsewhere.msg);
        if (cur.isTrashed) throw DocumentException(ErrCode.noteNotFoundDeleted.msg);
        if (cur.doc.revision != doc.revision) throw DocumentException.conflict(cur.doc);
        final saved = doc.copyWith(revision: cur.doc.revision + 1);
        await db.notes.upsert(cur.copyWith(doc: saved, updatedAt: now().toUtc()));
        // Bản gốc chung để gộp ba bên: bản ngay trước lần sửa chưa đồng bộ đầu tiên (sửa tiếp thì giữ bản gốc đã lưu ở thao tác chờ trước đó).
        Map<String, Object?>? base;
        if (outbox != null) {
          final prior = await db.outbox.pendingBaseDoc('note', saved.id);
          base = prior == null ? documentPayload(cur.doc) : jsonDecode(prior) as Map<String, Object?>;
        }
        final payload = documentPayload(saved);
        // Thư mục của ghi chú chưa kéo về máy này: "không thư mục" chỉ là vì chưa biết, gửi đi thì ghi chú rời thư mục trên mọi máy (Q370).
        if (saved.folderId.isEmpty && cur.doc.folderId.isEmpty && await db.syncDeferred.has(SyncDeferredDao.noteRefs, saved.id)) payload.remove('folderId');
        await outbox?.record(entity: 'note', entityId: saved.id, kind: OutboxKind.update, payload: payload, baseRevision: doc.revision, baseDoc: base);
        return saved;
      });

  /// Bỏ ghi chú. Máy chủ chưa biết ghi chú (thao tác tạo chưa gửi) thì chỉ hủy hàng đợi của nó; đã gửi rồi thì xếp thao tác xóa.
  @override
  Future<void> discard(String id) async {
    final paths = await db.transaction(() async {
      final cur = await db.notes.byId(id);
      if (cur == null) return const <String>[];
      final files = await AttachmentCleanup(db, outbox).dropForNote(id);
      final rec = outbox;
      if (rec != null) {
        // Đã từng gửi (dù chưa có phản hồi) thì máy chủ có thể đang giữ nó: phải gửi lệnh xóa (Q370).
        if (await db.outbox.neverSent('note', id)) {
          await db.outbox.removeForEntity('note', id);
        } else {
          await rec.record(entity: 'note', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: cur.doc.revision);
        }
      }
      await db.notes.purge(id);
      return files;
    });
    await AttachmentCleanup.removeAfterCommit(removeFiles, paths);
  }
}

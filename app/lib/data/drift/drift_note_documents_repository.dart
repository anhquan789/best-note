import '../db/app_database.dart';
import '../sync/outbox_recorder.dart';
import '../db/note_record.dart';
import '../models/note_document.dart';
import '../repositories/note_documents_repository.dart';

/// Nội dung ghi chú lưu trong Drift. Giờ qua [now], người thao tác qua [actorId], id mới qua [newId] (không gọi đồng hồ/ngẫu nhiên trực tiếp).
class DriftNoteDocumentsRepository implements NoteDocumentsRepository {
  DriftNoteDocumentsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<NoteDocument> load(String id) async {
    final rec = await db.notes.byId(id);
    if (rec == null) throw const DocumentException('Không tìm thấy ghi chú (có thể đã bị xóa).');
    return rec.doc;
  }

  /// Id rỗng thì cấp id mới. Id đã có thì KHÔNG ghi đè, trả về bản đang lưu (idempotent thật sự: lệnh tạo phát lại không làm mất thay đổi).
  @override
  Future<NoteDocument> create(NoteDocument draft) => db.transaction(() async {
        final id = draft.id.isEmpty ? newId() : draft.id;
        final cur = await db.notes.byId(id);
        if (cur != null) return cur.doc;
        final doc = draft.copyWith(id: id, revision: draft.revision + 1);
        await db.notes.insert(NoteRecord(doc: doc, updatedAt: now().toUtc(), authorId: actorId()));
        return doc;
      });

  /// So sánh-và-đặt trên revision, nguyên tử; giữ nguyên ghim, màu, thẻ, tác giả và trạng thái thùng rác.
  @override
  Future<NoteDocument> save(NoteDocument doc) => db.transaction(() async {
        final cur = await db.notes.byId(doc.id);
        if (cur == null) throw const DocumentException('Không tìm thấy ghi chú (có thể đã bị xóa ở nơi khác).');
        if (cur.doc.revision != doc.revision) throw DocumentException.conflict(cur.doc);
        final saved = doc.copyWith(revision: cur.doc.revision + 1);
        await db.notes.upsert(cur.copyWith(doc: saved, updatedAt: now().toUtc()));
        return saved;
      });

  @override
  Future<void> discard(String id) async {
    await db.notes.purge(id);
  }
}

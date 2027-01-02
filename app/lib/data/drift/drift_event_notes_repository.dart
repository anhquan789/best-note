import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';

/// Liên kết sự kiện ⇄ ghi chú lưu trong Drift; mỗi thay đổi xếp một thao tác vào outbox TRONG CÙNG giao dịch (khi có [outbox]).
class DriftEventNotesRepository implements EventNotesRepository, BulkEventNoteImport {
  DriftEventNotesRepository(this.db, {this.outbox});
  final AppDatabase db;
  final OutboxRecorder? outbox;

  @override
  Future<List<EventNoteLink>> load() => db.eventNotes.all();

  @override
  Future<void> linkImported(List<EventNoteLink> links) => db.transaction(() async {
        // Trùng (sự kiện, lần xảy ra) trong tệp thì cái sau thắng, như gắn lần lượt.
        final byKey = {for (final l in links) eventNoteKey(l): l};
        await db.eventNotes.upsertAll(byKey.values.toList());
        await outbox?.recordCreates('event_note', [for (final e in byKey.entries) (id: e.key, payload: eventNotePayload(e.value), baseRevision: 0)]);
      });

  @override
  Future<void> link(EventNoteLink link) => db.transaction(() async {
        final existed = await db.eventNotes.find(link.eventId, link.occurrenceStartUtc) != null;
        await db.eventNotes.upsert(link);
        await outbox?.record(entity: 'event_note', entityId: eventNoteKey(link), kind: existed ? OutboxKind.update : OutboxKind.create, payload: eventNotePayload(link), baseRevision: 0);
      });

  @override
  Future<void> unlinkEvent(String eventId) => db.transaction(() async {
        final gone = await db.eventNotes.forEvent(eventId);
        await db.eventNotes.deleteForEvent(eventId);
        await _recordDeletes(gone);
      });

  @override
  Future<void> unlinkNote(String noteId) => db.transaction(() async {
        final gone = await db.eventNotes.forNote(noteId);
        await db.eventNotes.deleteForNote(noteId);
        await _recordDeletes(gone);
      });

  Future<void> _recordDeletes(List<EventNoteLink> gone) async {
    for (final l in gone) {
      await outbox?.record(entity: 'event_note', entityId: eventNoteKey(l), kind: OutboxKind.delete, payload: const {}, baseRevision: 0);
    }
  }
}

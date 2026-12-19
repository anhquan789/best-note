import '../calendar/recurrence_edit.dart';
import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../meeting/meeting_notes.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';

/// Dọn liên kết sự kiện ⇄ ghi chú ở tầng dữ liệu. MỌI hàm phải được gọi BÊN TRONG một `db.transaction` của người gọi
/// để việc dọn và thay đổi gốc cùng thành công hoặc cùng hoàn tác (lỗi ở bất kỳ bước nào ném ra, giao dịch không ghi gì).
class EventNoteCleanup {
  EventNoteCleanup(this.db, this.outbox);
  final AppDatabase db;
  final OutboxRecorder? outbox;

  bool _isFromCut(EventNoteLink l, DateTime cut) => l.occurrenceStartUtc != null && !l.occurrenceStartUtc!.isBefore(cut);

  Future<void> _delete(EventNoteLink l) async {
    await db.eventNotes.deleteLink(l.eventId, l.occurrenceStartUtc);
    await outbox?.record(entity: 'event_note', entityId: eventNoteKey(l), kind: OutboxKind.delete, payload: const {}, baseRevision: 0);
  }

  Future<void> _put(EventNoteLink l) async {
    final existed = await db.eventNotes.find(l.eventId, l.occurrenceStartUtc) != null;
    await db.eventNotes.upsert(l);
    await outbox?.record(entity: 'event_note', entityId: eventNoteKey(l), kind: existed ? OutboxKind.update : OutboxKind.create, payload: eventNotePayload(l), baseRevision: 0);
  }

  /// Sự kiện bị xóa: gỡ mọi liên kết của nó.
  Future<void> dropForEvent(String eventId) async {
    for (final l in await db.eventNotes.forEvent(eventId)) {
      await _delete(l);
    }
  }

  /// Ghi chú bị xóa vĩnh viễn: gỡ mọi liên kết trỏ tới nó ở mọi sự kiện.
  Future<void> dropForNote(String noteId) async {
    for (final l in await db.eventNotes.forNote(noteId)) {
      await _delete(l);
    }
  }

  /// Hoàn tác xóa: đặt lại các liên kết đã gỡ. Ghi chú không còn (đã xóa vĩnh viễn trong lúc chờ) thì bỏ liên kết đó để không bị treo.
  Future<void> restore(List<EventNoteLink> links) async {
    for (final l in links) {
      if (await db.notes.byId(l.noteId) == null) continue;
      await _put(l);
    }
  }

  Future<void> apply(List<LinkOp> ops) async {
    for (final op in ops) {
      switch (op) {
        case DropLink():
          final l = await db.eventNotes.find(op.eventId, op.occurrence);
          if (l != null) await _delete(l);
        case DropLinksFrom():
          for (final l in await db.eventNotes.forEvent(op.eventId)) {
            if (_isFromCut(l, op.cut)) await _delete(l);
          }
        case DropOccurrenceLinks():
          for (final l in await db.eventNotes.forEvent(op.eventId)) {
            if (l.occurrenceStartUtc != null) await _delete(l);
          }
        case MoveLink():
          final l = await db.eventNotes.find(op.fromEvent, op.fromOccurrence);
          if (l == null) break;
          await _delete(l);
          await _put(EventNoteLink(eventId: op.toEvent, occurrenceStartUtc: op.toOccurrence, noteId: l.noteId));
        case MoveLinksFrom():
          for (final l in await db.eventNotes.forEvent(op.fromEvent)) {
            if (l.occurrenceStartUtc == null) {
              // Tờ cả chuỗi: chuỗi mới thừa hưởng một bản sao, chuỗi cũ giữ nguyên.
              await _put(EventNoteLink(eventId: op.toEvent, occurrenceStartUtc: null, noteId: l.noteId));
            } else if (_isFromCut(l, op.cut)) {
              await _delete(l);
              await _put(EventNoteLink(eventId: op.toEvent, occurrenceStartUtc: l.occurrenceStartUtc, noteId: l.noteId));
            }
          }
        case ShiftLinks():
          final moved = [for (final l in await db.eventNotes.forEvent(op.eventId)) if (l.occurrenceStartUtc != null) l];
          for (final l in moved) {
            await _delete(l);
          }
          for (final l in moved) {
            await _put(EventNoteLink(eventId: l.eventId, occurrenceStartUtc: op.shift(l.occurrenceStartUtc!), noteId: l.noteId));
          }
      }
    }
  }
}

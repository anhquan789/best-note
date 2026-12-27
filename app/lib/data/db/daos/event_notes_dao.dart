import 'package:drift/drift.dart';

import '../../meeting/meeting_notes.dart';
import '../app_database.dart';

/// Khóa lần xảy ra trong DB: mili giây UTC; -1 = tờ của cả chuỗi.
int occurrenceKey(DateTime? occurrenceStartUtc) => occurrenceStartUtc?.toUtc().millisecondsSinceEpoch ?? -1;

class EventNotesDao {
  EventNotesDao(this._db);
  final AppDatabase _db;

  /// Mọi liên kết: theo sự kiện, rồi tờ cả chuỗi (-1) trước, rồi các lần theo thời gian.
  Future<List<EventNoteLink>> all() async => [
        for (final r in await (_db.select(_db.eventNoteRows)..orderBy([(t) => OrderingTerm.asc(t.eventId), (t) => OrderingTerm.asc(t.occurrenceMs)])).get()) _toModel(r),
      ];

  Future<EventNoteLink?> find(String eventId, DateTime? occurrenceStartUtc) async {
    final r = await (_db.select(_db.eventNoteRows)..where((t) => t.eventId.equals(eventId) & t.occurrenceMs.equals(occurrenceKey(occurrenceStartUtc)))).getSingleOrNull();
    return r == null ? null : _toModel(r);
  }

  /// Thêm hoặc thay theo (sự kiện, lần xảy ra).
  Future<void> upsert(EventNoteLink l) => _db.into(_db.eventNoteRows).insertOnConflictUpdate(_row(l));

  /// Cả lô trong một lượt ghi.
  Future<void> upsertAll(List<EventNoteLink> links) => _db.batch((b) => b.insertAllOnConflictUpdate(_db.eventNoteRows, [for (final l in links) _row(l)]));

  EventNoteRowsCompanion _row(EventNoteLink l) => EventNoteRowsCompanion(eventId: Value(l.eventId), occurrenceMs: Value(occurrenceKey(l.occurrenceStartUtc)), noteId: Value(l.noteId));

  Future<List<EventNoteLink>> forEvent(String eventId) async => [for (final r in await (_db.select(_db.eventNoteRows)..where((t) => t.eventId.equals(eventId))).get()) _toModel(r)];

  Future<List<EventNoteLink>> forNote(String noteId) async => [for (final r in await (_db.select(_db.eventNoteRows)..where((t) => t.noteId.equals(noteId))).get()) _toModel(r)];

  /// Xóa đúng liên kết (sự kiện, lần xảy ra); null = tờ của cả chuỗi.
  Future<int> deleteLink(String eventId, DateTime? occurrenceStartUtc) => (_db.delete(_db.eventNoteRows)..where((t) => t.eventId.equals(eventId) & t.occurrenceMs.equals(occurrenceKey(occurrenceStartUtc)))).go();

  Future<int> deleteForEvent(String eventId) => (_db.delete(_db.eventNoteRows)..where((t) => t.eventId.equals(eventId))).go();

  Future<int> deleteForNote(String noteId) => (_db.delete(_db.eventNoteRows)..where((t) => t.noteId.equals(noteId))).go();

  EventNoteLink _toModel(EventNoteRow r) => EventNoteLink(eventId: r.eventId, occurrenceStartUtc: r.occurrenceMs < 0 ? null : DateTime.fromMillisecondsSinceEpoch(r.occurrenceMs, isUtc: true), noteId: r.noteId);
}

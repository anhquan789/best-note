import '../db/app_database.dart';
import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';
import '../sync/outbox_recorder.dart';

class DriftEventNotesRepository implements EventNotesRepository {
  DriftEventNotesRepository(this.db, {this.outbox});
  final AppDatabase db;
  final OutboxRecorder? outbox;

  @override
  Future<List<EventNoteLink>> load() => throw UnimplementedError();
  @override
  Future<void> link(EventNoteLink link) => throw UnimplementedError();
  @override
  Future<void> unlinkEvent(String eventId) => throw UnimplementedError();
  @override
  Future<void> unlinkNote(String noteId) => throw UnimplementedError();
}

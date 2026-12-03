import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';

class FakeEventNotesRepository implements EventNotesRepository {
  @override
  Future<List<EventNoteLink>> load() => throw UnimplementedError();
  @override
  Future<void> link(EventNoteLink link) => throw UnimplementedError();
  @override
  Future<void> unlinkEvent(String eventId) => throw UnimplementedError();
  @override
  Future<void> unlinkNote(String noteId) => throw UnimplementedError();
}

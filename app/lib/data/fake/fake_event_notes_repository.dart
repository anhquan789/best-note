import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';

/// Bản giả giữ liên kết trong bộ nhớ (debug và test).
class FakeEventNotesRepository implements EventNotesRepository {
  final _items = <String, EventNoteLink>{};

  static String _key(String eventId, DateTime? o) => '$eventId|${o?.toUtc().millisecondsSinceEpoch ?? 'series'}';

  @override
  Future<List<EventNoteLink>> load() async {
    int ms(EventNoteLink l) => l.occurrenceStartUtc?.toUtc().millisecondsSinceEpoch ?? -1;
    final list = _items.values.toList()
      ..sort((a, b) {
        final c = a.eventId.compareTo(b.eventId);
        return c != 0 ? c : ms(a).compareTo(ms(b));
      });
    return [for (final l in list) EventNoteLink(eventId: l.eventId, occurrenceStartUtc: l.occurrenceStartUtc?.toUtc(), noteId: l.noteId)];
  }

  @override
  Future<void> link(EventNoteLink link) async => _items[_key(link.eventId, link.occurrenceStartUtc)] = link;

  @override
  Future<void> unlinkEvent(String eventId) async => _items.removeWhere((_, l) => l.eventId == eventId);

  @override
  Future<void> unlinkNote(String noteId) async => _items.removeWhere((_, l) => l.noteId == noteId);
}

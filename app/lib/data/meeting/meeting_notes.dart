import '../db/note_record.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';

class EventNoteLink {
  const EventNoteLink({required this.eventId, required this.occurrenceStartUtc, required this.noteId});
  final String eventId, noteId;
  final DateTime? occurrenceStartUtc;
}

NoteRecord buildMeetingNote(CalendarEvent e, {DateTime? occurrenceStartUtc, NoteDocument? previous, required String Function() newId, required DateTime now, required String actorId}) => throw UnimplementedError();
String? noteForOccurrence(List<EventNoteLink> l, String eventId, DateTime occurrenceStartUtc) => throw UnimplementedError();
String? seriesNoteFor(List<EventNoteLink> l, String eventId) => throw UnimplementedError();
String? previousOccurrenceNote(List<EventNoteLink> l, String eventId, DateTime occurrenceStartUtc) => throw UnimplementedError();
List<EventNoteLink> addLink(List<EventNoteLink> l, EventNoteLink link) => throw UnimplementedError();
List<EventNoteLink> removeLinksForEvent(List<EventNoteLink> l, String eventId) => throw UnimplementedError();
List<EventNoteLink> removeLinksForNote(List<EventNoteLink> l, String noteId) => throw UnimplementedError();

// Chuỗi họp: các lần họp, mang việc sang buổi sau, ghi chú của sự kiện đã xóa (Gói WP-09 lát 2). Logic thuần. (KHUNG — chưa cài đặt.)
import '../models/calendar_event.dart';
import '../models/note_document.dart';
import 'meeting_notes.dart';

enum SessionState { held, upcoming }

class SeriesSession {
  const SeriesSession({required this.startUtc, required this.ordinal, required this.state, this.noteId});
  final DateTime startUtc;
  final int ordinal;
  final SessionState state;
  final String? noteId;
}

List<SeriesSession> seriesSessions(CalendarEvent e, List<EventNoteLink> links, {required String viewerTz, required DateTime nowUtc, int past = 12, int future = 4}) => const [];

List<String> carryOverCandidates(NoteDocument previous, NoteDocument current) => const [];

NoteDocument applyCarryOver(NoteDocument current, List<String> texts, String Function() newId) => current;

enum EventNoteLinkState { none, linked, deleted }

EventNoteLinkState eventNoteLinkState(String noteId, List<CalendarEvent> events, List<EventNoteLink> links) => EventNoteLinkState.none;

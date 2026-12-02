import '../models/calendar_event.dart';

enum EditScope { thisOnly, thisAndFollowing, all }

class ScopedChange {
  const ScopedChange({required this.upserts, required this.deletes, this.seriesId, this.seriesBaseRevision});
  final List<CalendarEvent> upserts;
  final List<String> deletes;
  final String? seriesId;
  final int? seriesBaseRevision;
}

ScopedChange applyScopedEdit(CalendarEvent series, DateTime occurrenceStartUtc, CalendarEvent edited, EditScope scope, {required String Function() newId}) => throw UnimplementedError();
ScopedChange applyScopedDelete(CalendarEvent series, DateTime occurrenceStartUtc, EditScope scope) => throw UnimplementedError();

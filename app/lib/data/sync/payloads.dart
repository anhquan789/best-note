import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/note_document.dart';

String _day(DateTime d) => d.toIso8601String().substring(0, 10);
String _utc(DateTime d) => d.toUtc().toIso8601String();

/// Nội dung gửi lên máy chủ (JSON) của từng loại bản ghi: ngày thuần là `yyyy-MM-dd`, thời điểm là ISO 8601 UTC.
Map<String, Object?> taskPayload(DayTask t) => {
      'id': t.id,
      'title': t.title,
      'done': t.done,
      if (t.dueDate != null) 'dueDate': _day(t.dueDate!),
      if (t.dueUtc != null) 'dueUtc': _utc(t.dueUtc!),
      if (t.tz != null) 'tz': t.tz,
    };

Map<String, Object?> eventPayload(CalendarEvent e) => {
      'id': e.id,
      'title': e.title,
      'colorIndex': e.colorIndex,
      'noteId': e.noteId,
      'allDay': e.allDay,
      if (e.startDate != null) 'startDate': _day(e.startDate!),
      if (e.endDate != null) 'endDate': _day(e.endDate!),
      if (e.startUtc != null) 'startUtc': _utc(e.startUtc!),
      if (e.endUtc != null) 'endUtc': _utc(e.endUtc!),
      if (e.tz != null) 'tz': e.tz,
      if (e.rrule != null) 'rrule': e.rrule,
      'exdates': [for (final d in e.exdates) _utc(d)],
    };

Map<String, Object?> documentPayload(NoteDocument d) => {
      'id': d.id,
      'title': d.title,
      'folderId': d.folderId,
      'blocks': [for (final b in d.blocks) {'id': b.id, 'kind': b.kind.name, 'text': b.text, 'done': b.done}],
    };

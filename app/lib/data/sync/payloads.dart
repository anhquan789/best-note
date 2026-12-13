import '../../core/utils/inline_spans.dart';
import '../meeting/meeting_notes.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/note_attachment.dart';
import '../models/note_document.dart';
import '../models/note_template.dart';
import '../models/tag.dart';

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
      'assigneeId': t.assigneeId,
      'noteId': t.noteId,
      'blockId': t.blockId,
      if (t.remindMinutes != null) 'remindMinutes': t.remindMinutes,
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
      'location': e.location,
      'attendees': e.attendees,
      'reminders': e.reminders,
    };

Map<String, Object?> documentPayload(NoteDocument d) => {
      'id': d.id,
      'title': d.title,
      'folderId': d.folderId,
      'blocks': [
        for (final b in d.blocks)
          {
            'id': b.id,
            'kind': b.kind.name,
            'text': b.text,
            'done': b.done,
            if (b.highlight != 0) 'highlight': b.highlight,
            if (b.spans.isNotEmpty) 'spans': encodeSpans(b.spans),
            if (b.isTable) ...{'cells': b.cells, 'header': b.headerRow},
          },
      ],
    };

Map<String, Object?> folderPayload(Folder f) => {'id': f.id, 'name': f.name, 'colorIndex': f.colorIndex};

Map<String, Object?> tagPayload(Tag t) => {'id': t.id, 'name': t.name, 'colorIndex': t.colorIndex};

/// [index] (nếu có) là vị trí trong danh sách mẫu của team, dùng khi khôi phục mẫu đã xóa.
Map<String, Object?> templatePayload(NoteTemplate t, {int? index}) => {
      'id': t.id,
      'name': t.name,
      'description': t.description,
      'icon': t.icon,
      'colorIndex': t.colorIndex,
      'createdBy': t.createdBy,
      'blocks': [for (final b in t.blocks) {'kind': b.kind.name, 'text': b.text}],
      'index': ?index,
    };

/// Khóa của một liên kết sự kiện–ghi chú trong outbox: "sự kiện|mili giây UTC của lần xảy ra" hoặc "sự kiện|series".
String eventNoteKey(EventNoteLink l) => '${l.eventId}|${l.occurrenceStartUtc?.toUtc().millisecondsSinceEpoch ?? 'series'}';

Map<String, Object?> eventNotePayload(EventNoteLink l) => {'eventId': l.eventId, 'occurrenceUtc': l.occurrenceStartUtc == null ? null : _utc(l.occurrenceStartUtc!), 'noteId': l.noteId};

Map<String, Object?> attachmentPayload(NoteAttachment a) => {'id': a.id, 'noteId': a.noteId, 'name': a.name, 'sizeBytes': a.sizeBytes, 'addedBy': a.addedBy};

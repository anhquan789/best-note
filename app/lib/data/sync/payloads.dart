import 'dart:convert';

import '../../core/utils/inline_spans.dart';
import '../meeting/meeting_notes.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/note_attachment.dart';
import '../models/note_document.dart';
import '../db/note_record.dart';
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

/// Bản gửi ĐỒNG BỘ: máy chủ ghi kiểu gộp nên giá trị đã bỏ (lời nhắc, giờ, lặp) phải là `null` tường minh, thiếu khóa thì giá trị cũ còn nguyên.
Map<String, Object?> taskSyncPayload(DayTask t) => {'dueDate': null, 'dueUtc': null, 'tz': null, 'remindMinutes': null, ...taskPayload(t)};

Map<String, Object?> eventSyncPayload(CalendarEvent e) => {'startDate': null, 'endDate': null, 'startUtc': null, 'endUtc': null, 'tz': null, 'rrule': null, ...eventPayload(e)};

/// Thao tác SỬA chỉ mang trường người dùng đổi ([after] khác [before]), kèm mã: trường không đổi có thể đang mang giá trị của bản app mới hơn mà máy
/// này đọc không hết (Q388), gửi lại là ghi đè mất.
Map<String, Object?> changedFields(Map<String, Object?> after, Map<String, Object?> before) =>
    {'id': after['id'], for (final e in after.entries) if (jsonEncode(e.value) != jsonEncode(before[e.key])) e.key: e.value};

/// Thao tác TẠO cho bản ghi đã có thuộc tính (nhân bản, giữ thành ghi chú mới): nội dung kèm thẻ, màu, biểu tượng khác mặc định.
Map<String, Object?> noteCreatePayload(NoteRecord r) => {
      ...documentPayload(r.doc),
      if (r.tagIds.isNotEmpty) 'tagIds': r.tagIds,
      if (r.colorIndex != 0) 'colorIndex': r.colorIndex,
      if (r.icon.isNotEmpty) 'icon': r.icon,
    };

Map<String, Object?> documentPayload(NoteDocument d) => {
      'id': d.id,
      'title': d.title,
      'folderId': d.folderId,
      'blocks': [for (final b in d.blocks) blockPayload(b)],
    };

/// Khối của bản app mới hơn gửi lại y nguyên (Q328).
Map<String, Object?> blockPayload(DocBlock b) => b.foreign != null ? {...b.foreign!, 'id': b.id} : {
      'id': b.id,
      'kind': b.kind.name,
      'text': b.text,
      'done': b.done,
      if (b.highlight != 0) 'highlight': b.highlight,
      if (b.spans.isNotEmpty) 'spans': encodeSpans(b.spans),
      if (b.isTable) ...{'cells': b.cells, 'header': b.headerRow},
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
      'blocks': [for (final b in t.blocks) {'kind': b.kind.name, 'text': b.text, ...b.extras}],
      'index': ?index,
    };

/// Khóa của một liên kết sự kiện–ghi chú trong outbox: "sự kiện|mili giây UTC của lần xảy ra" hoặc "sự kiện|series".
String eventNoteKey(EventNoteLink l) => '${l.eventId}|${l.occurrenceStartUtc?.toUtc().millisecondsSinceEpoch ?? 'series'}';

Map<String, Object?> eventNotePayload(EventNoteLink l) => {'eventId': l.eventId, 'occurrenceUtc': l.occurrenceStartUtc == null ? null : _utc(l.occurrenceStartUtc!), 'noteId': l.noteId};

Map<String, Object?> attachmentPayload(NoteAttachment a) => {'id': a.id, 'noteId': a.noteId, 'name': a.name, 'sizeBytes': a.sizeBytes, 'addedBy': a.addedBy};

// ---- Ngược lại: dựng mô hình từ JSON của thao tác/bản máy chủ. Dữ liệu sai kiểu không làm sập: dùng giá trị mặc định. ----

String _s(Object? v) => v is String ? v : '';
/// Ngày thuần `yyyy-MM-dd` là ngày UTC (không phải nửa đêm theo giờ máy: sẽ lệch một ngày ở múi giờ dương); còn lại là ISO 8601 có múi giờ.
DateTime? _dt(Object? v) {
  if (v is! String) return null;
  final d = DateTime.tryParse(v);
  if (d == null) return null;
  return v.length == 10 ? DateTime.utc(d.year, d.month, d.day) : d.toUtc();
}

CalendarEvent eventFromPayload(Map<String, Object?> p, {required int revision}) {
  List<Object?> list(Object? v) => v is List ? v : const [];
  final ex = [for (final e in list(p['exdates'])) ?_dt(e)];
  final att = [for (final e in list(p['attendees'])) if (e is String) e];
  final rem = [for (final e in list(p['reminders'])) if (e is int) e];
  final rrule = p['rrule'] is String ? p['rrule']! as String : null;
  final color = p['colorIndex'] is int ? p['colorIndex']! as int : 0;
  final start = _dt(p['startDate']);
  if (p['allDay'] == true && start != null) {
    return CalendarEvent.allDay(id: _s(p['id']), title: _s(p['title']), startDate: start, endDate: _dt(p['endDate']), colorIndex: color, noteId: _s(p['noteId']), revision: revision, rrule: rrule, exdates: ex, location: _s(p['location']), attendees: att, reminders: rem);
  }
  final su = _dt(p['startUtc']) ?? DateTime.utc(1970);
  return CalendarEvent.timed(id: _s(p['id']), title: _s(p['title']), startUtc: su, endUtc: _dt(p['endUtc']) ?? su, tz: _s(p['tz']).isEmpty ? 'UTC' : _s(p['tz']), colorIndex: color, noteId: _s(p['noteId']), revision: revision, rrule: rrule, exdates: ex, location: _s(p['location']), attendees: att, reminders: rem);
}

DayTask taskFromPayload(Map<String, Object?> p, {required int revision}) {
  final due = _dt(p['dueUtc']);
  final remind = p['remindMinutes'] is int ? p['remindMinutes']! as int : null;
  if (due != null) {
    return DayTask.timed(id: _s(p['id']), title: _s(p['title']), dueUtc: due, tz: _s(p['tz']).isEmpty ? 'UTC' : _s(p['tz']), done: p['done'] == true, revision: revision, assigneeId: _s(p['assigneeId']), noteId: _s(p['noteId']), blockId: _s(p['blockId']), remindMinutes: remind);
  }
  return DayTask.dated(id: _s(p['id']), title: _s(p['title']), dueDate: _dt(p['dueDate']) ?? DateTime.utc(1970), done: p['done'] == true, revision: revision, assigneeId: _s(p['assigneeId']), noteId: _s(p['noteId']), blockId: _s(p['blockId']), remindMinutes: remind);
}


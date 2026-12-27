import 'dart:convert';

import '../../core/utils/note_style.dart';
import '../../core/utils/rrule.dart';
import '../../core/utils/zoned_time.dart';
import '../calendar/event_fields.dart';
import '../firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/note_template.dart';
import '../providers/calendar_providers.dart' show maxEventTitle;
import '../providers/tasks_providers.dart' show maxTaskTitle;
import '../providers/templates_providers.dart' show maxTemplateName;
import '../reminders/event_reminders.dart';
import '../sync/payloads.dart';

/// Làm sạch sự kiện, việc, mẫu đọc từ tệp (dữ liệu KHÔNG TIN CẬY). Trả null nếu mục không dùng được (tên rỗng, ngày vô lý).
const _maxTemplateDescription = 500, _maxRuleLength = 500, _maxExdates = 1000, _maxAttendees = 50, _maxTemplateBlocks = 200, _maxBlockText = 10000, _maxSpanDays = 366;

String _cut(String raw, int max) => String.fromCharCodes(raw.trim().runes.take(max)).trim();
bool _saneDate(DateTime d) => d.year >= 1970 && d.year <= 2200;

String? _rule(String? raw) {
  if (raw == null || raw.trim().isEmpty || raw.length > _maxRuleLength) return null;
  try {
    RRule.parse(raw);
    return raw;
  } catch (_) {
    return null;
  }
}

/// Múi giờ lạ làm hỏng mọi phép đổi giờ về sau: về UTC.
String _zone(String raw) => isKnownZone(raw) ? raw : 'UTC';

CalendarEvent? cleanEvent(CalendarEvent e, {required int colors}) {
  final title = _cut(e.title, maxEventTitle);
  final start = e.allDay ? e.startDate! : e.startUtc!, end = e.allDay ? e.endDate! : e.endUtc!;
  if (title.isEmpty || !_saneDate(start) || !_saneDate(end) || end.difference(start).inDays > _maxSpanDays) return null;
  final color = e.colorIndex >= 0 && e.colorIndex < colors ? e.colorIndex : 0;
  final rrule = _rule(e.rrule);
  final exdates = rrule == null ? const <DateTime>[] : e.exdates.where(_saneDate).take(_maxExdates).toList();
  final location = _cut(e.location, maxEventLocation);
  final attendees = e.attendees.toSet().take(_maxAttendees).toList();
  final reminders = normalizeReminders(e.reminders);
  return e.allDay
      ? CalendarEvent.allDay(id: e.id, title: title, startDate: start, endDate: end, colorIndex: color, noteId: e.noteId, rrule: rrule, exdates: exdates, location: location, attendees: attendees, reminders: reminders)
      : CalendarEvent.timed(id: e.id, title: title, startUtc: start, endUtc: end, tz: _zone(e.tz!), colorIndex: color, noteId: e.noteId, rrule: rrule, exdates: exdates, location: location, attendees: attendees, reminders: reminders);
}

DayTask? cleanTask(DayTask t) {
  final title = _cut(t.title, maxTaskTitle);
  if (title.isEmpty || !_saneDate(t.hasTime ? t.dueUtc! : t.dueDate!)) return null;
  final remind = t.remindMinutes?.clamp(0, maxReminderMinutes);
  return t.hasTime
      ? DayTask.timed(id: t.id, title: title, dueUtc: t.dueUtc!, tz: _zone(t.tz!), done: t.done, assigneeId: t.assigneeId, noteId: t.noteId, blockId: t.blockId, remindMinutes: remind)
      : DayTask.dated(id: t.id, title: title, dueDate: t.dueDate!, done: t.done, assigneeId: t.assigneeId, noteId: t.noteId, blockId: t.blockId, remindMinutes: remind);
}

NoteTemplate? cleanTemplate(NoteTemplate t) {
  final name = _cut(t.name, maxTemplateName);
  final blocks = [
    for (final b in t.blocks.take(_maxTemplateBlocks))
      b.text.length <= _maxBlockText ? b : TemplateBlock(b.kind, b.text.substring(0, _maxBlockText), style: b.style, highlight: b.highlight, cells: b.cells, headerRow: b.headerRow),
  ];
  if (name.isEmpty || blocks.isEmpty) return null;
  // Giữ mô tả, biểu tượng, màu của tệp (Q353); giá trị lạ về mặc định của mẫu team.
  final clean = NoteTemplate(id: t.id, name: name, description: _cut(t.description, _maxTemplateDescription), icon: noteIcons.contains(t.icon) ? t.icon : 'star', colorIndex: t.colorIndex >= 0 && t.colorIndex < 8 ? t.colorIndex : 3, blocks: blocks, custom: true);
  // Lớn hơn mức máy chủ nhận thì thao tác gửi sẽ bị từ chối mãi.
  return utf8.encode(jsonEncode(templatePayload(clean))).length <= FirestoreRemoteGateway.noteMaxBytes ? clean : null;
}

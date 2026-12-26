import 'dart:convert';

import '../db/app_database.dart';
import '../db/note_record.dart';
import '../meeting/meeting_notes.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/note_template.dart';
import '../models/tag.dart';
import '../sync/note_merge.dart';
import '../sync/payloads.dart';

class ExportFormatException implements Exception {
  const ExportFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

class WorkspaceExport {
  WorkspaceExport({
    required this.workspaceName,
    required this.exportedAt,
    this.folders = const [],
    this.tags = const [],
    this.notes = const [],
    this.events = const [],
    this.tasks = const [],
    this.templates = const [],
    this.eventNotes = const [],
  });
  final String workspaceName;
  final DateTime exportedAt;
  final List<Folder> folders;
  final List<Tag> tags;
  final List<NoteRecord> notes;
  final List<CalendarEvent> events;
  final List<DayTask> tasks;
  final List<NoteTemplate> templates;
  final List<EventNoteLink> eventNotes;
}

const _format = 'best-note-export';
const _version = 1;

/// Xuất toàn bộ NỘI DUNG của không gian ra JSON (UTF-8, giữ nguyên tiếng Việt/Nhật). Không gồm thông tin thành viên (email, vai trò) và các số đếm suy ra.
/// Phiên bản định dạng: 1. Thêm trường mới là tương thích; đổi nghĩa trường phải tăng phiên bản.
String exportJson(WorkspaceExport e) {
  final map = <String, Object?>{
    'format': _format,
    'version': _version,
    'exportedAt': e.exportedAt.toUtc().toIso8601String(),
    'workspace': {'name': e.workspaceName},
    'folders': [for (final f in e.folders) folderPayload(f)],
    'tags': [for (final t in e.tags) tagPayload(t)],
    'notes': [
      for (final n in e.notes)
        {
          ...documentPayload(n.doc),
          'revision': n.doc.revision,
          'updatedAt': n.updatedAt.toUtc().toIso8601String(),
          'pinned': n.pinned,
          'colorIndex': n.colorIndex,
          if (n.icon.isNotEmpty) 'icon': n.icon,
          'authorId': n.authorId,
          'tagIds': n.tagIds,
          'deletedAt': n.deletedAt?.toUtc().toIso8601String(),
          'deletedBy': n.deletedBy,
        },
    ],
    'events': [for (final ev in e.events) {...eventPayload(ev), 'revision': ev.revision}],
    'tasks': [for (final t in e.tasks) {...taskPayload(t), 'revision': t.revision}],
    'templates': [for (final t in e.templates) templatePayload(t)],
    'eventNotes': [for (final l in e.eventNotes) eventNotePayload(l)],
  };
  return jsonEncode(map);
}

ExportFormatException _bad(String section, int index, Object why) => ExportFormatException('Tệp xuất bị hỏng ở "$section" (mục số ${index + 1}): $why');

String _str(Map<String, Object?> m, String key) {
  final v = m[key];
  if (v is String) return v;
  throw FormatException('thiếu hoặc sai trường "$key"');
}

int _int(Map<String, Object?> m, String key, [int fallback = 0]) {
  final v = m[key];
  if (v == null) return fallback;
  if (v is int) return v;
  throw FormatException('sai kiểu trường "$key"');
}

bool _bool(Map<String, Object?> m, String key) => m[key] == true;

DateTime _dt(String v) => DateTime.parse(v).toUtc();

DateTime _day(String v) {
  final d = DateTime.parse(v);
  return DateTime.utc(d.year, d.month, d.day);
}

List<Map<String, Object?>> _list(Map<String, Object?> root, String key) {
  final v = root[key];
  if (v == null) return const [];
  if (v is! List) throw ExportFormatException('Tệp xuất bị hỏng: "$key" phải là danh sách');
  return [
    for (var i = 0; i < v.length; i++)
      if (v[i] is Map<String, Object?>) v[i] as Map<String, Object?> else throw _bad(key, i, 'không phải một đối tượng'),
  ];
}

/// Đọc tệp do [exportJson] sinh ra. Từ chối tệp sai định dạng hoặc từ phiên bản MỚI HƠN (không đoán); bỏ qua trường lạ; thiếu bộ sưu tập tùy chọn coi như rỗng.
/// Lỗi trong một bản ghi được báo kèm tên bộ sưu tập và số thứ tự.
WorkspaceExport importJson(String json) {
  final Object? root;
  try {
    root = jsonDecode(json);
  } on FormatException {
    throw const ExportFormatException('Đây không phải tệp xuất hợp lệ (không đọc được JSON).');
  }
  if (root is! Map<String, Object?> || root['format'] != _format) throw const ExportFormatException('Đây không phải tệp xuất của ứng dụng này.');
  final Map<String, Object?> data = root;
  final version = data['version'];
  if (version is! int || version < 1) throw const ExportFormatException('Tệp xuất thiếu số phiên bản hợp lệ.');
  if (version > _version) throw ExportFormatException('Tệp này do phiên bản mới hơn của ứng dụng tạo ra (phiên bản $version). Hãy cập nhật ứng dụng để mở.');

  T each<T>(String section, int i, T Function() f) {
    try {
      return f();
    } on FormatException catch (e) {
      throw _bad(section, i, e.message);
    } on TypeError catch (e) {
      throw _bad(section, i, e);
    }
  }

  List<T> parse<T>(String section, T Function(Map<String, Object?>) f) {
    final items = _list(data, section);
    return [for (var i = 0; i < items.length; i++) each(section, i, () => f(items[i]))];
  }

  final exportedAt = _dt(data['exportedAt'] as String? ?? (throw const ExportFormatException('Tệp xuất thiếu thời điểm xuất.')));
  final ws = data['workspace'];
  return WorkspaceExport(
    workspaceName: ws is Map && ws['name'] is String ? ws['name'] as String : '',
    exportedAt: exportedAt,
    folders: parse('folders', (m) => Folder(id: _str(m, 'id'), name: _str(m, 'name'), count: 0, colorIndex: _int(m, 'colorIndex'))),
    tags: parse('tags', (m) => Tag(id: _str(m, 'id'), name: _str(m, 'name'), colorIndex: _int(m, 'colorIndex'), count: 0)),
    notes: parse('notes', (m) {
      final id = _str(m, 'id');
      if (id.isEmpty) throw const FormatException('id rỗng');
      final doc = documentFromPayload(m, revision: _int(m, 'revision'));
      final del = m['deletedAt'];
      return NoteRecord(
        doc: doc,
        updatedAt: _dt(_str(m, 'updatedAt')),
        pinned: _bool(m, 'pinned'),
        colorIndex: _int(m, 'colorIndex'),
        icon: m['icon'] is String ? m['icon'] as String : '',
        authorId: m['authorId'] is String ? m['authorId'] as String : '',
        deletedAt: del is String ? _dt(del) : null,
        deletedBy: m['deletedBy'] is String ? m['deletedBy'] as String : '',
        tagIds: [for (final t in (m['tagIds'] as List? ?? const [])) t as String],
      );
    }),
    events: parse('events', (m) {
      final rrule = m['rrule'] is String ? m['rrule'] as String : null;
      final common = (id: _str(m, 'id'), title: _str(m, 'title'), colorIndex: _int(m, 'colorIndex'), noteId: m['noteId'] is String ? m['noteId'] as String : '', revision: _int(m, 'revision'));
      final ex = [for (final x in (m['exdates'] as List? ?? const [])) x as String];
      final location = m['location'] is String ? m['location'] as String : '';
      final attendees = [for (final a in (m['attendees'] as List? ?? const [])) a as String];
      final reminders = [for (final r in (m['reminders'] as List? ?? const [])) r as int];
      if (_bool(m, 'allDay')) {
        if (_day(_str(m, 'endDate')).isBefore(_day(_str(m, 'startDate')))) throw const FormatException('kết thúc trước lúc bắt đầu');
        return CalendarEvent.allDay(id: common.id, title: common.title, startDate: _day(_str(m, 'startDate')), endDate: _day(_str(m, 'endDate')), colorIndex: common.colorIndex, noteId: common.noteId, revision: common.revision, rrule: rrule, exdates: [for (final x in ex) _day(x)], location: location, attendees: attendees, reminders: reminders);
      }
      if (_dt(_str(m, 'endUtc')).isBefore(_dt(_str(m, 'startUtc')))) throw const FormatException('kết thúc trước lúc bắt đầu');
      return CalendarEvent.timed(id: common.id, title: common.title, startUtc: _dt(_str(m, 'startUtc')), endUtc: _dt(_str(m, 'endUtc')), tz: _str(m, 'tz'), colorIndex: common.colorIndex, noteId: common.noteId, revision: common.revision, rrule: rrule, exdates: [for (final x in ex) _dt(x)], location: location, attendees: attendees, reminders: reminders);
    }),
    tasks: parse('tasks', (m) {
      final id = _str(m, 'id'), title = _str(m, 'title');
      final done = _bool(m, 'done'), rev = _int(m, 'revision');
      String text(String key) => m[key] is String ? m[key] as String : '';
      final assignee = text('assigneeId'), noteId = text('noteId'), blockId = text('blockId');
      final remind = m['remindMinutes'] is int ? m['remindMinutes'] as int : null;
      if (m['dueUtc'] is String) return DayTask.timed(id: id, title: title, dueUtc: _dt(m['dueUtc'] as String), tz: _str(m, 'tz'), done: done, revision: rev, assigneeId: assignee, noteId: noteId, blockId: blockId, remindMinutes: remind);
      return DayTask.dated(id: id, title: title, dueDate: _day(_str(m, 'dueDate')), done: done, revision: rev, assigneeId: assignee, noteId: noteId, blockId: blockId, remindMinutes: remind);
    }),
    eventNotes: parse('eventNotes', (m) => EventNoteLink(eventId: _str(m, 'eventId'), occurrenceStartUtc: m['occurrenceUtc'] is String ? _dt(m['occurrenceUtc'] as String) : null, noteId: _str(m, 'noteId'))),
    templates: parse('templates', (m) => NoteTemplate(
          id: _str(m, 'id'),
          name: _str(m, 'name'),
          description: m['description'] is String ? m['description'] as String : '',
          icon: m['icon'] is String ? m['icon'] as String : '',
          colorIndex: _int(m, 'colorIndex'),
          custom: true,
          createdBy: m['createdBy'] is String ? m['createdBy'] as String : '',
          blocks: [
            for (final b in (m['blocks'] as List? ?? const []))
              TemplateBlock.fromWire(b as Map),
          ],
        )),
  );
}

/// Đọc toàn bộ nội dung từ DB cục bộ: ghi chú còn hoạt động VÀ trong thùng rác, thư mục, thẻ, sự kiện, việc, mẫu của team.
Future<WorkspaceExport> exportWorkspace(AppDatabase db, {required String workspaceName, required DateTime now}) async => WorkspaceExport(
      workspaceName: workspaceName,
      exportedAt: now,
      folders: await db.folders.all(),
      tags: await db.tags.all(),
      notes: [...await db.notes.listActive(), ...await db.notes.listTrashed()],
      events: await db.events.all(),
      tasks: await db.tasks.all(),
      templates: await db.templates.all(),
      eventNotes: await db.eventNotes.all(),
    );

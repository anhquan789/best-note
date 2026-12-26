import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q292: nhập sự kiện, việc, mẫu và liên kết từ gói xuất.
final _at = DateTime.utc(2026, 12, 26);

NoteRecord note(String id, {DateTime? deleted}) => NoteRecord(
      doc: NoteDocument(id: id, title: 'Ghi chú $id', blocks: const [DocBlock(id: 'khoi', kind: DocBlockKind.task, text: 'làm')]),
      updatedAt: _at,
      deletedAt: deleted,
    );

CalendarEvent weekly({String id = 'e1', String title = 'Họp tuần', String noteId = 'n1', String tz = 'Asia/Tokyo', String? rrule = 'FREQ=WEEKLY;BYDAY=MO'}) => CalendarEvent.timed(
      id: id,
      title: title,
      startUtc: DateTime.utc(2026, 12, 28, 1),
      endUtc: DateTime.utc(2026, 12, 28, 2),
      tz: tz,
      colorIndex: 3,
      noteId: noteId,
      revision: 7,
      rrule: rrule,
      exdates: [DateTime.utc(2027, 1, 4, 1)],
      location: 'Phòng 2',
      attendees: const ['u1', 'nguoi-la'],
      reminders: const [10, 60],
    );

final allDay = CalendarEvent.allDay(id: 'e2', title: 'Nghỉ', startDate: DateTime.utc(2027, 1, 1), endDate: DateTime.utc(2027, 1, 3), noteId: 'da-xoa');

Uint8List export({List<NoteRecord> notes = const [], List<CalendarEvent> events = const [], List<DayTask> tasks = const [], List<NoteTemplate> templates = const [], List<EventNoteLink> links = const []}) =>
    Uint8List.fromList(utf8.encode(exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: _at, notes: notes, events: events, tasks: tasks, templates: templates, eventNotes: links))));

const template = NoteTemplate(id: 't1', name: 'Mẫu cũ', description: '', icon: 'star', colorIndex: 1, custom: true, blocks: [TemplateBlock(TemplateBlockKind.title, 'Tiêu đề'), TemplateBlock(TemplateBlockKind.paragraph, 'Nội dung')]);

Uint8List sample() => export(
      notes: [note('n1'), note('da-xoa', deleted: _at)],
      events: [weekly(), allDay],
      tasks: [
        DayTask.dated(id: 'k1', title: 'Việc từ khối', dueDate: DateTime.utc(2027, 1, 2), noteId: 'n1', blockId: 'khoi', assigneeId: 'u1'),
        DayTask.timed(id: 'k2', title: 'Việc tự do', dueUtc: DateTime.utc(2027, 1, 2, 3), tz: 'Asia/Ho_Chi_Minh', done: true, noteId: 'da-xoa', blockId: 'khoi', assigneeId: 'nguoi-la'),
      ],
      templates: const [template],
      links: [const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'), const EventNoteLink(eventId: 'e2', occurrenceStartUtc: null, noteId: 'da-xoa')],
    );

Matcher fails(ImportError e) => throwsA(isA<ImportException>().having((x) => x.error, 'error', e));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  ProviderContainer boot() {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    return c;
  }

  test('xem trước đếm đủ; tệp chỉ có lịch (không ghi chú) vẫn nhập được', () {
    final p = parseNoteImport('du-lieu.json', sample());
    expect((p.notes.length, p.events.length, p.tasks.length, p.templates.length), (1, 2, 2, 1));
    expect(parseNoteImport('du-lieu.json', export(events: [allDay])).events, hasLength(1));
  });

  test('nhập thành mục MỚI, giữ lặp/ngoại lệ/cả ngày/múi giờ; liên kết trỏ ghi chú vừa nhập; người lạ bị bỏ', () async {
    final c = boot();
    final db = c.read(appDatabaseProvider);
    final result = await c.read(noteImporterProvider).run(parseNoteImport('du-lieu.json', sample()), members: {'u1'});
    final imported = (await db.notes.listActive()).firstWhere((n) => n.id == result.noteIds.single);
    final events = await db.events.all();
    final made = events.where((e) => result.eventIds.contains(e.id)).toList();
    expect(made, hasLength(2));
    final w = made.firstWhere((e) => e.title == 'Họp tuần'), a = made.firstWhere((e) => e.title == 'Nghỉ');
    expect((w.id == 'e1', w.rrule, w.tz, w.startUtc, w.location, w.colorIndex), (false, 'FREQ=WEEKLY;BYDAY=MO', 'Asia/Tokyo', DateTime.utc(2026, 12, 28, 1), 'Phòng 2', 3));
    expect(w.exdates, [DateTime.utc(2027, 1, 4, 1)]);
    expect(w.attendees.join(','), 'u1');
    expect(w.reminders.join(','), '10,60');
    expect((w.noteId, a.noteId), (imported.id, ''));
    expect((a.startDate, a.endDate), (DateTime.utc(2027, 1, 1), DateTime.utc(2027, 1, 3)));

    final tasks = [for (final t in await db.tasks.all()) if (result.taskIds.contains(t.id)) t];
    final fromBlock = tasks.firstWhere((t) => t.title == 'Việc từ khối'), free = tasks.firstWhere((t) => t.title == 'Việc tự do');
    expect((fromBlock.noteId, fromBlock.blockId, fromBlock.assigneeId), (imported.id, imported.doc.blocks.single.id, 'u1'));
    expect((free.noteId, free.blockId, free.assigneeId, free.done, free.tz), ('', '', '', true, 'Asia/Ho_Chi_Minh'));
    expect(tasks, hasLength(2), reason: 'việc từ khối không nhân đôi');

    final links = await db.eventNotes.all();
    expect([for (final l in links) (l.eventId, l.noteId)], [(w.id, imported.id)]);
    expect([for (final t in await db.templates.all()) t.name], contains('Mẫu cũ'));
  });

  test('nhập hai lần: hai bản riêng; mẫu trùng tên được thêm số', () async {
    final c = boot();
    final db = c.read(appDatabaseProvider);
    final importer = c.read(noteImporterProvider);
    await importer.run(parseNoteImport('du-lieu.json', sample()));
    await importer.run(parseNoteImport('du-lieu.json', sample()));
    expect([for (final t in await db.templates.all()) if (t.name.startsWith('Mẫu cũ')) t.name]..sort(), ['Mẫu cũ', 'Mẫu cũ (2)']);
  });

  test('Hoàn tác gỡ đúng những gì lượt đó tạo', () async {
    final c = boot();
    final db = c.read(appDatabaseProvider);
    final importer = c.read(noteImporterProvider);
    await importer.run(parseNoteImport('du-lieu.json', sample()));
    final before = ((await db.events.all()).length, (await db.tasks.all()).length, (await db.templates.all()).length, (await db.eventNotes.all()).length, (await db.notes.listActive()).length);
    await importer.undo(await importer.run(parseNoteImport('du-lieu.json', sample())));
    final after = ((await db.events.all()).length, (await db.tasks.all()).length, (await db.templates.all()).length, (await db.eventNotes.all()).length, (await db.notes.listActive()).length);
    expect(after, before);
  });

  test('dữ liệu không tin cậy: luật lặp hỏng bỏ, múi giờ lạ về UTC, tên dài cắt, tên rỗng bỏ, nhắc bị kẹp, màu lạ về 0', () {
    final p = parseNoteImport('du-lieu.json', export(events: [
      weekly(id: 'a', title: 'x' * 500, rrule: 'linh tinh', tz: 'Sao/Hoa'),
      weekly(id: 'b', title: '   '),
      CalendarEvent.allDay(id: 'c', title: 'c', startDate: _at, colorIndex: 99, reminders: const [-5, 999999, 1, 2, 3, 4, 5, 6], location: 'l' * 999),
    ]));
    expect(p.events.map((e) => e.title.length), [120, 1]);
    expect((p.events.first.rrule, p.events.first.tz), (null, 'UTC'));
    expect(() => wallTime(p.events.first.startUtc!, p.events.first.tz!), returnsNormally);
    final c = p.events.last;
    expect((c.colorIndex, c.location.length, c.reminders.length), (0, 200, 5));
    expect(c.reminders.every((m) => m >= 0 && m <= 40320), isTrue);
  });

  test('sự kiện kết thúc trước lúc bắt đầu: tệp hỏng, không tạo sự kiện ngược giờ', () {
    final map = jsonDecode(utf8.decode(export(events: [weekly()]))) as Map<String, Object?>;
    ((map['events']! as List).single as Map<String, Object?>)['endUtc'] = '2026-12-27T00:00:00.000Z';
    expect(() => importJson(jsonEncode(map)), throwsA(isA<ExportFormatException>()));
  });

  test('mẫu vượt mức máy chủ nhận bị bỏ; mục bị bỏ được đếm để báo', () {
    final huge = NoteTemplate(id: 't2', name: 'Khổng lồ', description: '', icon: 'star', colorIndex: 1, custom: true, blocks: [for (var i = 0; i < 150; i++) TemplateBlock(TemplateBlockKind.paragraph, 'x' * 9000)]);
    final p = parseNoteImport('du-lieu.json', export(
      events: [weekly(id: 'b', title: '   '), allDay],
      tasks: [DayTask.dated(id: 'k', title: ' ', dueDate: _at)],
      templates: [template, huge],
    ));
    expect([for (final t in p.templates) t.name], ['Mẫu cũ']);
    expect(p.badItems, 3);
  });

  test('quá nhiều sự kiện, việc hoặc mẫu thì không nhập gì', () {
    expect(() => parseNoteImport('du-lieu.json', export(events: [for (var i = 0; i <= maxImportEvents; i++) CalendarEvent.allDay(id: '$i', title: 't', startDate: _at)])), fails(ImportError.tooManyItems));
    expect(() => parseNoteImport('du-lieu.json', export(tasks: [for (var i = 0; i <= maxImportTasks; i++) DayTask.dated(id: '$i', title: 't', dueDate: _at)])), fails(ImportError.tooManyItems));
    expect(() => parseNoteImport('du-lieu.json', export(templates: [for (var i = 0; i <= maxImportTemplates; i++) template])), fails(ImportError.tooManyItems));
  });
}

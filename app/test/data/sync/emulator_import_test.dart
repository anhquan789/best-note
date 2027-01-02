@Tags(['emulator'])
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q283: ghi chú nhập từ tệp do app xuất sang máy thứ hai đủ nội dung, màu, biểu tượng, thẻ (Emulator, Rules thật).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('nhập ở máy A, máy B thấy đúng; hoàn tác thì máy B thấy trong thùng rác', () async {
    final u = 'imp${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final json = exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: DateTime.utc(2026, 12, 26), folders: const [
      Folder(id: 'cu-f', name: 'Khách hàng', count: 0, colorIndex: 4),
    ], tags: const [
      Tag(id: 'old', name: 'gấp', colorIndex: 4, count: 0),
    ], notes: [
      NoteRecord(
        doc: const NoteDocument(id: 'x', title: 'Từ tệp 日本', folderId: 'cu-f', blocks: [
          DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Chữ', highlight: 2),
          DocBlock(id: 't', kind: DocBlockKind.table, cells: [['a', 'b'], ['c', 'd']]),
        ]),
        updatedAt: DateTime.utc(2026, 12, 26),
        colorIndex: 3,
        icon: 'star',
        tagIds: const ['old'],
      ),
    ]));
    var n = 0;
    final importer = NoteImporter(db: a.db, documents: a.notes, actions: a.actions, tags: DriftTagsRepository(a.db, outbox: a.rec), folders: DriftFoldersRepository(a.db, now: () => DateTime.utc(2026, 12, 26), actorId: () => u, outbox: a.rec), calendar: DriftCalendarRepository(a.db, outbox: a.rec, timeZone: () => 'UTC'), tasks: DriftTasksRepository(a.db, outbox: a.rec, timeZone: () => 'UTC'), templates: DriftTemplatesRepository(a.db, outbox: a.rec), eventNotes: DriftEventNotesRepository(a.db, outbox: a.rec), newId: () => 'b${n++}');
    final result = await importer.run(parseNoteImport('du-lieu.json', Uint8List.fromList(utf8.encode(json))));

    Future<void> send() async {
      final r = await a.sync();
      expect((r.rejected, r.failed, r.stoppedOffline), (0, 0, false), reason: '${r.error}');
      await b.pull.pull();
    }

    await send();
    final y = (await b.db.notes.byId(result.noteIds.single))!;
    expect((y.doc.title, y.colorIndex, y.icon), ('Từ tệp 日本', 3, 'star'));
    expect(y.doc.blocks[0].highlight, 2);
    expect(y.doc.blocks[1].cells.toString(), '[[a, b], [c, d]]');
    final tag = (await b.db.tags.all()).single;
    expect((tag.name, tag.colorIndex, y.tagIds.single), ('gấp', 4, tag.id));

    final folder = (await b.db.folders.all()).single;
    expect((folder.name, folder.colorIndex, y.doc.folderId), ('Khách hàng', 4, folder.id));

    await importer.undo(result);
    await send();
    expect((await b.db.notes.byId(result.noteIds.single))!.isTrashed, isTrue);
    expect(await b.db.tags.all(), isEmpty);
    expect(await b.db.folders.all(), isEmpty);
  }, skip: emulatorSkipReason);

  test('lịch nhập ở máy A sang máy B; hoàn tác thì máy B cũng mất', () async {
    final u = 'cal${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final at = DateTime.utc(2026, 12, 26);
    final json = exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: at, notes: [
      NoteRecord(doc: const NoteDocument(id: 'n', title: 'Tờ họp', blocks: [DocBlock(id: 'k', kind: DocBlockKind.task, text: 'làm')]), updatedAt: at),
    ], events: [
      CalendarEvent.timed(id: 'e', title: 'Họp', startUtc: DateTime.utc(2026, 12, 28, 1), endUtc: DateTime.utc(2026, 12, 28, 2), tz: 'Asia/Tokyo', noteId: 'n', rrule: 'FREQ=WEEKLY', reminders: const [10]),
    ], tasks: [
      DayTask.dated(id: 't', title: 'Việc', dueDate: at, noteId: 'n', blockId: 'k'),
    ], templates: const [
      NoteTemplate(id: 'm', name: 'Mẫu nhập', description: '', icon: 'star', colorIndex: 1, custom: true, blocks: [TemplateBlock(TemplateBlockKind.paragraph, 'x')]),
    ], eventNotes: const [
      EventNoteLink(eventId: 'e', occurrenceStartUtc: null, noteId: 'n'),
    ]));
    var n = 0;
    final importer = NoteImporter(
      db: a.db,
      documents: a.notes,
      actions: a.actions,
      tags: DriftTagsRepository(a.db, outbox: a.rec),
      folders: DriftFoldersRepository(a.db, now: () => at, actorId: () => u, outbox: a.rec),
      calendar: DriftCalendarRepository(a.db, outbox: a.rec, timeZone: () => 'Asia/Ho_Chi_Minh'),
      tasks: DriftTasksRepository(a.db, outbox: a.rec, timeZone: () => 'Asia/Ho_Chi_Minh'),
      templates: DriftTemplatesRepository(a.db, outbox: a.rec),
      eventNotes: DriftEventNotesRepository(a.db, outbox: a.rec),
      newId: () => 'x${u}_${n++}',
    );
    final result = await importer.run(parseNoteImport('du-lieu.json', Uint8List.fromList(utf8.encode(json))));

    Future<void> send() async {
      final r = await a.sync();
      expect((r.rejected, r.failed, r.stoppedOffline), (0, 0, false), reason: '${r.error}');
      await b.pull.pull();
    }

    await send();
    final event = (await b.db.events.all()).single, task = (await b.db.tasks.all()).single;
    expect((event.title, event.rrule, event.tz, event.noteId), ('Họp', 'FREQ=WEEKLY', 'Asia/Tokyo', result.noteIds.single));
    expect((task.noteId, task.blockId.isNotEmpty), (result.noteIds.single, true));
    expect((await b.db.templates.all()).single.name, 'Mẫu nhập');
    expect((await b.db.eventNotes.all()).single.noteId, result.noteIds.single);

    await importer.undo(result);
    await send();
    expect(await b.db.events.all(), isEmpty);
    expect(await b.db.tasks.all(), isEmpty);
    expect(await b.db.templates.all(), isEmpty);
    expect(await b.db.eventNotes.all(), isEmpty);
  }, skip: emulatorSkipReason);

  test('xóa việc ở máy A thì máy B cũng mất (Q295)', () async {
    final u = 'del${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final repo = DriftTasksRepository(a.db, outbox: a.rec, timeZone: () => 'UTC');
    Future<void> send() async {
      final r = await a.sync();
      expect((r.rejected, r.failed, r.stoppedOffline), (0, 0, false), reason: '${r.error}');
      await b.pull.pull();
    }

    await repo.create(DayTask.dated(id: 'v$u', title: 'Xóa tôi', dueDate: DateTime.utc(2026, 12, 26)));
    await send();
    expect((await b.db.tasks.all()).single.title, 'Xóa tôi');
    await repo.remove('v$u');
    await send();
    expect(await b.db.tasks.all(), isEmpty);
  }, skip: emulatorSkipReason);
}

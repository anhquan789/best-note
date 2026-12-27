import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q330: bản xuất của chính app phải nhập lại được, kể cả khi người dùng có rất nhiều ghi chú.
final _now = DateTime.utc(2026, 12, 1);

Future<void> _seed(AppDatabase db, int n) => db.transaction(() async {
      for (var i = 0; i < 3; i++) {
        await db.folders.insert(Folder(id: 'f$i', name: 'Thư mục $i', count: 0, colorIndex: i));
        await db.tags.insert(Tag(id: 't$i', name: 'thẻ$i', count: 0, colorIndex: i));
      }
      for (var i = 0; i < n; i++) {
        await db.notes.insert(NoteRecord(
          doc: NoteDocument(id: 'n$i', title: 'Ghi chú $i', folderId: 'f${i % 3}', blocks: [
            DocBlock(id: 'p$i', kind: DocBlockKind.paragraph, text: 'Nội dung $i 会議の議事録 ' * 5),
            DocBlock(id: 'k$i', kind: DocBlockKind.task, text: 'Việc $i'),
          ]),
          updatedAt: _now,
          tagIds: ['t${i % 3}'],
        ));
      }
      for (var i = 0; i < n ~/ 4; i++) {
        await db.events.upsert(CalendarEvent.timed(id: 'e$i', title: 'Họp $i', startUtc: DateTime.utc(2026, 11, 2, i % 20), endUtc: DateTime.utc(2026, 11, 2, i % 20, 30), tz: 'Asia/Tokyo', noteId: 'n$i'));
        await db.eventNotes.upsert(EventNoteLink(eventId: 'e$i', occurrenceStartUtc: null, noteId: 'n$i'));
        await db.tasks.upsert(DayTask.dated(id: 'v$i', title: 'Việc $i', dueDate: DateTime.utc(2026, 11, 3), noteId: 'n$i', blockId: 'k$i'));
      }
    });

ProviderContainer _container() {
  final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
  addTearDown(c.dispose);
  return c;
}

Future<ImportPreview> _exported(AppDatabase db) async {
  final files = buildArchive(await exportWorkspace(db, workspaceName: 'Nhà', now: _now), include: const ExportInclude(), format: ExportFormat.both);
  return readNoteImport(archiveName('Nhà', _now), zipStore(files));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('xuất 2.000 ghi chú rồi nhập vào máy trống: đủ ghi chú, thư mục, thẻ, sự kiện, việc và liên kết giữa chúng', () async {
    final source = _container().read(appDatabaseProvider);
    await _seed(source, 2000);
    final preview = await _exported(source);
    expect((preview.notes.length, preview.events.length, preview.tasks.length, preview.tooLarge, preview.badItems), (2000, 500, 500, 0, 0));
    final c = _container();
    final steps = <(int, int)>[];
    await c.read(noteImporterProvider).run(preview, onProgress: (done, total) => steps.add((done, total)));
    final db = c.read(appDatabaseProvider);
    final notes = {for (final n in await db.notes.listActive()) n.id: n};
    final folders = {for (final f in await db.folders.all()) f.id: f.name};
    final tags = {for (final t in await db.tags.all()) t.id: t.name};
    expect((notes.length, folders.length, tags.length), (2000, 3, 3));
    final one = notes.values.firstWhere((n) => n.doc.title == 'Ghi chú 7');
    expect(folders[one.doc.folderId], 'Thư mục 1');
    expect([for (final t in one.tagIds) tags[t]], ['thẻ1']);
    final events = await db.events.all(), tasks = await db.tasks.all(), links = await db.eventNotes.all();
    expect((events.length, tasks.length, links.length), (500, 500, 500));
    final e = events.firstWhere((e) => e.title == 'Họp 7');
    expect(e.noteId, one.id);
    expect(links.singleWhere((l) => l.eventId == e.id).noteId, one.id);
    final t = tasks.firstWhere((t) => t.title == 'Việc 7');
    expect((t.noteId, t.blockId), (one.id, one.doc.blocks.last.id));
    // Tiến độ tăng dần và kết thúc đủ.
    expect(steps.first.$1, lessThan(steps.first.$2));
    expect(steps.last.$1, steps.last.$2);
    expect([for (var i = 1; i < steps.length; i++) steps[i].$1 > steps[i - 1].$1], everyElement(isTrue));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('dừng giữa chừng thì không để lại gì; nhập lại được đúng một bản', () async {
    final source = _container().read(appDatabaseProvider);
    await _seed(source, 40);
    final preview = await _exported(source);
    final c = _container();
    final db = c.read(appDatabaseProvider);
    var done = 0;
    await expectLater(c.read(noteImporterProvider).run(preview, onProgress: (d, _) => done = d, isCancelled: () => done >= 20), throwsA(isA<ImportCancelled>()));
    expect(await db.notes.listActive(), isEmpty);
    expect(await db.folders.all(), isEmpty);
    expect(await db.tags.all(), isEmpty);
    expect(await db.events.all(), isEmpty);
    expect((await db.outbox.counts()).pending, 0);
    await c.read(noteImporterProvider).run(preview);
    expect(await db.notes.listActive(), hasLength(40));
  });
}

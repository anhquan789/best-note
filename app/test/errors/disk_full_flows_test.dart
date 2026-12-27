import 'package:best_note/core/error/write_failure.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/db_health.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/write_failure_provider.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/sync/pull_engine_test.dart' show Device, titles;
import '../support/disk_full.dart';
import '../support/leave_harness.dart' show Owner;

/// Q361: các luồng ghi với SQLite hết chỗ thật: câu báo nói hết chỗ, dữ liệu đã lưu còn nguyên, dọn chỗ xong thử lại được ngay.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final vi = lookupAppLocalizations(const Locale('vi'));

  Future<void> flow<T>({required Future<void> Function(dynamic c) load, required Future<void> Function(dynamic c, int i) write, required Future<int> Function(dynamic c) count}) async {
    final c = realContainer();
    addTearDown(c.dispose);
    final db = c.read(appDatabaseProvider);
    await load(c);
    await write(c, -1);
    await fillDisk(db);
    final before = await count(c);
    final failed = await untilFails((i) => write(c, i));
    final dynamic error = failed.error;
    expect(vi.errMsg(error.message as String), vi.dbFailFull, reason: '$error');
    expect(await count(c), before + failed.done, reason: 'đã lưu thì còn nguyên, lần hỏng không để lại nửa vời');
    await freeDisk(db);
    await write(c, 1000);
    expect(await count(c), before + failed.done + 1);
  }

  Future<int> rows(dynamic c, String table) async => ((await (c.read(appDatabaseProvider) as AppDatabase).customSelect('SELECT COUNT(*) FROM $table').get()).single.data.values.single as int);

  test('thư mục', () => flow(
        load: (c) async {
          c.listen(foldersProvider, (_, _) {});
          await c.read(foldersProvider.future);
        },
        write: (c, i) => c.read(foldersProvider.notifier).create('Thư mục số $i', 0),
        count: (c) => rows(c, 'folders'),
      ));

  test('thẻ', () => flow(
        load: (c) async {
          c.listen(tagsProvider, (_, _) {});
          await c.read(tagsProvider.future);
        },
        write: (c, i) async => c.read(tagsProvider.notifier).create('the$i'),
        count: (c) => rows(c, 'tags'),
      ));

  test('việc', () => flow(
        load: (c) async {
          c.listen(tasksProvider, (_, _) {});
          await c.read(tasksProvider.future);
        },
        write: (c, i) async => c.read(tasksProvider.notifier).create('Việc $i ${'x' * 150}', DateTime.utc(2026, 12, 1)),
        count: (c) => rows(c, 'tasks'),
      ));

  test('sự kiện', () => flow(
        load: (c) async {
          c.listen(calendarProvider, (_, _) {});
          await c.read(calendarProvider.future);
        },
        write: (c, i) async => c.read(calendarProvider.notifier).create(CalendarEvent.allDay(id: 'e$i', title: 'Sự kiện $i ${'x' * 80}', startDate: DateTime.utc(2026, 12, 1))),
        count: (c) => rows(c, 'events'),
      ));

  test('mẫu', () => flow(
        load: (c) async {
          c.listen(templatesProvider, (_, _) {});
          await c.read(templatesProvider.future);
        },
        write: (c, i) async => c.read(templatesProvider.notifier).create('Mẫu $i', [TemplateBlock(TemplateBlockKind.values.first, 'x' * 200)]),
        count: (c) => rows(c, 'templates'),
      ));

  for (final isNew in [true, false]) {
    test('${isNew ? 'tạo' : 'sửa'} ghi chú: chữ còn trên màn soạn, báo hết chỗ đúng một lần, dọn chỗ rồi bấm lưu lại là được', () async {
      final c = realContainer();
      addTearDown(c.dispose);
      final db = c.read(appDatabaseProvider);
      var id = '';
      if (!isNew) id = (await c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: 'n1', title: 'cũ', folderId: '', revision: 0, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'cũ')]))).id;
      final ed = editorProvider(EditorArgs(noteId: id));
      c.listen(ed, (_, _) {});
      await c.read(ed.future);
      await fillDisk(db);
      final long = 'chữ ' * 20000;
      c.read(ed.notifier).setText(c.read(ed).requireValue.doc.blocks.first.id, long);
      await c.read(ed.notifier).flush();
      await c.read(ed.notifier).flush();
      expect(c.read(ed).requireValue.save, SaveStatus.failed);
      expect(c.read(ed).requireValue.doc.blocks.first.text, long);
      expect(c.read(writeFailureProvider).count, 1);
      expect(writeFailureText(vi, c.read(writeFailureProvider).error!), vi.dbFailFull);
      if (!isNew) expect((await c.read(noteDocumentsRepositoryProvider).load(id)).blocks.first.text, 'cũ');
      await freeDisk(db);
      await c.read(ed.notifier).retrySave();
      expect(c.read(ed).requireValue.save, isNot(SaveStatus.failed));
      expect((await c.read(noteDocumentsRepositoryProvider).load(c.read(ed).requireValue.doc.id)).blocks.first.text, long);
    });
  }

  test('đính kèm: không thêm nửa vời, lỗi nhận ra là hết chỗ', () async {
    final c = realContainer();
    addTearDown(c.dispose);
    final db = c.read(appDatabaseProvider);
    await c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: 'n1', title: 't', folderId: '', revision: 0, blocks: []));
    final list = attachmentsProvider((await c.read(appDatabaseProvider).customSelect('SELECT id FROM notes').get()).single.read<String>('id'));
    c.listen(list, (_, _) {});
    await c.read(list.future);
    await fillDisk(db);
    final failed = await untilFails((i) => c.read(list.notifier).add(name: 'anh$i-${'x' * 60}.png', sizeBytes: 10));
    expect(isDiskFull(failed.error), isTrue, reason: '${failed.error}');
    expect(c.read(list).requireValue, hasLength(failed.done));
    await freeDisk(db);
    await c.read(list.notifier).add(name: 'sau.png', sizeBytes: 10);
    expect(c.read(list).requireValue, hasLength(failed.done + 1));
  });

  test('chuyển dữ liệu: hết chỗ thì dừng và nói ra, không coi bản ghi là hỏng; dọn chỗ chạy lại thì đủ', () async {
    final t0 = DateTime.utc(2026, 5, 1, 9);
    final source = AppDatabase(NativeDatabase.memory());
    final target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(source.close);
    addTearDown(target.close);
    for (var i = 0; i < 5; i++) {
      await source.notes.insert(NoteRecord(doc: NoteDocument(id: 'n$i', title: 'T', folderId: '', revision: 1, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'x' * 50000)]), updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: 'local', tagIds: const []));
    }
    var op = 0;
    final m = LocalDataMigrator(source: source, target: target, uid: 'u1', outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'op${++op}'), isLocked: (_) => false, store: InMemoryLocalMigrationStore(), batchSize: 10, pauseWhen: () async => false, now: () => t0);
    await target.customSelect('SELECT 1').get();
    await fillDisk(target);
    await expectLater(m.run(), throwsA(predicate((Object e) => isDiskFull(e))));
    await freeDisk(target);
    final report = await m.run();
    expect(report.broken, isEmpty);
    expect((await target.customSelect('SELECT COUNT(*) AS n FROM notes').get()).single.read<int>('n'), 5);
  });
  test('kéo đồng bộ: hết chỗ thì lỗi nhận ra được, dọn chỗ kéo lại thì đủ, không mất bản nào', () async {
    final store = InMemoryDocStore();
    final a = Device('a', store), b = Device('b', store);
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    for (var i = 0; i < 5; i++) {
      await a.create('ghi chú $i', text: 'x' * 50000);
    }
    await a.sync();
    await b.db.customSelect('SELECT 1').get();
    await fillDisk(b.db);
    await expectLater(b.pull.pull(), throwsA(predicate((Object e) => isDiskFull(e))));
    await freeDisk(b.db);
    await b.pull.pull();
    expect(await titles(b.db), hasLength(5));
  });

  test('kéo đồng bộ: hết chỗ giữa lô thì cả trang được hoàn lại, không ghi lẻ ngoài giao dịch', () async {
    final store = InMemoryDocStore();
    final a = Device('a', store), b = Device('b', store);
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    for (var i = 0; i < 3; i++) {
      await a.create('nhỏ $i');
    }
    await a.create('lớn', text: 'x' * 200000);
    await a.sync();
    await b.db.customSelect('SELECT 1').get();
    final pages = (await b.db.customSelect('PRAGMA page_count').get()).single.data.values.single as int;
    await b.db.customStatement('PRAGMA max_page_count = ${pages + 12}'); // đủ cho các bản nhỏ, không đủ cho bản lớn
    await expectLater(b.pull.pull(), throwsA(predicate((Object e) => isDiskFull(e))));
    expect(await titles(b.db), isEmpty);
    expect(await b.db.syncCursors.get('notes'), isNull);
    await freeDisk(b.db);
    await b.pull.pull();
    expect(await titles(b.db), hasLength(4));
  });

  test('kéo đồng bộ thử lại bản hoãn: hết chỗ thì vẫn nhớ để thử lại, không bỏ quên', () async {
    final store = InMemoryDocStore();
    final a = Device('a', store), b = Device('b', store);
    addTearDown(a.db.close);
    addTearDown(b.db.close);
    final note = await a.create('lớn', text: 'x' * 200000);
    await a.sync();
    await b.db.syncDeferred.add('notes', note.id);
    await fillDisk(b.db);
    await expectLater(b.pull.pull(), throwsA(predicate((Object e) => isDiskFull(e))));
    expect(await b.db.syncDeferred.all('notes'), [note.id]);
    await freeDisk(b.db);
    await b.pull.pull();
    expect(await titles(b.db), ['lớn']);
  });

  // Sửa/xóa bản đã có ít khi cần thêm trang nên khó ép bằng DB thật: kho ném đúng chữ của SQLite.
  test('sửa, xóa việc và sửa cả chuỗi sự kiện khi hết chỗ cũng nói hết chỗ', () async {
    final c = ProviderContainer(overrides: [
      currentRoleProvider.overrideWith(Owner.new),
      tasksRepositoryProvider.overrideWithValue(_FullTasks()),
      calendarRepositoryProvider.overrideWithValue(_FullCalendar()),
    ]);
    addTearDown(c.dispose);
    c.listen(tasksProvider, (_, _) {});
    c.listen(calendarProvider, (_, _) {});
    final task = (await c.read(tasksProvider.future)).tasks.first;
    Matcher full() => throwsA(predicate((Object e) => vi.errMsg((e as dynamic).message as String) == vi.dbFailFull));
    await expectLater(c.read(tasksProvider.notifier).toggleDone(task.id), full());
    await expectLater(c.read(tasksProvider.notifier).remove(task.id), full());
    await c.read(calendarProvider.future);
    final series = await c.read(calendarProvider.notifier).create(CalendarEvent.allDay(id: 'chuoi', title: 'Họp', startDate: DateTime.utc(2026, 12, 14), rrule: 'FREQ=WEEKLY'));
    await expectLater(c.read(calendarProvider.notifier).deleteScoped(series.id, DateTime.utc(2026, 12, 14), EditScope.all), full());
  });

  test('việc nền hỏng liên tiếp vì hết chỗ chỉ báo một lần cho tới lượt chạy xong', () {
    final once = OncePerStreak();
    final full = Exception('SqliteException(13)');
    expect([once.allow(full), once.allow(full), once.allow(Exception('mạng')), once.allow(full)], [true, false, true, false]);
    once.reset();
    expect(once.allow(full), isTrue);
  });

}

final _fullError = Exception('SqliteException(13): database or disk is full');

class _FullTasks extends FakeTasksRepository {
  @override
  Future<DayTask> update(DayTask task) async => throw _fullError;
  @override
  Future<void> remove(String id) async => throw _fullError;
}

class _FullCalendar extends FakeCalendarRepository {
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) async => throw _fullError;
}

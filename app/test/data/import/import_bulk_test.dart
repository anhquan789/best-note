import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide isNull, isNotNull;

/// Q354: nhập hàng loạt ghi theo lô (không đọc-kiểm rồi ghi từng mục), mà kết quả đồng bộ, tiến độ và dừng giữa chừng vẫn như cũ.
const _n = 450; // hơn hai đợt
final _now = DateTime.utc(2026, 12, 20, 9);

ImportPreview _preview() => ImportPreview(
      notes: [
        for (var i = 0; i < _n; i++)
          ImportNote(sourceId: 's$i', title: 'G $i', blocks: [DocBlock(id: 'k$i', kind: DocBlockKind.task, text: 'x $i')], colorIndex: i % 3, tags: [(name: 't${i % 4}', colorIndex: 1)], folder: (name: 'F${i % 2}', colorIndex: 2)),
      ],
      events: [for (var i = 0; i < _n; i++) CalendarEvent.allDay(id: 'e$i', title: 'S $i', startDate: _now, noteId: 's$i')],
      tasks: [for (var i = 0; i < _n; i++) DayTask.dated(id: 'v$i', title: 'V $i', dueDate: _now, noteId: 's$i', blockId: 'k$i')],
      links: [for (var i = 0; i < _n; i++) EventNoteLink(eventId: 'e$i', occurrenceStartUtc: null, noteId: 's$i')],
    );

/// Đếm câu lệnh gửi riêng lẻ (một lô là một lượt).
class _Count extends QueryInterceptor {
  var n = 0;
  Future<T> _one<T>(Future<T> Function() f) {
    n++;
    return f();
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runSelect(e, s, a));
  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runInsert(e, s, a));
  @override
  Future<int> runUpdate(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runUpdate(e, s, a));
  @override
  Future<int> runDelete(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runDelete(e, s, a));
  @override
  Future<void> runBatched(QueryExecutor e, BatchedStatements s) => _one(() => super.runBatched(e, s));
}

(NoteImporter, AppDatabase, _Count) _setup() {
  final count = _Count();
  final db = AppDatabase(NativeDatabase.memory().interceptWith(count));
  final c = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db), useLocalDataProvider.overrideWithValue(true)]);
  addTearDown(() async {
    c.dispose();
    await db.close();
  });
  return (c.read(noteImporterProvider), db, count);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  test('số lượt gọi DB không tăng theo từng mục; mỗi mục vẫn xếp đúng một thao tác tạo và báo tiến độ', () async {
    final (importer, db, count) = _setup();
    await db.customSelect('SELECT 1').get();
    count.n = 0;
    final steps = <int>[];
    final result = await importer.run(_preview(), onProgress: (d, total) => steps.add(d));
    expect(count.n, lessThan(_n ~/ 2), reason: 'đã gọi ${count.n} lượt cho ${_n * 3} mục');
    expect(steps, [for (var i = 1; i <= _n * 3; i++) i]);
    expect((result.noteIds.length, result.eventIds.length, result.taskIds.length), (_n, _n, _n));
    final ops = await db.outbox.byStatus(OutboxStatus.pending);
    for (final entity in ['note', 'event', 'task', 'event_note']) {
      final of = ops.where((o) => o.entity == entity).toList();
      expect((of.length, of.every((o) => o.kind == OutboxKind.create), {for (final o in of) o.entityId}.length), (_n, true, _n), reason: entity);
    }
  });

  test('gửi lên máy chủ được hết và máy khác kéo về đúng màu, thẻ, thư mục, liên kết', () async {
    final (importer, db, _) = _setup();
    await importer.run(_preview());
    final store = InMemoryDocStore();
    final gateway = FirestoreRemoteGateway(store: store, uid: 'u1');
    await gateway.ensurePersonalWorkspace('Nhà');
    final push = SyncEngine(db: db, gateway: gateway, now: () => _now, jitter: () => 0.5);
    for (var i = 0; i < 200 && (await db.outbox.counts()).pending > 0; i++) {
      final r = await push.syncOnce();
      expect((r.rejected, r.failed, r.conflicts), (0, 0, 0));
    }
    expect((await db.outbox.counts()).pending, 0);
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await PullEngine(db: other, store: store, uid: 'u1').pull();
    Future<List<String>> shape(AppDatabase d) async {
      final folders = {for (final f in await d.folders.all()) f.id: f.name};
      final tags = {for (final t in await d.tags.all()) t.id: t.name};
      final notes = {for (final n in await d.notes.listActive()) n.id: n};
      return [
        for (final n in notes.values) '${n.doc.title}|${n.colorIndex}|${n.icon}|${folders[n.doc.folderId]}|${[for (final t in n.tagIds) tags[t]]}|${n.doc.revision}',
        for (final e in await d.events.all()) '${e.title}|${notes[e.noteId]?.doc.title}|${e.revision}',
        for (final t in await d.tasks.all()) '${t.title}|${notes[t.noteId]?.doc.title}|${t.revision}',
        for (final l in await d.eventNotes.all()) '${notes[l.noteId]?.doc.title}',
      ]..sort();
    }

    expect(await shape(other), await shape(db));
  });

  test('dừng ở đợt sau thì không còn gì, kể cả thao tác chờ', () async {
    final (importer, db, _) = _setup();
    var done = 0;
    await expectLater(importer.run(_preview(), onProgress: (d, _) => done = d, isCancelled: () => done >= _n + 250), throwsA(isA<ImportCancelled>()));
    expect(done, greaterThanOrEqualTo(_n + 250));
    expect(await db.notes.listActive(), isEmpty);
    expect(await db.events.all(), isEmpty);
    expect((await db.outbox.counts()).pending, 0);
  });
}

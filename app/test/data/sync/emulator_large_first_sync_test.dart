@Tags(['emulator'])
library;

import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q294: đồng bộ lần đầu sau khi nhập 500 ghi chú (mức tối đa của một lần nhập), mạng đứt giữa chừng, rồi máy thứ hai tải về.
/// Đếm lần ghi Firestore để lộ việc gửi thừa; không dùng ngưỡng thời gian.
const _notes = 500, _tags = 6, _folders = 5;

/// Kho Emulator đếm lần ghi và giả đứt mạng ở giao dịch thứ N: trước khi gửi, hoặc sau khi máy chủ đã nhận (mất phản hồi).
class _Store extends EmulatorDocStore {
  _Store({super.asUid});
  var writes = 0, transactions = 0;
  final cutBefore = <int>{}, loseReply = <int>{};

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    final n = ++transactions;
    if (cutBefore.contains(n)) throw const DocUnavailable();
    final out = await super.runTransaction((txn) => body(_Txn(txn, this)));
    if (loseReply.contains(n)) throw const DocUnavailable();
    return out;
  }

  @override
  Future<void> commit(List<DocWrite> list) async {
    await super.commit(list);
    writes += list.length;
  }
}

class _Txn implements DocTxn {
  _Txn(this.inner, this.store);
  final DocTxn inner;
  final _Store store;

  @override
  Future<Map<String, Object?>?> get(String path) => inner.get(path);
  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) {
    store.writes++;
    inner.set(path, data, merge: merge);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('500 ghi chú có thẻ, màu, thư mục: đứt mạng hai lần, gửi tiếp không trùng không sót, máy B nhận đủ', () async {
    final u = 'big${DateTime.now().microsecondsSinceEpoch}';
    final store = _Store(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final at = DateTime.utc(2026, 12, 26);
    var id = 0;
    final importer = NoteImporter(
      db: a.db,
      documents: a.notes,
      actions: a.actions,
      tags: DriftTagsRepository(a.db, outbox: a.rec),
      folders: DriftFoldersRepository(a.db, now: () => at, actorId: () => u, newId: () => 'fo${id++}', outbox: a.rec),
      calendar: DriftCalendarRepository(a.db, outbox: a.rec, timeZone: () => 'UTC'),
      tasks: DriftTasksRepository(a.db, outbox: a.rec, timeZone: () => 'UTC'),
      templates: DriftTemplatesRepository(a.db, outbox: a.rec),
      eventNotes: DriftEventNotesRepository(a.db, outbox: a.rec),
      newId: () => 'b${id++}',
    );
    final result = await importer.run(ImportPreview(notes: [
      for (var i = 0; i < _notes; i++)
        ImportNote(
          title: 'Ghi chú $i 日本',
          colorIndex: i % 5,
          icon: i.isEven ? 'star' : '',
          tags: [(name: 'thẻ ${i % _tags}', colorIndex: i % 4), (name: 'chung', colorIndex: 1)],
          folder: (name: 'Thư mục ${i % _folders}', colorIndex: i % 3),
          blocks: [
            DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Nội dung của ghi chú $i', highlight: i % 3),
            DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Việc $i', done: i % 7 == 0),
          ],
        ),
    ]));

    final queued = await a.db.outbox.counts();
    final byEntity = <String, int>{};
    for (final row in await a.db.select(a.db.outboxRows).get()) {
      byEntity[row.entity] = (byEntity[row.entity] ?? 0) + 1;
    }
    expect(byEntity, {'note': _notes, 'tag': _tags + 1, 'folder': _folders}, reason: 'tạo + màu + thẻ gộp thành một thao tác mỗi ghi chú');
    expect(queued.pending, _notes + _tags + 1 + _folders);

    var clock = DateTime.utc(2026, 12, 26, 9);
    final engine = SyncEngine(db: a.db, gateway: a.gateway, now: () => clock, jitter: () => 0.5);
    store.writes = 0;
    store.transactions = 0;
    store.cutBefore.add(150);
    store.loseReply.add(320);
    final watch = Stopwatch()..start();
    var stops = 0;
    for (var round = 0; round < 5; round++) {
      final r = await engine.syncOnce();
      expect((r.rejected, r.conflicts), (0, 0), reason: '${r.error}');
      if (!r.stoppedOffline) break;
      stops++;
      clock = clock.add(const Duration(minutes: 20)); // qua thời gian chờ thử lại
    }
    final push = watch.elapsed;
    expect(stops, 2);
    final left = await a.db.outbox.counts();
    expect((left.pending, left.rejected, left.conflict), (0, 0, 0));

    watch
      ..reset()
      ..start();
    final pulled = await b.pull.pull();
    final pull = watch.elapsed;
    expect(pulled.skipped, 0);

    final onA = {for (final n in await a.db.notes.listActive()) n.id: n};
    final onB = {for (final n in await b.db.notes.listActive()) n.id: n};
    expect(onB.keys.toSet(), result.noteIds.toSet());
    expect(onB.length, _notes);
    for (final x in onA.values) {
      final y = onB[x.id]!;
      expect(
        (y.doc.title, y.doc.folderId, y.colorIndex, y.icon, ([...y.tagIds]..sort()).join(','), y.doc.revision, [for (final k in y.doc.blocks) '${k.kind.name}|${k.text}|${k.done}|${k.highlight}'].join(';')),
        (x.doc.title, x.doc.folderId, x.colorIndex, x.icon, ([...x.tagIds]..sort()).join(','), x.doc.revision, [for (final k in x.doc.blocks) '${k.kind.name}|${k.text}|${k.done}|${k.highlight}'].join(';')),
      );
    }
    expect((await b.db.tags.all()).length, _tags + 1);
    expect((await b.db.folders.all()).length, _folders);
    // Một lần ghi cho mỗi thao tác, kể cả sau khi mất phản hồi: không gửi thừa, không ghi đè lần hai.
    expect(store.writes, queued.pending);
    // ignore: avoid_print
    print('Q294 ops=${queued.pending} writes=${store.writes} transactions=${store.transactions} push=${push.inMilliseconds}ms pull=${pull.inMilliseconds}ms');
  }, skip: emulatorSkipReason, timeout: const Timeout(Duration(minutes: 8)));
}

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _CountingStore extends InMemoryDocStore {
  int reads = 0;
  @override
  Future<Map<String, Object?>?> get(String path) {
    reads++;
    return super.get(path);
  }
}

/// Bài ngẫu nhiên, hạt giống 81283: gắn ghi chú vào sự kiện khi chưa biết máy khác đã xóa hẳn ghi chú đó. Liên kết chết không được ở lại máy nào,
/// và máy khác không được chờ nó mãi (mỗi lượt đồng bộ đọc lại máy chủ một lần).
void main() {
  late _CountingStore store;
  var seq = 0;

  Future<void> put(String path, Map<String, Object?> data) => store.commit([DocWrite.set('workspaces/p_u1/$path', {...data, 'updatedAt': serverTimestamp})]);
  Map<String, Object?> note(String title) => {'title': title, 'revision': 1, 'purged': false, 'blocks': <Object?>[]};

  setUp(() async {
    store = _CountingStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
    await put('events/e', {'title': 'Họp', 'allDay': true, 'startDate': '2026-03-02', 'endDate': '2026-03-02', 'revision': 1, 'purged': false});
    await put('notes/a', note('A'));
    await put('notes/b', note('B'));
  });

  ({AppDatabase db, Future<void> Function(String noteId) link, Future<void> Function() push, Future<void> Function() pull}) device() {
    final db = memoryDb();
    final rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    return (
      db: db,
      link: (n) => DriftEventNotesRepository(db, outbox: rec).link(EventNoteLink(eventId: 'e', occurrenceStartUtc: null, noteId: n)),
      push: () async => SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce(),
      pull: () async => PullEngine(db: db, store: store, uid: 'u1').pull(),
    );
  }

  Future<List<String>> links(AppDatabase db) async => [for (final l in await db.eventNotes.all()) l.noteId];
  Future<void> purge(String path) => put(path, {'title': '', 'revision': 2, 'purged': true});

  for (final (name, path) in [('ghi chú', 'notes/b'), ('sự kiện', 'events/e')]) {
    test('gắn khi chưa biết $name đã bị xóa hẳn: không máy nào giữ liên kết chết, không chờ mãi', () async {
      final one = device(), two = device();
      await put('eventNotes/${encodeEventNoteDocId('e|series')}', {'eventId': 'e', 'occurrenceUtc': null, 'noteId': 'a', 'purged': false});
      await one.pull();
      await two.pull();
      expect(await links(one.db), ['a']);

      await two.link('b');
      await purge(path);
      for (var i = 0; i < 3; i++) {
        for (final d in [two, one]) {
          await d.push();
          await d.pull();
        }
      }
      for (final db in [one.db, two.db]) {
        expect(await links(db), isEmpty);
        expect(await db.syncDeferred.all('eventNotes'), isEmpty);
        expect((await db.outbox.counts()).total, 0);
      }
      store.reads = 0;
      await one.pull();
      await two.pull();
      expect(store.reads, 0, reason: 'không đọc lại liên kết chết ở mỗi lượt đồng bộ');
    });
  }

  test('liên kết tới trước ghi chú: vẫn chờ rồi gắn, không bị coi là đã xóa', () async {
    final one = device();
    await put('eventNotes/${encodeEventNoteDocId('e|series')}', {'eventId': 'e', 'occurrenceUtc': null, 'noteId': 'muon', 'purged': false});
    await one.pull();
    await one.pull();
    expect(await links(one.db), isEmpty);
    await put('notes/muon', note('Muộn'));
    await one.pull();
    await one.pull();
    expect(await links(one.db), ['muon']);
  });
}

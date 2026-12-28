import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q377: ghi chú đã xóa hẳn về lại thùng rác vì máy khác vừa sửa. Máy đã xóa không còn bản nào, nên phải nhận nguyên tiêu đề của máy chủ,
/// không phải tiêu đề rỗng dựng từ thao tác "vào thùng rác".
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftNoteDocumentsRepository notes, OutboxRecorder Function() rec, Future<void> Function() sync}) device() {
    final db = memoryDb();
    String id() => 'x${seq++}';
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: id);
    return (
      db: db,
      notes: DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec()),
      rec: rec,
      sync: () async {
        final resolver = ConflictResolver(db, recorder: rec(), now: () => t0);
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5, autoMerge: resolver.tryAutoMerge).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  test('ghi chú về lại thùng rác giữ tiêu đề và đủ chữ ở cả máy đã xóa', () async {
    final one = device(), two = device();
    final id = (await one.notes.create(const NoteDocument(id: '', title: 'Họp nhóm', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'gốc')]))).id;
    await one.sync();
    await two.sync();
    final doc = await two.notes.load(id);
    await two.notes.save(doc.copyWith(blocks: [...doc.blocks, const DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'máy kia')]));
    await two.sync();

    await DriftNoteActionsRepository(one.db, newId: () => 'k${seq++}', now: () => t0, actorId: () => 'u1', outbox: one.rec()).trash(id);
    await DriftTrashRepository(one.db, now: () => t0, actorId: () => 'u1', outbox: one.rec()).purge(id);
    await one.sync();
    await one.sync();

    final note = (await one.db.notes.byId(id))!;
    expect([note.doc.title, note.isTrashed, [for (final b in note.doc.blocks) b.text]], ['Họp nhóm', true, ['gốc', 'máy kia']]);
  });

  test('tôi vừa sửa chữ rồi xóa hẳn, máy kia cũng vừa sửa: về lại thùng rác còn tiêu đề và chữ của cả hai', () async {
    final one = device(), two = device();
    final id = (await one.notes.create(const NoteDocument(id: '', title: 'Họp nhóm', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'gốc')]))).id;
    await one.sync();
    await two.sync();
    final theirs = await two.notes.load(id);
    await two.notes.save(theirs.copyWith(blocks: [...theirs.blocks, const DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'máy kia')]));
    await two.sync();

    final mine = await one.notes.load(id);
    await one.notes.save(mine.copyWith(blocks: [const DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: 'của tôi'), ...mine.blocks]));
    await DriftNoteActionsRepository(one.db, newId: () => 'k${seq++}', now: () => t0, actorId: () => 'u1', outbox: one.rec()).trash(id);
    await DriftTrashRepository(one.db, now: () => t0, actorId: () => 'u1', outbox: one.rec()).purge(id);
    for (final d in [one, one, two]) {
      await d.sync();
    }

    for (final d in [one, two]) {
      final note = (await d.db.notes.byId(id))!;
      expect([note.doc.title, note.isTrashed, {for (final b in note.doc.blocks) b.text}], ['Họp nhóm', true, {'của tôi', 'gốc', 'máy kia'}]);
    }
    for (final s in OutboxStatus.values) {
      expect((await one.db.outbox.byStatus(s)).where((o) => o.entity == 'note'), isEmpty, reason: '$s');
    }
  });
}

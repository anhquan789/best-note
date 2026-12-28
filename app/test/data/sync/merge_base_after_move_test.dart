import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q370: chuyển thư mục rồi sửa chữ khi chưa gửi (gộp vào thao tác không có bản gốc), sau đó sửa tiếp khi đã xung đột. Bản gốc của lần sửa
/// SAU đã chứa chữ của lần trước; lấy nó làm bản gốc chung thì chữ ấy bị coi là "máy kia đã xóa" và mất.
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftNoteDocumentsRepository notes, DriftNoteActionsRepository actions, ConflictResolver resolver, Future<void> Function() send, Future<void> Function() pull}) device() {
    final db = memoryDb();
    String id() => 'x${seq++}';
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: id);
    final resolver = ConflictResolver(db, recorder: rec(), now: () => t0);
    return (
      db: db,
      notes: DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec()),
      actions: DriftNoteActionsRepository(db, newId: id, now: () => t0, actorId: () => 'u1', outbox: rec()),
      resolver: resolver,
      send: () async {
        await db.outbox.clearBackoff();
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5, autoMerge: resolver.tryAutoMerge).syncOnce();
      },
      pull: () async => PullEngine(db: db, store: store, uid: 'u1').pull(),
    );
  }

  DocBlock block(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

  for (final manual in [true, false]) {
    test('chữ gõ sau khi chuyển thư mục không mất khi ${manual ? 'gỡ xung đột' : 'tự gộp'}', () async {
      final one = device(), two = device();
      final id = (await one.notes.create(NoteDocument(id: '', title: 'G', blocks: [block('a', 'gốc')]))).id;
      await one.send();
      await two.pull();

      Future<void> add(({AppDatabase db, DriftNoteDocumentsRepository notes, DriftNoteActionsRepository actions, ConflictResolver resolver, Future<void> Function() send, Future<void> Function() pull}) d, String blockId, String text) async {
        final doc = await d.notes.load(id);
        await d.notes.save(doc.copyWith(blocks: [...doc.blocks, block(blockId, text)]));
      }

      await two.actions.moveToFolder(id, '');
      await add(two, 'mine', 'của tôi');
      await add(one, 'theirs', 'của họ');
      await one.send();

      // Tự gộp: sửa tiêu đề trước khi gửi (thao tác mới xếp sau bản đã gửi hỏng). Gỡ tay: gửi ra xung đột rồi mới sửa.
      if (!manual) await two.db.outbox.markSending([for (final o in await two.db.outbox.byStatus(OutboxStatus.pending)) o.opId]);
      if (manual) await two.send();
      final doc = await two.notes.load(id);
      await two.notes.save(doc.copyWith(title: 'Tiêu đề mới'));
      if (!manual) await two.send();
      for (final o in await two.db.outbox.byStatus(OutboxStatus.conflict)) {
        await two.resolver.resolve(o.opId);
      }
      await two.send();

      final server = (await store.get('workspaces/p_u1/notes/$id'))!;
      expect([for (final b in server['blocks']! as List) (b as Map)['text']], containsAll(['gốc', 'của tôi', 'của họ']));
      expect([for (final b in (await two.notes.load(id)).blocks) b.text], containsAll(['gốc', 'của tôi', 'của họ']));
    });
  }

  for (final again in [false, true]) {
    test('chuyển thư mục rồi gõ chữ, máy kia sửa khối khác${again ? ', rồi sửa tiếp sau lượt gửi hỏng' : ''}: tự gộp, giữ cả thư mục lẫn chữ', () async {
      final one = device(), two = device();
      final folder = await DriftFoldersRepository(one.db, now: () => t0, actorId: () => 'u1', newId: () => 'f1', outbox: OutboxRecorder(one.db, now: () => t0, newOpId: () => 'x${seq++}')).create('Nhà', 1);
      final id = (await one.notes.create(NoteDocument(id: '', title: 'G', blocks: [block('a', 'gốc')]))).id;
      await one.send();
      await two.pull();
      await two.actions.moveToFolder(id, folder.id);
      final mine = await two.notes.load(id);
      await two.notes.save(mine.copyWith(blocks: [...mine.blocks, block('mine', 'của tôi')]));
      final theirs = await one.notes.load(id);
      await one.notes.save(theirs.copyWith(blocks: [...theirs.blocks, block('theirs', 'của họ')]));
      await one.send();
      if (again) {
        await two.db.outbox.markSending([for (final o in await two.db.outbox.byStatus(OutboxStatus.pending)) o.opId]);
        await two.notes.save((await two.notes.load(id)).copyWith(title: 'Tiêu đề mới'));
      }
      await two.send();
      expect((await two.db.outbox.counts()).conflict, 0, reason: 'hai bên sửa hai khối khác nhau');
      final server = (await store.get('workspaces/p_u1/notes/$id'))!;
      expect([for (final b in server['blocks']! as List) (b as Map)['text']], unorderedEquals(['gốc', 'của tôi', 'của họ']));
      expect(server['folderId'], folder.id);
      expect((await two.notes.load(id)).folderId, folder.id);
    });
  }

  test('chuyển thư mục rồi gõ chữ, phải gỡ xung đột bằng tay: vẫn ở thư mục đã chuyển', () async {
    final one = device(), two = device();
    final folder = await DriftFoldersRepository(one.db, now: () => t0, actorId: () => 'u1', newId: () => 'f1', outbox: OutboxRecorder(one.db, now: () => t0, newOpId: () => 'x${seq++}')).create('Nhà', 1);
    final id = (await one.notes.create(NoteDocument(id: '', title: 'G', blocks: [block('a', 'gốc')]))).id;
    await one.send();
    await two.pull();
    await two.actions.moveToFolder(id, folder.id);
    await two.notes.save((await two.notes.load(id)).copyWith(blocks: [block('a', 'tôi sửa')]));
    await one.notes.save((await one.notes.load(id)).copyWith(blocks: [block('a', 'họ sửa')]));
    await one.send();
    await two.send();
    final op = (await two.db.outbox.byStatus(OutboxStatus.conflict)).single;
    await two.resolver.keepMine(op.opId);
    await two.send();
    final server = (await store.get('workspaces/p_u1/notes/$id'))!;
    expect([(server['blocks']! as List).single['text'], server['folderId']], ['tôi sửa', folder.id]);
  });
}

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q370: ghi chú tới máy TRƯỚC thẻ hay thư mục của nó (gỡ xung đột lúc đẩy, hoặc máy khác vừa tạo thẻ giữa lượt kéo). Khi thẻ, thư mục về
/// thì ghi chú phải có lại chúng, không được kẹt ở "cùng revision nên bỏ qua".
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftNoteDocumentsRepository notes, DriftNoteActionsRepository actions, DriftFoldersRepository folders, DriftTagsRepository tags, Future<void> Function() sync}) device() {
    final db = memoryDb();
    String id() => 'x${seq++}';
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: id);
    return (
      db: db,
      notes: DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec()),
      actions: DriftNoteActionsRepository(db, newId: id, now: () => t0, actorId: () => 'u1', outbox: rec()),
      folders: DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec()),
      tags: DriftTagsRepository(db, newId: id, outbox: rec()),
      sync: () async {
        final resolver = ConflictResolver(db, recorder: rec(), now: () => t0);
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5, autoMerge: resolver.tryAutoMerge).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  Future<NoteRecord> note(AppDatabase db, String id) async => (await db.notes.byId(id))!;

  /// Hai máy cùng có một ghi chú; máy một gắn thẻ, chuyển thư mục, đổi màu rồi đồng bộ. Máy hai chưa kéo gì thêm.
  Future<({String id, String tag, String folder, AppDatabase db, DriftNoteActionsRepository actions, Future<void> Function() sync})> diverge() async {
    final one = device(), two = device();
    final id = (await one.notes.create(NoteDocument(id: '', title: 'G', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'một')]))).id;
    await one.sync();
    await two.sync();
    final tag = (await one.tags.create('việc', 1)).id, folder = (await one.folders.create('Nhà', 1)).id;
    await one.actions.setTags(id, [tag]);
    await one.actions.moveToFolder(id, folder);
    await one.actions.setStyle(id, colorIndex: 3, icon: '');
    await one.sync();
    return (id: id, tag: tag, folder: folder, db: two.db, actions: two.actions, sync: two.sync);
  }

  test('tự gộp còn phải gửi: thẻ và thư mục của máy kia không mất', () async {
    final s = await diverge();
    await s.actions.setStyle(s.id, colorIndex: 5, icon: '');
    await s.sync();
    await s.sync();
    final n = await note(s.db, s.id);
    expect([n.tagIds, n.doc.folderId, n.colorIndex], [[s.tag], s.folder, 5]);
  });

  test('tự gộp không còn gì để gửi: thẻ và thư mục của máy kia không mất', () async {
    final s = await diverge();
    await s.actions.setStyle(s.id, colorIndex: 3, icon: '');
    await s.sync();
    await s.sync();
    final n = await note(s.db, s.id);
    expect([n.tagIds, n.doc.folderId], [[s.tag], s.folder]);
  });

  for (final existing in [false, true]) {
    test('kéo ghi chú ${existing ? 'đã có' : 'mới'} trước thẻ và thư mục: lượt sau gắn lại', () async {
      final d = device();
      Future<void> put(String path, Map<String, Object?> data) => store.commit([DocWrite.set('workspaces/p_u1/$path', {...data, 'updatedAt': serverTimestamp}, merge: false)]);
      Map<String, Object?> doc(int rev, {List<String> tags = const [], String folder = ''}) => {'title': 'G', 'revision': rev, 'blocks': <Object?>[], 'tagIds': tags, 'folderId': folder};
      if (existing) {
        await put('notes/n', doc(1));
        await d.sync();
      }
      await put('notes/n', doc(2, tags: ['t'], folder: 'f'));
      await d.sync();
      await put('tags/t', {'name': 'việc', 'colorIndex': 1});
      await put('folders/f', {'name': 'Nhà', 'colorIndex': 1, 'order': 0});
      await d.sync();
      final n = await note(d.db, 'n');
      expect([n.tagIds, n.doc.folderId], [['t'], 'f']);
    });
  }

  Future<void> put(String path, Map<String, Object?> data) => store.commit([DocWrite.set('workspaces/p_u1/$path', {...data, 'updatedAt': serverTimestamp}, merge: false)]);
  Map<String, Object?> doc(int rev, {List<String> tags = const [], String folder = ''}) =>
      {'title': 'G', 'revision': rev, 'blocks': [{'id': 'b', 'kind': 'paragraph', 'text': 'một'}], 'tagIds': tags, 'folderId': folder};

  test('sửa chữ khi thư mục chưa về máy: không đưa ghi chú ra khỏi thư mục trên máy chủ', () async {
    final d = device();
    await put('notes/n', doc(2, tags: ['t'], folder: 'f'));
    await d.sync();
    await put('tags/t', {'name': 'việc', 'colorIndex': 1});
    await put('folders/f', {'name': 'Nhà', 'colorIndex': 1, 'order': 0});
    final cur = await d.notes.load('n');
    await d.notes.save(cur.copyWith(title: 'Mới'));
    await d.sync(); // gửi trước, kéo sau
    await d.sync();
    final server = (await store.get('workspaces/p_u1/notes/n'))!;
    expect([server['title'], server['folderId'], server['tagIds']], ['Mới', 'f', ['t']]);
    final n = await note(d.db, 'n');
    expect([n.doc.title, n.doc.folderId, n.tagIds], ['Mới', 'f', ['t']]);
  });

  test('lượt tải lại gặp bản mới hơn có thêm thẻ chưa về: vẫn nhớ để tải tiếp', () async {
    final d = device();
    await put('notes/n', doc(2, tags: ['t']));
    await d.sync();
    await put('tags/t', {'name': 'việc', 'colorIndex': 1});
    await put('notes/n', doc(3, tags: ['t', 't2']));
    await d.sync();
    await put('tags/t2', {'name': 'gấp', 'colorIndex': 2});
    await d.sync();
    expect((await note(d.db, 'n')).tagIds, unorderedEquals(['t', 't2']));
  });

  test('thẻ đã xóa thật mà máy vừa thấy dấu xóa: không tải lại từng ghi chú', () async {
    final d = device();
    await put('tags/t', {'purged': true});
    await put('notes/n', doc(2, tags: ['t']));
    await d.sync();
    expect(await d.db.syncDeferred.all(SyncDeferredDao.noteRefs), isEmpty);
  });
}

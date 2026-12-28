import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q380: thư mục và mẫu chỉ gửi trường người dùng đã đổi; sửa một thư mục máy khác đã xóa không làm nó sống lại.
void main() {
  late InMemoryDocStore store;
  var seq = 0;

  setUp(() async {
    store = InMemoryDocStore();
    await FirestoreRemoteGateway(store: store, uid: 'u1').ensurePersonalWorkspace('Nhà');
  });

  ({AppDatabase db, DriftFoldersRepository folders, DriftTemplatesRepository templates, DriftNoteActionsRepository actions, DriftNoteDocumentsRepository notes, Future<void> Function() sync}) device() {
    final db = memoryDb();
    String id() => 'x${seq++}';
    OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: id);
    return (
      db: db,
      folders: DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec()),
      templates: DriftTemplatesRepository(db, newId: id, outbox: rec()),
      actions: DriftNoteActionsRepository(db, newId: id, now: () => t0, actorId: () => 'u1', outbox: rec()),
      notes: DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: id, outbox: rec()),
      sync: () async {
        await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
        await PullEngine(db: db, store: store, uid: 'u1').pull();
      },
    );
  }

  Future<Map<String, Object?>> server(String path) async => (await store.get('workspaces/p_u1/$path'))!;

  /// Hai máy cùng có thư mục "Việc" màu 1.
  Future<({String id, dynamic one, dynamic two})> shared() async {
    final one = device(), two = device();
    final id = (await one.folders.create('Việc', 1)).id;
    await one.sync();
    await two.sync();
    return (id: id, one: one, two: two);
  }

  test('đổi tên không đè màu máy khác vừa đổi, và ngược lại', () async {
    final s = await shared();
    await s.one.folders.update(s.id, name: 'Việc', colorIndex: 4);
    await s.one.sync();
    await s.two.folders.update(s.id, name: 'Họp', colorIndex: 1);
    await s.two.sync();
    var doc = await server('folders/${s.id}');
    expect([doc['name'], doc['colorIndex']], ['Họp', 4]);

    await s.one.sync();
    await s.one.folders.update(s.id, name: 'Gấp', colorIndex: 4);
    await s.one.sync();
    await s.two.folders.update(s.id, name: 'Họp', colorIndex: 6);
    await s.two.sync();
    doc = await server('folders/${s.id}');
    expect([doc['name'], doc['colorIndex']], ['Gấp', 6]);
  });

  test('lưu thư mục không đổi gì thì không gửi', () async {
    final s = await shared();
    await s.two.folders.update(s.id, name: 'Việc', colorIndex: 1);
    expect((await (s.two.db as AppDatabase).outbox.counts()).pending, 0);
  });

  for (final rename in [true, false]) {
    test('máy khác đã xóa thư mục: ${rename ? 'đổi tên' : 'đổi màu'} ở máy này không làm nó sống lại', () async {
      final s = await shared();
      final note = (await s.one.notes.create(const NoteDocument(id: '', title: 'G', blocks: []))).id as String;
      await s.one.actions.moveToFolder(note, s.id);
      await s.one.sync();
      await s.two.sync();
      await s.one.folders.delete(s.id, notesToTrash: false);
      await s.one.sync();
      await s.two.folders.update(s.id, name: rename ? 'Họp' : 'Việc', colorIndex: rename ? 1 : 5);
      await s.two.sync();
      await s.two.sync();
      await s.one.sync();
      expect((await server('folders/${s.id}'))['purged'], true);
      for (final AppDatabase db in [s.one.db, s.two.db]) {
        expect(await db.folders.all(), isEmpty);
        expect((await db.notes.byId(note))!.doc.folderId, '');
        expect((await db.outbox.counts()).pending, 0);
      }
    });
  }

  test('thao tác cũ mang đủ trường còn trong hàng đợi vẫn gửi được, và không làm sống lại', () async {
    final s = await shared();
    await s.one.folders.delete(s.id, notesToTrash: false);
    await s.one.sync();
    await (s.two.db as AppDatabase).outbox.enqueue(OutboxOp(opId: 'cu', entity: 'folder', entityId: s.id, kind: OutboxKind.update, payload: jsonEncode({'id': s.id, 'name': 'Họp', 'colorIndex': 2}), baseRevision: -1, createdAt: t0));
    await s.two.sync();
    expect((await (s.two.db as AppDatabase).outbox.counts()).total, 0);
    expect((await server('folders/${s.id}'))['purged'], true);
  });

  test('mẫu: đổi mô tả không đè màu máy khác vừa đổi; lưu không đổi gì thì không gửi', () async {
    final one = device(), two = device();
    final t = await one.templates.create('Họp tuần', const []);
    await one.sync();
    await two.sync();
    await one.templates.restyle(t.id, description: t.description, icon: t.icon, colorIndex: 6);
    await one.sync();
    await two.templates.restyle(t.id, description: 'Mới', icon: t.icon, colorIndex: t.colorIndex);
    await two.sync();
    final doc = await server('templates/${t.id}');
    expect([doc['description'], doc['colorIndex']], ['Mới', 6]);

    final now = (await two.db.templates.all()).firstWhere((x) => x.id == t.id);
    await two.templates.restyle(t.id, description: now.description, icon: now.icon, colorIndex: now.colorIndex);
    await two.templates.rename(t.id, now.name);
    expect((await two.db.outbox.counts()).pending, 0);
  });

  test('thao tác không mang tên vẫn hiện được tên thư mục và mẫu', () async {
    final s = await shared();
    await s.two.folders.update(s.id, name: 'Việc', colorIndex: 3);
    final t = await (s.two.templates as DriftTemplatesRepository).create('Họp tuần', const []);
    await s.two.sync();
    await s.two.folders.update(s.id, name: 'Việc', colorIndex: 2);
    await s.two.templates.restyle(t.id, description: 'Mới', icon: t.icon, colorIndex: t.colorIndex);
    final ops = await (s.two.db as AppDatabase).outbox.unsentAll(limit: 10);
    expect([for (final o in ops) o.label], ['Việc', 'Họp tuần']);
  });
}

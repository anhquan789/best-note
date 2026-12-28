import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q377: "giữ nguyên" không phải là đổi. Máy chọn lại đúng thư mục, thẻ, màu đang có (hay chỉ đổi biểu tượng) không được đè thay đổi thật
/// mà máy khác vừa làm.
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

  /// Hai máy cùng có một ghi chú; [change] chạy ở máy một và được gửi trước, rồi [keep] chạy ở máy hai (chưa kéo) và gửi.
  Future<NoteRecord> run(
    Future<void> Function(DriftNoteActionsRepository a, String id, String folder, String tag) change,
    Future<void> Function(DriftNoteActionsRepository a, NoteRecord now) keep,
  ) async {
    final one = device(), two = device();
    final folder = (await one.folders.create('Việc', 1)).id, tag = (await one.tags.create('gấp', 1)).id;
    final id = (await one.notes.create(const NoteDocument(id: '', title: 'G', blocks: []))).id;
    await one.actions.setStyle(id, colorIndex: 1, icon: 'star');
    await one.sync();
    await two.sync();
    await change(one.actions, id, folder, tag);
    await one.sync();
    await keep(two.actions, (await two.db.notes.byId(id))!);
    await two.sync();
    await one.sync();
    final a = (await one.db.notes.byId(id))!, b = (await two.db.notes.byId(id))!;
    expect([b.doc.folderId, b.tagIds, b.colorIndex, b.icon], [a.doc.folderId, a.tagIds, a.colorIndex, a.icon]);
    return a;
  }

  test('chọn lại đúng thư mục đang ở không đưa ghi chú ra khỏi thư mục mới', () async {
    String? folder;
    final n = await run((a, id, f, t) async => a.moveToFolder(id, folder = f), (a, now) => a.moveToFolder(now.doc.id, now.doc.folderId));
    expect(n.doc.folderId, folder);
  });

  test('lưu lại đúng bộ thẻ đang có không gỡ thẻ vừa gắn', () async {
    String? tag;
    final n = await run((a, id, f, t) async => a.setTags(id, [tag = t]), (a, now) => a.setTags(now.doc.id, now.tagIds));
    expect(n.tagIds, [tag]);
  });

  test('chỉ đổi biểu tượng không đè màu máy khác vừa đổi', () async {
    final n = await run((a, id, f, t) => a.setStyle(id, colorIndex: 4, icon: 'star'), (a, now) => a.setStyle(now.doc.id, colorIndex: now.colorIndex, icon: 'flag'));
    expect([n.colorIndex, n.icon], [4, 'flag']);
  });
}

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Kho giả: đụng tới tài liệu `hong` thì ném [error].
class _Store extends InMemoryDocStore {
  Object? error;

  void _check(String path) {
    if (error != null && path.endsWith('/notes/hong')) throw error!;
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => super.runTransaction((txn) => body(_Txn(txn, this)));

  @override
  Future<void> commit(List<DocWrite> writes) async {
    for (final w in writes) {
      _check(w.path);
    }
    return super.commit(writes);
  }
}

class _Txn implements DocTxn {
  _Txn(this.inner, this.store);
  final DocTxn inner;
  final _Store store;
  @override
  Future<Map<String, Object?>?> get(String path) async {
    store._check(path);
    return inner.get(path);
  }

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) => inner.set(path, data, merge: merge);
  @override
  void delete(String path) => inner.delete(path);
}

/// Q313: một thao tác hỏng ở không gian chung không được chặn thay đổi của người khác trong không gian đó.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final t0 = DateTime.utc(2026, 12, 27, 8);
  late _Store store;
  late AppDatabase db;
  late AppDatabase view;

  setUp(() async {
    store = _Store();
    db = memoryDb();
    view = AppDatabase.view(db, 'w1');
    await store.commit([
      DocWrite.set('workspaces/w1', {'name': 'w1', 'ownerUid': 'u2', 'kind': 'shared'}, merge: false),
      DocWrite.set('workspaces/w1/members/u1', {'role': 'editor'}, merge: false),
      DocWrite.set('users/u1/memberships/w1', {'wid': 'w1', 'role': 'editor'}, merge: false),
      DocWrite.set('workspaces/w1/notes/khac', {...documentPayload(const NoteDocument(id: 'khac', title: 'Của người khác', folderId: '', revision: 1, blocks: [])), 'revision': 1, 'purged': false, 'updatedAt': t0, 'updatedBy': 'u2'}, merge: false),
    ]);
    const mine = NoteDocument(id: 'hong', title: 'Của mình', folderId: '', revision: 1, blocks: []);
    await view.notes.insert(NoteRecord(doc: mine, updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: 'u1', tagIds: const []));
    await OutboxRecorder(view, now: () => t0, newOpId: () => 'op1').record(entity: 'note', entityId: 'hong', kind: OutboxKind.create, payload: documentPayload(mine), baseRevision: 0);
  });
  tearDown(() => db.close());

  Future<WorkspaceSyncReport> sync() => WorkspaceSyncHub(base: db, store: store, uid: 'u1', now: () => t0).syncAll();
  Future<List<String>> titles() async => [for (final n in await view.notes.listActive()) n.doc.title]..sort();

  test('lỗi bất ngờ khi đẩy một bản ghi: không gian đó vẫn kéo về, thao tác còn trong hàng đợi, vẫn báo lỗi đáng thử lại', () async {
    store.error = StateError('hỏng');
    final r = await sync();
    expect(await titles(), ['Của mình', 'Của người khác']);
    expect(r.pulled, ['w1']);
    expect(r.synced, isEmpty);
    expect(r.failed.keys, ['w1']);
    expect(r.retryableError, isA<StateError>());
    expect((await view.outbox.counts()).pending, 1);
  });

  test('mất mạng khi đẩy: dừng như cũ, không kéo', () async {
    store.error = const DocUnavailable();
    final r = await sync();
    expect(await titles(), ['Của mình']);
    expect(r.pulled, isEmpty);
    expect(r.failed.keys, ['w1']);
    expect((await view.outbox.counts()).pending, 1);
  });
}

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/db/database_file_name.dart' show encodeUidForKey;
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_coordinator_test.dart' show FakeScheduler;
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

/// Kho giả lỗi được ở đúng một đường dẫn (danh sách `memberships` hay một không gian chung).
class _Store extends InMemoryDocStore {
  String? failOn;
  Object error = const DocUnavailable();

  void _check(String path) {
    if (failOn != null && path.startsWith(failOn!)) throw error;
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    _check(collectionPath);
    return super.list(collectionPath, limit: limit);
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    _check(collectionPath);
    return super.pageByUpdated(collectionPath, after: after, limit: limit);
  }
}

/// Q311: không gian chung tải lỗi tạm thì không được báo "Đã đồng bộ" và phải tự thử lại; dữ liệu khác vẫn tải, dữ liệu máy giữ nguyên.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late _Store store;
  late FakeScheduler sched;
  late FakeFirebaseAuthGateway gw;
  final t0 = DateTime.utc(2026, 5, 1, 9);

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<(ProviderContainer, String)> make() async {
    final who = encodeUidForKey('uid-1');
    SharedPreferences.setMockInitialValues({'pref.syncEnabled.$who': true, 'pref.syncAsked.$who': true});
    final sp = await SharedPreferences.getInstance();
    store = _Store();
    sched = FakeScheduler();
    gw = FakeFirebaseAuthGateway();
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      useLocalDataProvider.overrideWithValue(true),
      firebaseReadyProvider.overrideWithValue(true),
      firebaseAuthGatewayProvider.overrideWithValue(gw),
      bootRoleOverride(debug: false),
      sharedPreferencesProvider.overrideWithValue(sp),
      docStoreProvider.overrideWithValue(store),
      syncSchedulerProvider.overrideWithValue(sched),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
    c.listen(syncBootProvider, (_, _) {});
    c.read(sessionProvider);
    final uid = (await c.read(emailAuthProvider)!.signUpWithEmail('a@example.com', 'secret-1')).id;
    c.read(sessionProvider.notifier).signIn();
    c.read(sessionProvider.notifier).consent();
    return (c, uid);
  }

  Future<void> seedSharedNote(String uid) async {
    await store.commit([
      DocWrite.set('workspaces/w1', {'name': 'w1', 'ownerUid': 'u2', 'plan': 'free', 'kind': 'shared', 'createdAt': t0}, merge: false),
      DocWrite.set('workspaces/w1/members/u2', {'role': 'owner', 'joinedAt': t0}, merge: false),
      DocWrite.set('workspaces/w1/members/$uid', {'role': 'editor', 'joinedAt': t0}, merge: false),
      DocWrite.set('users/u2/memberships/w1', {'wid': 'w1', 'role': 'owner'}, merge: false),
      DocWrite.set('users/$uid/memberships/w1', {'wid': 'w1', 'role': 'editor'}, merge: false),
    ]);
    final b = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u2');
    addTearDown(b.close);
    final view = AppDatabase.view(b, 'w1');
    final doc = NoteDocument(id: 'n1', title: 'Của nhóm', folderId: '', revision: 1, blocks: const []);
    await view.notes.insert(NoteRecord(doc: doc, updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: 'u2', tagIds: const []));
    await OutboxRecorder(view, now: () => t0, newOpId: () => 'opB').record(entity: 'note', entityId: 'n1', kind: OutboxKind.create, payload: documentPayload(doc), baseRevision: 0);
    await WorkspaceSyncHub(base: b, store: store, uid: 'u2', now: () => t0).syncAll();
  }

  Future<List<String>> titles(AppDatabase db) async => [for (final n in await db.notes.listActive()) n.doc.title];

  Future<void> seedPersonal(String uid) async {
    final other = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
    addTearDown(other.close);
    final doc = NoteDocument(id: 'xa', title: 'Từ máy khác', folderId: '', revision: 1, blocks: const []);
    await store.commit([DocWrite.set('workspaces/p_$uid/notes/xa', {...documentPayload(doc), 'revision': 1, 'purged': false, 'updatedAt': t0, 'updatedBy': uid}, merge: false)]);
  }

  Future<(ProviderContainer, String)> seeded() async {
    final (c, uid) = await make();
    await seedSharedNote(uid);
    await seedPersonal(uid);
    return (c, uid);
  }

  Future<SyncStatus> run(ProviderContainer c) async {
    await c.read(syncCoordinatorProvider).syncNow();
    await settle();
    return c.read(syncCoordinatorProvider).status;
  }

  for (final (name, path) in [('danh sách memberships', 'users/'), ('một không gian chung', 'workspaces/w1/')]) {
    test('$name lỗi tạm: không ghi "đã đồng bộ", tự thử lại, phần cá nhân vẫn tải; hết lỗi thì đủ', () async {
      final (c, uid) = await seeded();
      store.failOn = path == 'users/' ? 'users/$uid/' : path;
      final s = await run(c);
      final db = c.read(appDatabaseProvider);
      expect(s.mode, SyncMode.error);
      expect(s.lastSyncedAt, isNull);
      expect(sched.active, [const Duration(seconds: 5)]);
      expect(await titles(db), ['Từ máy khác']);
      store.failOn = null;
      await sched.fire();
      await settle();
      expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.synced);
      expect(await titles(AppDatabase.view(db, 'w1')), ['Của nhóm']);
      expect(sched.active, isEmpty);
    });
  }

  test('lỗi tạm sau khi đã tải: không xóa dữ liệu không gian chung trên máy', () async {
    final (c, uid) = await seeded();
    await run(c);
    final view = AppDatabase.view(c.read(appDatabaseProvider), 'w1');
    for (final path in ['users/$uid/', 'workspaces/w1/']) {
      store.failOn = path;
      await run(c);
      expect(await titles(view), ['Của nhóm'], reason: path);
    }
  });

  test('chỉ lỗi quyền ở một không gian: không thử lại liên tục, phần còn lại vẫn "đã đồng bộ"', () async {
    final (c, _) = await seeded();
    store
      ..failOn = 'workspaces/w1/'
      ..error = const DocPermissionDenied();
    final s = await run(c);
    expect(s.mode, SyncMode.synced);
    expect(sched.active, isEmpty);
    expect(await titles(c.read(appDatabaseProvider)), ['Từ máy khác']);
  });
}

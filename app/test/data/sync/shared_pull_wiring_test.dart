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
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

/// Kho giả ghi lại thứ tự kéo, chen được một việc trước mỗi trang, và làm hỏng một đường dẫn.
class _Store extends InMemoryDocStore {
  String? failOn;
  Object error = const DocUnavailable();
  final pulled = <String>[];
  Future<void> Function(String path)? beforePage;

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
    final wid = collectionPath.split('/')[1];
    if (pulled.isEmpty || pulled.last != wid) pulled.add(wid);
    await beforePage?.call(collectionPath);
    _check(collectionPath);
    return super.pageByUpdated(collectionPath, after: after, limit: limit);
  }
}

/// Q368: phần nối `_pullAll` qua provider thật (không gọi thẳng hub).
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

  /// Đã đồng bộ một lượt (có dữ liệu nhóm trên máy), rồi mở không gian nhóm.
  Future<(ProviderContainer, String, AppDatabase)> openShared() async {
    final (c, uid) = await seeded();
    await run(c);
    c.read(currentWorkspaceIdProvider.notifier).set('w1');
    final base = c.read(baseDatabaseProvider);
    expect(c.read(appDatabaseProvider).workspaceId, 'w1');
    expect(await titles(AppDatabase.view(base, 'w1')), ['Của nhóm']);
    store.pulled.clear();
    return (c, uid, base);
  }

  /// Một thay đổi chưa gửi ở không gian nhóm, ghi thẳng vào hàng đợi.
  Future<void> unsent(AppDatabase base) async {
    final view = AppDatabase.view(base, 'w1');
    await OutboxRecorder(view, now: () => t0, newOpId: () => 'chua-gui').record(entity: 'note', entityId: 'moi', kind: OutboxKind.create, payload: {'id': 'moi', 'title': 'chưa gửi'}, baseRevision: 0);
  }

  Future<void> kick(String uid) => store.commit([DocWrite.delete('workspaces/w1/members/$uid'), DocWrite.delete('users/$uid/memberships/w1')]);

  test('đang mở không gian chung thì nó được kéo trước không gian cá nhân', () async {
    final (c, uid, _) = await openShared();
    await run(c);
    expect(store.pulled.take(2), ['w1', 'p_$uid']);
  });

  test('đang ở không gian cá nhân thì cá nhân được kéo trước', () async {
    final (c, uid) = await seeded();
    await run(c);
    store.pulled.clear();
    await run(c);
    expect(store.pulled.take(2), ['p_$uid', 'w1']);
  });

  for (final midPull in [false, true]) {
    test('kéo cá nhân lỗi mà nơi đang mở vừa bị gỡ ${midPull ? 'giữa lúc kéo' : 'trước lượt'}: vẫn về cá nhân có báo, số chưa gửi được báo, vẫn thử lại', () async {
      final (c, uid, base) = await openShared();
      var kicked = false;
      store.beforePage = (path) async {
        if (path.startsWith('workspaces/p_$uid/')) throw const DocUnavailable();
        if (midPull && !kicked && path == 'workspaces/w1/notes') {
          kicked = true;
          await unsent(base);
          await kick(uid);
          throw const DocPermissionDenied();
        }
      };
      if (!midPull) {
        await unsent(base);
        await kick(uid);
      }
      final s = await run(c);
      await settle();
      expect(await base.knownWorkspaceIds(), isNot(contains('w1')), reason: 'dữ liệu máy của nhóm đã xóa');
      expect(c.read(currentWorkspaceIdProvider), isNot('w1'));
      expect(c.read(workspaceNoticeProvider), isNotNull);
      expect(c.read(lostWorkspaceIdsProvider), contains('w1'));
      expect(c.read(lostUnsentProvider) + c.read(lostUnsentElsewhereProvider), 1, reason: 'một thay đổi chưa gửi đã mất');
      expect(s.mode, SyncMode.error);
      expect(sched.active, isNotEmpty, reason: 'phần cá nhân lỗi thì còn thử lại');
    });
  }
}

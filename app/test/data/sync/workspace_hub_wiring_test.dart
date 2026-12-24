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
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/security/note_lock.dart';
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

/// Q181: bộ điều phối thật gọi hub nhiều không gian trong mỗi lượt đồng bộ: kéo không gian chung về, mất quyền thì xóa dữ liệu máy.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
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
    store = InMemoryDocStore();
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

  test('lượt đồng bộ của bộ điều phối kéo không gian chung về; mất quyền thì xóa dữ liệu máy, p_<uid> nguyên vẹn', () async {
    final (c, uid) = await make();
    await c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'rieng', title: 'Riêng', blocks: const []));
    await seedSharedNote(uid);
    await c.read(syncCoordinatorProvider).syncNow();
    await settle();
    final db = c.read(appDatabaseProvider);
    expect([for (final n in await AppDatabase.view(db, 'w1').notes.listActive()) n.doc.title], ['Của nhóm']);
    expect([for (final n in await db.notes.listActive()) n.doc.title], ['Riêng']);
    await store.commit([DocWrite.delete('workspaces/w1/members/$uid'), DocWrite.delete('users/$uid/memberships/w1')]);
    final tick = c.read(localWriteTickProvider);
    await c.read(syncCoordinatorProvider).syncNow();
    await settle();
    expect(await AppDatabase.view(db, 'w1').notes.listActive(), isEmpty);
    expect([for (final n in await db.notes.listActive()) n.doc.title], ['Riêng']);
    expect(c.read(localWriteTickProvider), greaterThan(tick), reason: 'báo danh sách làm mới sau khi xóa');
  });
}

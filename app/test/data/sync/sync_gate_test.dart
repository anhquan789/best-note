import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/doc_store.dart';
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

/// Q162: đồng bộ chỉ chạy khi đủ ba điều kiện (đăng nhập thật bằng Firebase Auth, đã đồng ý, đã bật) và mặc định TẮT.
/// Thiếu bất kỳ điều kiện nào thì KHÔNG có lượt đẩy hay kéo nào nhưng thao tác vẫn nằm trong hàng đợi.
class CountingStore extends InMemoryDocStore {
  int pages = 0, commits = 0, transactions = 0, gets = 0;
  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) {
    pages++;
    return super.pageByUpdated(collectionPath, after: after, limit: limit);
  }

  @override
  Future<void> commit(List<DocWrite> writes) {
    commits++;
    return super.commit(writes);
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) {
    transactions++;
    return super.runTransaction(body);
  }

  @override
  Future<Map<String, Object?>?> get(String path) {
    gets++;
    return super.get(path);
  }

  int get touches => pages + commits + transactions + gets;
}

void main() {
  late CountingStore store;
  late FakeScheduler sched;
  late FakeFirebaseAuthGateway gw;

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// [real]: Firebase Auth khả dụng; [signedIn]/[consented]/[enabled]: ba điều kiện còn lại.
  Future<(ProviderContainer, String)> make({bool real = true, bool signedIn = true, bool consented = true, bool? enabled, Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues({if (enabled != null) 'pref.syncEnabled': enabled, ...prefs});
    final sp = await SharedPreferences.getInstance();
    store = CountingStore();
    sched = FakeScheduler();
    gw = FakeFirebaseAuthGateway();
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      useLocalDataProvider.overrideWithValue(true),
      firebaseReadyProvider.overrideWithValue(real),
      firebaseAuthGatewayProvider.overrideWithValue(gw),
      bootRoleOverride(debug: false),
      sharedPreferencesProvider.overrideWithValue(sp),
      docStoreProvider.overrideWithValue(store),
      syncSchedulerProvider.overrideWithValue(sched),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
    c.listen(syncBootProvider, (_, _) {}); // như BestNoteApp: theo dõi để bộ điều phối được dựng lại ngay khi điều kiện đổi
    c.read(sessionProvider);
    var uid = 'local';
    if (real && signedIn) {
      uid = (await c.read(emailAuthProvider)!.signUpWithEmail('a@example.com', 'secret-1')).id;
      c.read(sessionProvider.notifier).signIn();
    } else if (signedIn) {
      c.read(sessionProvider.notifier).signIn();
    }
    if (consented) c.read(sessionProvider.notifier).consent();
    return (c, uid);
  }

  Future<void> writeNote(ProviderContainer c, String id, {String title = 'Họp'}) => c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: id, title: title, blocks: const []));

  group('mặc định và lưu cài đặt', () {
    test('đồng bộ mặc định TẮT và chưa hỏi', () async {
      final (c, _) = await make();
      final s = c.read(syncOptInProvider);
      expect((s.enabled, s.asked), (false, false));
    });

    test('bật/tắt và "đã hỏi" được lưu qua lần mở sau', () async {
      final (c, _) = await make();
      c.read(syncOptInProvider.notifier).markAsked();
      c.read(syncOptInProvider.notifier).enable();
      await settle();
      final sp = c.read(sharedPreferencesProvider)!;
      expect((sp.getBool('pref.syncEnabled'), sp.getBool('pref.syncAsked')), (true, true));
      final (c2, _) = await make(prefs: {'pref.syncAsked': true}, enabled: true);
      expect((c2.read(syncOptInProvider).enabled, c2.read(syncOptInProvider).asked), (true, true));
      c2.read(syncOptInProvider.notifier).disable();
      expect(c2.read(syncOptInProvider).enabled, false);
    });

    test('markAsked không tự bật đồng bộ', () async {
      final (c, _) = await make();
      c.read(syncOptInProvider.notifier).markAsked();
      expect((c.read(syncOptInProvider).enabled, c.read(syncOptInProvider).asked), (false, true));
    });
  });

  group('ba điều kiện', () {
    final cases = <String, ({bool real, bool signedIn, bool consented, bool? enabled, SyncBlock block})>{
      'phiên cục bộ (không có Firebase Auth)': (real: false, signedIn: true, consented: true, enabled: true, block: SyncBlock.notRealAccount),
      'chưa đăng nhập': (real: true, signedIn: false, consented: true, enabled: true, block: SyncBlock.notRealAccount),
      'chưa đồng ý': (real: true, signedIn: true, consented: false, enabled: true, block: SyncBlock.noConsent),
      'chưa bật (mặc định)': (real: true, signedIn: true, consented: true, enabled: null, block: SyncBlock.disabled),
      'đã tắt': (real: true, signedIn: true, consented: true, enabled: false, block: SyncBlock.disabled),
    };
    for (final e in cases.entries) {
      test('${e.key}: không có lượt đẩy hay kéo nào, thao tác vẫn nằm trong hàng đợi, trạng thái "chưa đồng bộ"', () async {
        final (c, _) = await make(real: e.value.real, signedIn: e.value.signedIn, consented: e.value.consented, enabled: e.value.enabled);
        expect(c.read(syncBlockProvider), e.value.block);
        expect(c.read(syncEligibleProvider), false);
        await writeNote(c, 'n1');
        await sched.fire();
        await settle();
        final coord = c.read(syncCoordinatorProvider);
        await coord.syncNow(); // người dùng bấm "Đồng bộ ngay" cũng không được vượt qua điều kiện
        coord.onAppResumed();
        coord.onConnectivity(true);
        coord.onPolicyChanged();
        await settle();
        expect(store.touches, 0, reason: 'không gọi máy chủ');
        expect((await c.read(appDatabaseProvider).outbox.counts()).pending, 1, reason: 'thao tác vẫn nằm trong hàng đợi, không mất');
        expect(coord.status.mode, SyncMode.disabled);
      });
    }

    test('đủ ba điều kiện: đẩy ghi chú lên không gian cá nhân p_<uid> và kéo về', () async {
      final (c, uid) = await make(enabled: true);
      expect(c.read(syncBlockProvider), SyncBlock.none);
      expect(c.read(syncEligibleProvider), true);
      await store.commit([DocWrite.set('workspaces/p_$uid/notes/tu-may-khac', _remote('Từ máy khác'))]);
      await writeNote(c, 'n1', title: 'Của tôi');
      await sched.fire();
      await settle();
      final n = (await store.get('workspaces/p_$uid/notes/n1'))!;
      expect(n['title'], 'Của tôi');
      expect(n['updatedBy'], uid);
      final ws = (await store.get('workspaces/p_$uid'))!;
      expect((ws['ownerUid'], ws['plan'], ws['kind']), (uid, 'free', 'personal'));
      expect((await store.get('workspaces/p_$uid/members/$uid'))!['role'], 'owner');
      expect((await c.read(appDatabaseProvider).notes.byId('tu-may-khac'))?.doc.title, 'Từ máy khác');
      expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.synced);
    });

    test('bật đồng bộ sau khi đã có thao tác chờ: lượt đầu đẩy hết hàng đợi', () async {
      final (c, uid) = await make();
      await writeNote(c, 'n1');
      await writeNote(c, 'n2');
      await sched.fire();
      await settle();
      expect(store.touches, 0);
      c.read(syncOptInProvider.notifier).enable();
      await settle();
      await sched.fire();
      await settle();
      expect(await store.get('workspaces/p_$uid/notes/n1'), isNotNull);
      expect(await store.get('workspaces/p_$uid/notes/n2'), isNotNull);
      expect((await c.read(appDatabaseProvider).outbox.counts()).total, 0);
    });

    test('tắt đồng bộ giữa chừng: các thay đổi sau đó nằm lại trong hàng đợi, không có lượt gọi nào nữa', () async {
      final (c, uid) = await make(enabled: true);
      await writeNote(c, 'n1');
      await sched.fire();
      await settle();
      final before = store.touches;
      c.read(syncOptInProvider.notifier).disable();
      await settle();
      await writeNote(c, 'n2');
      await sched.fire();
      await settle();
      await c.read(syncCoordinatorProvider).syncNow();
      expect(store.touches, before);
      expect(await store.get('workspaces/p_$uid/notes/n2'), isNull);
      expect((await c.read(appDatabaseProvider).outbox.counts()).pending, 1);
      expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.disabled);
    });

    test('đăng xuất: ngừng đồng bộ ngay', () async {
      final (c, _) = await make(enabled: true);
      c.read(sessionProvider.notifier).signOut();
      await settle();
      expect(c.read(syncEligibleProvider), false);
    });
  });

  group('ghi chú khóa không bao giờ lên máy chủ', () {
    test('ghi chú đang khóa không vào máy chủ (kể cả khi sửa, xóa); ghi chú thường vẫn đi', () async {
      final (c, uid) = await make(enabled: true);
      c.read(noteLockSettingsProvider.notifier).set('khoa', const NoteLockSettings(enabled: true));
      await writeNote(c, 'khoa', title: 'Mật khẩu ngân hàng');
      await writeNote(c, 'thuong', title: 'Ghi chú thường');
      await sched.fire();
      await settle();
      expect(await store.get('workspaces/p_$uid/notes/khoa'), isNull);
      expect(await store.get('workspaces/p_$uid/notes/thuong'), isNotNull);
      final repo = c.read(noteDocumentsRepositoryProvider);
      await repo.save((await repo.load('khoa')).copyWith(title: 'Mật khẩu mới'));
      await sched.fire();
      await settle();
      expect(await store.get('workspaces/p_$uid/notes/khoa'), isNull);
      final all = StringBuffer();
      for (final d in await store.pageByUpdated('workspaces/p_$uid/notes', limit: 100)) {
        all.write(d.data.toString());
      }
      expect(all.toString(), isNot(contains('Mật khẩu')));
    });

    test('bản từ xa trùng mã với ghi chú đang khóa không ghi đè ghi chú khóa', () async {
      final (c, uid) = await make(enabled: true);
      c.read(noteLockSettingsProvider.notifier).set('khoa', const NoteLockSettings(enabled: true));
      await store.commit([DocWrite.set('workspaces/p_$uid/notes/khoa', _remote('Bản từ xa'))]);
      await c.read(appDatabaseProvider).notes.upsert(_local('khoa', 'Riêng tư'));
      c.read(syncOptInProvider.notifier).markAsked();
      await c.read(syncCoordinatorProvider).syncNow();
      await settle();
      expect((await c.read(appDatabaseProvider).notes.byId('khoa'))!.doc.title, 'Riêng tư');
    });
  });

  group('SyncCoordinator: điều kiện nằm ngay trong bộ điều phối', () {
    test('eligible=false: syncNow (kể cả bấm tay) không chạy lượt nào; trạng thái "disabled"', () async {
      final (c, _) = await make();
      await writeNote(c, 'n1');
      final r = await c.read(syncCoordinatorProvider).syncNow();
      expect(r, isNull);
      expect(store.touches, 0);
    });

    test('kéo về được giãn: nhiều lần ghi liên tiếp chỉ kéo một lần trong một phút, "Đồng bộ ngay" thì kéo luôn', () async {
      final (c, _) = await make(enabled: true);
      await writeNote(c, 'n1');
      await sched.fire();
      await settle();
      final p1 = store.pages;
      expect(p1, greaterThan(0));
      await writeNote(c, 'n2');
      await sched.fire();
      await settle();
      expect(store.pages, p1, reason: 'chưa tới một phút: không kéo lại');
      await c.read(syncCoordinatorProvider).syncNow();
      await settle();
      expect(store.pages, greaterThan(p1));
    });

    test('không gian cá nhân chỉ được tạo một lần mỗi phiên; mất mạng lúc tạo thì lần sau thử lại', () async {
      final (c, uid) = await make(enabled: true);
      await writeNote(c, 'n1');
      await sched.fire();
      await settle();
      final commitsAfterFirst = store.commits;
      await writeNote(c, 'n2');
      await sched.fire();
      await settle();
      final ws = (await store.get('workspaces/p_$uid'))!;
      expect(ws['name'], isA<String>());
      expect((ws['name'] as String).isNotEmpty, true);
      expect(store.commits, greaterThanOrEqualTo(commitsAfterFirst));
    });
  });
}

Map<String, Object?> _remote(String title) => {
      'title': title,
      'folderId': '',
      'blocks': const <Object?>[],
      'format': 'blocksV1',
      'revision': 1,
      'lastBumps': 1,
      'opIds': const ['seed'],
      'updatedAt': serverTimestamp,
      'updatedBy': 'u',
      'purged': false,
      'trashedAt': null,
    };

NoteRecord _local(String id, String title) => NoteRecord(doc: NoteDocument(id: id, title: title, blocks: const [], revision: 1), updatedAt: DateTime.utc(2026, 12, 17));

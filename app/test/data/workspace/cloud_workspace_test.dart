import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/bootstrap.dart' show bootRoleOverride;
import 'package:best_note/core/router/guards.dart' show sessionProvider;
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/data/errors/err_code.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/l10n/admin_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_functions_gateway.dart';

class _OfflineStore extends InMemoryDocStore {
  bool offline = false;
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => offline ? Future.error(const DocUnavailable()) : super.list(collectionPath, limit: limit);
}

class _LocalMembers implements MembersRepository {
  String? renamed;
  @override
  Future<List<Member>> load() async => const [];
  @override
  Future<List<PendingInvite>> loadPending() async => const [];
  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) async {}
  @override
  Future<void> setDisplayName(String id, String name) async => renamed = name;
  @override
  Future<void> remove(String id) async {}
}

final _now = DateTime.utc(2026, 5, 1, 9);

Future<void> _seed(InMemoryDocStore s, String uid) async {
  await s.commit([
    DocWrite.set('users/$uid/memberships/a', {'wid': 'a', 'role': 'owner'}),
    DocWrite.set('users/$uid/memberships/b', {'wid': 'b', 'role': 'viewer'}),
    DocWrite.set('users/$uid/memberships/gone', {'wid': 'gone', 'role': 'viewer'}),
    DocWrite.set('users/$uid/memberships/p_$uid', {'wid': 'p_$uid', 'role': 'owner'}),
    DocWrite.set('workspaces/a', {'name': 'Nhóm A'}),
    DocWrite.set('workspaces/b', {'name': 'bếp', 'deleteAt': _now.add(const Duration(days: 3))}),
    DocWrite.set('workspaces/a/members/$uid', {'role': 'owner', 'displayName': 'Lan Anh'}),
    DocWrite.set('workspaces/a/members/u2', {'role': 'editor', 'displayName': 'Minh'}),
    DocWrite.set('workspaces/a/members/u3', {'role': 'viewer'}),
  ]);
}

void main() {
  late _OfflineStore store;
  late FakeFunctionsGateway fn;
  late List<String> wiped;

  Future<CloudWorkspaceAdminRepository> admin({bool personal = true}) async {
    SharedPreferences.setMockInitialValues({if (personal) 'pref.localWs.name': 'Nhà'});
    return CloudWorkspaceAdminRepository(
      local: LocalWorkspaceAdminRepository(LocalWorkspaceStore(await SharedPreferences.getInstance())),
      store: store,
      functions: fn,
      uid: 'me',
      wipe: (w) async => wiped.add(w),
      now: () => _now,
    );
  }

  setUp(() async {
    store = _OfflineStore();
    fn = FakeFunctionsGateway();
    wiped = [];
    await _seed(store, 'me');
  });

  Matcher adminError(WorkspaceAdminError e) => throwsA(isA<WorkspaceAdminException>().having((x) => x.error, 'error', e));

  group('mã lỗi Functions → lỗi hiển thị', () {
    const cases = <(String, String, WorkspaceAdminError)>[
      ('unauthenticated', '', WorkspaceAdminError.recentLoginRequired),
      ('failed-precondition', 'recentLoginRequired', WorkspaceAdminError.recentLoginRequired),
      ('failed-precondition', 'ownerMustTransfer', WorkspaceAdminError.ownerMustTransfer),
      ('failed-precondition', 'onlyMember', WorkspaceAdminError.onlyMember),
      ('failed-precondition', 'pendingDeletion', WorkspaceAdminError.pendingDeletion),
      ('failed-precondition', 'nameMismatch', WorkspaceAdminError.nameMismatch),
      ('failed-precondition', 'undoExpired', WorkspaceAdminError.undoExpired),
      ('failed-precondition', 'notPendingDelete', WorkspaceAdminError.notFound),
      ('failed-precondition', 'khác', WorkspaceAdminError.unavailable),
      ('permission-denied', 'x', WorkspaceAdminError.forbidden),
      ('not-found', 'x', WorkspaceAdminError.notFound),
      ('resource-exhausted', 'x', WorkspaceAdminError.limitReached),
      ('unavailable', '', WorkspaceAdminError.needsNetwork),
      ('deadline-exceeded', '', WorkspaceAdminError.needsNetwork),
      ('internal', '', WorkspaceAdminError.unavailable),
      ('invalid-argument', 'x', WorkspaceAdminError.unavailable),
    ];
    for (final (code, message, want) in cases) {
      test('$code $message → ${want.name}', () => expect(adminErrorOf(FunctionsFailure(code, message)), want));
    }

    test('mọi lỗi quản trị có chữ vi/en/ja, không lộ mã kỹ thuật', () {
      for (final lang in ['vi', 'en', 'ja']) {
        final l = lookupAppLocalizations(Locale(lang));
        for (final e in WorkspaceAdminError.values) {
          final text = l.wsAdminErrorText(e);
          expect(text, isNotEmpty);
          expect(text, isNot(anyOf(contains('failed-precondition'), contains('permission-denied'), contains('Functions'))));
          // Tên mã ghép kiểu camelCase (một từ đơn như "removed" là chữ tiếng Anh bình thường).
          if (e.name.contains(RegExp('[A-Z]'))) expect(text, isNot(contains(e.name)));
        }
        expect(l.errMsg(ErrCode.workspacePendingDeletion.msg), isNotEmpty);
        if (lang != 'vi') expect(l.errMsg(ErrCode.workspacePendingDeletion.msg), isNot(ErrCode.workspacePendingDeletion.msg));
      }
    });

    test('lỗi thành viên', () {
      ErrCode of(String c, [String m = '']) => memberErrorOf(FunctionsFailure(c, m), denied: ErrCode.noPermSetRole, fallback: ErrCode.roleChangeFailed);
      expect(of('permission-denied'), ErrCode.noPermSetRole);
      expect(of('not-found'), ErrCode.memberGone);
      expect(of('failed-precondition', 'pendingDeletion'), ErrCode.workspacePendingDeletion);
      expect(of('unavailable'), ErrCode.serverUnreachable);
      expect(of('internal'), ErrCode.roleChangeFailed);
    });
  });

  group('CloudWorkspaceAdminRepository', () {
    test('loadAll: không gian cá nhân cục bộ trước, rồi không gian chung theo memberships; bỏ p_ và mục cũ', () async {
      final all = await (await admin()).loadAll();
      expect([for (final w in all) (w.id, w.name, w.role)], [
        ('local-ws', 'Nhà', WorkspaceRole.owner),
        ('a', 'Nhóm A', WorkspaceRole.owner),
        ('b', 'bếp', WorkspaceRole.viewer),
      ]);
      expect(all[2].deletionUndoUntilUtc, _now.add(const Duration(days: 3)));
      expect(all[2].initial, 'B');
    });

    test('mất mạng: còn mục cá nhân thì vẫn mở được; không có gì thì báo cần mạng', () async {
      store.offline = true;
      expect([for (final w in await (await admin()).loadAll()) w.id], ['local-ws']);
      await expectLater((await admin(personal: false)).loadAll(), adminError(WorkspaceAdminError.needsNetwork));
    });

    test('create/transfer/leave/schedule/undo gọi đúng hàm và dữ liệu', () async {
      fn.replies['createWorkspace'] = {'workspaceId': 'moi'};
      fn.replies['scheduleDeleteWorkspace'] = {'deleteAt': _now.add(const Duration(days: 14)).millisecondsSinceEpoch};
      final r = await admin();
      expect(await r.create('  Đội  '), 'moi');
      await r.transferOwnership('a', 'u2');
      await r.leave('b', wipeLocal: false);
      expect(wiped, isEmpty);
      await r.leave('a', wipeLocal: true);
      final plan = await r.scheduleDelete('a', typedName: ' Nhóm A ');
      expect(plan.undoUntilUtc, _now.add(const Duration(days: 14)));
      await r.undoDelete('a');
      expect([for (final c in fn.calls) c.$1], ['createWorkspace', 'transferOwnership', 'leaveWorkspace', 'leaveWorkspace', 'scheduleDeleteWorkspace', 'undoDeleteWorkspace']);
      expect(fn.calls[0].$2, {'name': 'Đội'});
      expect(fn.calls[1].$2, {'workspaceId': 'a', 'targetUid': 'u2'});
      expect(fn.calls[4].$2, {'workspaceId': 'a', 'confirmName': 'Nhóm A'});
      expect(wiped, ['a']);
    });

    test('hàm lỗi thì ném lỗi quản trị và không xóa dữ liệu máy', () async {
      fn.failure = const FunctionsFailure('unavailable');
      final r = await admin();
      await expectLater(r.leave('a', wipeLocal: true), adminError(WorkspaceAdminError.needsNetwork));
      await expectLater(r.create('x'), adminError(WorkspaceAdminError.needsNetwork));
      await expectLater(r.scheduleDelete('a', typedName: 'Nhóm A'), adminError(WorkspaceAdminError.needsNetwork));
      expect(wiped, isEmpty);
    });

    test('đổi tên: không gian cá nhân lưu máy; không gian chung qua updateWorkspaceInfo', () async {
      final r = await admin();
      await r.updateInfo('local-ws', name: 'Tổ ấm', colorIndex: 2);
      expect((await r.loadAll()).first.name, 'Tổ ấm');
      expect(fn.calls, isEmpty);
      await r.updateInfo('a', name: 'Nhóm mới', colorIndex: 5);
      expect(fn.calls.single.$1, 'updateWorkspaceInfo');
      expect(fn.calls.single.$2, {'workspaceId': 'a', 'name': 'Nhóm mới', 'colorIndex': 5});
      fn.failure = const FunctionsFailure('failed-precondition', 'pendingDeletion');
      await expectLater(r.updateInfo('a', name: 'x', colorIndex: 0), adminError(WorkspaceAdminError.pendingDeletion));
    });

    test('màu lấy từ tài liệu không gian; chưa có thì theo mã không gian', () async {
      final before = {for (final w in await (await admin()).loadAll()) w.id: w.colorIndex};
      await store.commit([DocWrite.set('workspaces/a', {'colorIndex': 6})]);
      final after = {for (final w in await (await admin()).loadAll()) w.id: w.colorIndex};
      expect(after['a'], 6);
      expect(after['b'], before['b']);
    });
  });

  group('CloudMembersRepository', () {
    late _LocalMembers local;
    CloudMembersRepository repo() => CloudMembersRepository(store: store, functions: fn, wid: 'a', local: local = _LocalMembers());

    test('load đọc members: tên, vai; thiếu tên thì để trống, không có email', () async {
      final all = await repo().load();
      expect({for (final m in all) m.id: (m.name, m.role, m.email)}, {
        'me': ('Lan Anh', WorkspaceRole.owner, null),
        'u2': ('Minh', WorkspaceRole.editor, null),
        'u3': ('', WorkspaceRole.viewer, null),
      });
      expect(all.firstWhere((m) => m.id == 'u3').initial, '?');
      expect(await repo().loadPending(), isEmpty);
    });

    test('setRole so sánh-và-đặt; vai đã đổi thì báo xung đột, không gọi hàm', () async {
      await repo().setRole('u2', expected: WorkspaceRole.editor, to: WorkspaceRole.viewer);
      expect(fn.calls.single.$1, 'setMemberRole');
      expect(fn.calls.single.$2, {'workspaceId': 'a', 'targetUid': 'u2', 'role': 'viewer'});
      await expectLater(repo().setRole('u2', expected: WorkspaceRole.commenter, to: WorkspaceRole.viewer),
          throwsA(isA<MemberException>().having((e) => e.remote?.role, 'remote', WorkspaceRole.editor)));
      await expectLater(repo().setRole('ai', expected: WorkspaceRole.viewer, to: WorkspaceRole.editor), throwsA(isA<MemberException>().having((e) => e.message, 'm', ErrCode.memberGone.msg)));
      expect(fn.calls, hasLength(1));
    });

    test('đổi tên khi đang ở không gian chung, kho trên máy chưa từng tải: vẫn lưu được', () async {
      final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_me');
      addTearDown(db.close);
      const me = Member(id: 'me', name: '', initial: '?', colorIndex: 0, role: WorkspaceRole.owner);
      final drift = DriftMembersRepository(db, ensureMe: me);
      await CloudMembersRepository(store: store, functions: fn, wid: 'a', local: drift).setDisplayName('me', 'Lan Anh');
      expect((await drift.load()).single.name, 'Lan Anh');
    });

    test('remove gọi removeMember; lỗi hàm thành MemberException; đổi tên giữ ở máy', () async {
      final r = repo();
      await r.remove('u2');
      expect(fn.calls.single.$2, {'workspaceId': 'a', 'targetUid': 'u2'});
      fn.failure = const FunctionsFailure('permission-denied');
      await expectLater(r.remove('u2'), throwsA(isA<MemberException>().having((e) => e.message, 'm', ErrCode.noPermRemoveMember.msg)));
      await expectLater(r.setRole('u2', expected: WorkspaceRole.editor, to: WorkspaceRole.viewer), throwsA(isA<MemberException>().having((e) => e.message, 'm', ErrCode.noPermSetRole.msg)));
      await r.setDisplayName('me', 'Tên mới');
      expect(local.renamed, 'Tên mới');
    });
  });

  group('nối provider', () {
    Future<ProviderContainer> boot({bool signedIn = true, bool real = true, bool? debugRole}) async {
      SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
      final sp = await SharedPreferences.getInstance();
      final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
      if (signedIn) await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
      if (signedIn) await _seed(store, auth.currentUser!.id);
      final c = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        useLocalDataProvider.overrideWithValue(real),
        releaseModeProvider.overrideWithValue(real),
        authRepositoryProvider.overrideWithValue(auth),
        docStoreProvider.overrideWithValue(store),
        functionsGatewayProvider.overrideWithValue(fn),
        // Đúng cách `bootstrap` nối vai trò (debug và release).
        if (debugRole != null) bootRoleOverride(debug: debugRole),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('có tài khoản thật: quản trị đám mây; chuyển sang không gian chung thì vai và thành viên đi theo', () async {
      final c = await boot();
      expect(c.read(workspaceAdminRepositoryProvider), isA<CloudWorkspaceAdminRepository>());
      await c.read(workspacesProvider.future);
      await c.read(workspacesProvider.notifier).switchTo('b');
      expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
      expect(c.read(membersRepositoryProvider), isA<CloudMembersRepository>());
      await c.read(workspacesProvider.notifier).switchTo('a');
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      expect((await c.read(membersProvider.future)).length, 4); // me, người đăng nhập, u2, u3
      await c.read(workspacesProvider.notifier).switchTo('local-ws');
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      expect(c.read(membersRepositoryProvider), isNot(isA<CloudMembersRepository>()));
    });

    for (final debug in [false, true]) {
      final mode = debug ? 'debug' : 'release';
      Future<ProviderContainer> viewerInShared() async {
        final c = await boot(debugRole: debug);
        await c.read(workspacesProvider.future);
        await c.read(workspacesProvider.notifier).switchTo('b');
        expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
        return c;
      }

      test('đang là người xem rồi đăng xuất ($mode): về không gian mặc định với vai chủ sở hữu', () async {
        final c = await viewerInShared();
        await c.read(authControllerProvider.notifier).signOut();
        expect(c.read(currentWorkspaceIdProvider), 'local-ws');
        expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      });

      test('đang là người xem rồi đổi sang tài khoản khác ($mode): vai không theo sang', () async {
        final c = await viewerInShared();
        await c.read(authControllerProvider.notifier).signOut();
        final auth = c.read(authRepositoryProvider) as FirebaseAuthRepository;
        await auth.signUpWithEmail('minh@example.com', 'mat-khau-dai');
        c.read(sessionProvider.notifier).signIn();
        expect(c.read(currentWorkspaceIdProvider), 'local-ws');
        expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      });
    }

    test('tạo không gian chung: gọi hàm, tải lại và mở nơi mới', () async {
      final c = await boot();
      await c.read(workspacesProvider.future);
      final uid = c.read(cloudAdminUidProvider)!;
      fn.replies['createWorkspace'] = {'workspaceId': 'n'};
      await store.commit([DocWrite.set('users/$uid/memberships/n', {'wid': 'n', 'role': 'owner'}), DocWrite.set('workspaces/n', {'name': 'Mới'})]);
      expect(c.read(workspacesProvider.notifier).canCreate, isTrue);
      await c.read(workspacesProvider.notifier).createShared(' Mới ');
      expect(c.read(currentWorkspaceIdProvider), 'n');
      await expectLater(c.read(workspacesProvider.notifier).createShared('  '), adminError(WorkspaceAdminError.emptyName));
    });

    test('chưa đăng nhập hoặc dữ liệu giả: như cũ, không tạo được', () async {
      for (final c in [await boot(signedIn: false), await boot(real: false)]) {
        expect(c.read(cloudAdminUidProvider), isNull);
        expect(c.read(workspaceAdminRepositoryProvider), isNot(isA<CloudWorkspaceAdminRepository>()));
        await c.read(workspacesProvider.future);
        expect(c.read(workspacesProvider.notifier).canCreate, isFalse);
      }
    });
  });
}

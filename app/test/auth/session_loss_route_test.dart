import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/providers/account_deletion_providers.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:best_note/core/state/prefs.dart';

class _AccountRepo extends FakeAuthRepository implements AccountAuth {
  _AccountRepo() : super(initial: const AuthUser(id: 'fake-u1', name: 'An', email: 'an@gmail.example', provider: AuthProviderKind.google));
  final calls = <String>[];
  AuthErrorCode? deleteError;

  @override
  List<AuthProviderKind> get reauthMethods => const [AuthProviderKind.apple];
  @override
  bool get appleAccessRemovedByHand => true;
  @override
  Future<void> reauthenticateWithPassword(String password) async => calls.add('password:$password');
  @override
  Future<void> reauthenticateWithProvider(AuthProviderKind kind) async => calls.add('provider:${kind.name}');
  @override
  Future<void> revokeProviderAccess() async => calls.add('revoke');
  @override
  Future<void> deleteAccount() async {
    calls.add('delete');
    if (deleteError case final e?) throw AuthException(e);
    expireSession();
  }
}

/// Q217: mất phiên ngoài ý muốn đi tới /session-expired (không phải /welcome), giữ cờ đã đồng ý/đã chọn không gian và đích đang mở;
/// đăng nhập lại đúng tài khoản thì quay về đích; tài khoản khác không thấy đích của tài khoản cũ; tự đăng xuất/xóa vẫn như cũ.
void main() {
  const ready = SessionState(signedIn: true, consented: true, workspaceChosen: true);

  Future<(ProviderContainer, FakeAuthRepository)> boot({String uid = 'fake-u1'}) async {
    SharedPreferences.setMockInitialValues({'pref.session.consented': true, 'pref.session.workspaceChosen': true});
    final sp = await SharedPreferences.getInstance();
    final repo = FakeAuthRepository(initial: AuthUser(id: uid, name: 'An', email: 'an@gmail.example', provider: AuthProviderKind.google));
    final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(repo), sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(c.dispose);
    c.read(authControllerProvider);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(sessionProvider).signedIn, isTrue);
    return (c, repo);
  }

  group('guardRedirect', () {
    const expired = SessionState(consented: true, workspaceChosen: true, expired: true);

    test('hết phiên: màn đang mở → /session-expired và lưu đích; màn công khai giữ nguyên', () {
      final saved = <String>[];
      expect(guardRedirect(expired, Uri.parse('/notes/n1?x=1'), onDeferred: saved.add), '/session-expired');
      expect(saved, ['/notes/n1?x=1']);
      for (final p in ['/session-expired', '/login', '/welcome', '/legal']) {
        expect(guardRedirect(expired, Uri.parse(p)), isNull, reason: p);
      }
    });

    test('chưa từng đăng nhập (không phải hết phiên) vẫn → /welcome', () {
      expect(guardRedirect(const SessionState(), Uri.parse('/notes')), '/welcome');
    });
  });

  test('mất phiên từ xa: giữ cờ đồng ý/không gian, đánh dấu hết phiên', () async {
    final (c, repo) = await boot();
    repo.expireSession();
    final s = c.read(sessionProvider);
    expect((s.signedIn, s.expired, s.consented, s.workspaceChosen), (false, true, true, true));
    expect(c.read(sharedPreferencesProvider)!.getBool('pref.session.consented'), isTrue, reason: 'không xóa cờ đã lưu');
  });

  test('đăng nhập lại đúng tài khoản: về đúng đích đang mở, không làm lại phần mở đầu', () async {
    final (c, repo) = await boot();
    c.read(sessionProvider.notifier).pendingLocation = '/notes/n1';
    repo.expireSession();
    expect(await c.read(authControllerProvider.notifier).reauthenticate(), isTrue);
    final s = c.read(sessionProvider);
    expect((s.signedIn, s.expired, s.consented, s.workspaceChosen), (true, false, true, true));
    expect(c.read(sessionProvider.notifier).takePending('/notes'), '/notes/n1');
  });

  test('đăng nhập tài khoản khác: không còn đích, cờ đồng ý và không gian của tài khoản cũ', () async {
    final (c, repo) = await boot();
    c.read(sessionProvider.notifier).pendingLocation = '/notes/n1';
    repo.expireSession();
    c.read(sessionProvider.notifier).signIn(uid: 'u2');
    final s = c.read(sessionProvider);
    expect((s.signedIn, s.consented, s.workspaceChosen), (true, false, false));
    expect(c.read(sessionProvider.notifier).takePending('/x'), '/x');
  });

  group('app bị tắt lúc phiên đã mất rồi mở lại', () {
    Future<ProviderContainer> restart() async {
      final (c, repo) = await boot();
      repo.expireSession();
      final next = ProviderContainer(overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        sharedPreferencesProvider.overrideWithValue(c.read(sharedPreferencesProvider)),
      ]);
      addTearDown(next.dispose);
      return next;
    }

    test('tài khoản khác không thừa hưởng cờ đồng ý và không gian; liên kết vừa mở vẫn giữ', () async {
      final c = await restart();
      c.read(sessionProvider.notifier)
        ..pendingLocation = '/join/abc'
        ..signIn(uid: 'u2');
      final s = c.read(sessionProvider);
      expect((s.signedIn, s.consented, s.workspaceChosen), (true, false, false));
      expect(c.read(sharedPreferencesProvider)!.getBool('pref.session.consented'), isFalse);
      expect(c.read(sessionProvider.notifier).takePending('/x'), '/join/abc');
    });

    test('đúng tài khoản cũ: không phải làm lại phần mở đầu', () async {
      final c = await restart();
      c.read(sessionProvider.notifier).signIn(uid: 'fake-u1');
      final s = c.read(sessionProvider);
      expect((s.signedIn, s.consented, s.workspaceChosen), (true, true, true));
    });
  });

  test('tự đăng xuất: về trạng thái trắng, không phải hết phiên', () async {
    final (c, _) = await boot();
    await c.read(authControllerProvider.notifier).signOut();
    final s = c.read(sessionProvider);
    expect((s.signedIn, s.expired, s.consented, s.workspaceChosen), (false, false, false, false));
    expect(guardRedirect(s, Uri.parse('/notes')), '/welcome');
  });

  test('xóa tài khoản: mất phiên do chính mình làm, vẫn đăng xuất hẳn như cũ', () async {
    final (c, repo) = await boot();
    c.read(sessionProvider.notifier).expectSessionLoss();
    repo.expireSession();
    final s = c.read(sessionProvider);
    expect((s.signedIn, s.expired, s.consented), (false, false, false));
  });

  group('bộ xóa tài khoản báo trước việc mất phiên', () {
    Future<(ProviderContainer, _AccountRepo)> bootAccount() async {
      SharedPreferences.setMockInitialValues({'pref.session.consented': true, 'pref.session.workspaceChosen': true});
      final sp = await SharedPreferences.getInstance();
      final repo = _AccountRepo();
      final c = ProviderContainer(overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(sp),
        docStoreProvider.overrideWithValue(InMemoryDocStore()),
        functionsGatewayProvider.overrideWithValue(null),
      ]);
      addTearDown(c.dispose);
      c.read(authControllerProvider);
      await Future<void>.delayed(Duration.zero);
      return (c, repo);
    }

    test('xóa xong: đăng xuất hẳn, không phải hết phiên', () async {
      final (c, repo) = await bootAccount();
      await c.read(accountDeleterProvider)!.run();
      expect(repo.calls, ['revoke', 'delete']);
      final s = c.read(sessionProvider);
      expect((s.signedIn, s.expired, s.consented), (false, false, false));
    });

    test('xóa lỗi rồi phiên mất thật: vẫn là hết phiên, giữ cờ', () async {
      final (c, repo) = await bootAccount();
      repo.deleteError = AuthErrorCode.network;
      await expectLater(c.read(accountDeleterProvider)!.run(), throwsA(isA<AuthException>()));
      expect(c.read(sessionProvider).signedIn, isTrue);
      repo.expireSession();
      final s = c.read(sessionProvider);
      expect((s.signedIn, s.expired, s.consented), (false, true, true));
    });

    test('các bước xác minh lại chuyển nguyên vẹn tới bản đăng nhập thật', () async {
      final (c, repo) = await bootAccount();
      final auth = c.read(accountDeleterProvider)!.auth;
      expect((auth.reauthMethods, auth.appleAccessRemovedByHand), (repo.reauthMethods, true));
      await auth.reauthenticateWithPassword('mk');
      await auth.reauthenticateWithProvider(AuthProviderKind.apple);
      expect(repo.calls, ['password:mk', 'provider:apple']);
    });
  });

  test('SessionState mặc định không hết phiên', () => expect(ready.expired, isFalse));
}

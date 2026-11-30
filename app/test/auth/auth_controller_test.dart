import 'dart:async';

import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const quan = AuthUser(id: 'u1', name: 'Quân Phạm', email: 'quan@example.com', provider: AuthProviderKind.google);

ProviderContainer make(FakeAuthRepository repo) {
  final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  c.listen(authControllerProvider, (_, _) {}); // giữ sống, như khi có màn hình xem
  c.listen(sessionProvider, (_, _) {});
  return c;
}

void main() {
  group('FakeAuthRepository', () {
    test('signIn đặt currentUser và phát người dùng; signOut phát null', () async {
      final repo = FakeAuthRepository();
      final events = <AuthUser?>[];
      final sub = repo.authStateChanges.listen(events.add);
      expect(repo.currentUser, isNull);
      final u = await repo.signIn(AuthProviderKind.apple);
      expect((u.provider, repo.currentUser?.id), (AuthProviderKind.apple, u.id));
      await repo.signOut();
      await pumpEventQueue();
      expect(events.length, 2);
      expect(events.first?.id, u.id);
      expect(events.last, isNull);
      expect(repo.currentUser, isNull);
      await sub.cancel();
    });

    test('failNext làm lần gọi kế tiếp ném đúng mã lỗi, lần sau bình thường', () async {
      final repo = FakeAuthRepository()..failNext(AuthErrorCode.network);
      await expectLater(repo.signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.network)));
      expect((await repo.signIn(AuthProviderKind.google)).email, isNotEmpty);
      expect(repo.signInCalls, 2);
    });

    test('expireSession: mất người dùng hiện tại và phát null', () async {
      final repo = FakeAuthRepository(initial: quan);
      final events = <AuthUser?>[];
      final sub = repo.authStateChanges.listen(events.add);
      repo.expireSession();
      await pumpEventQueue();
      expect((repo.currentUser, events.length, events.single), (null, 1, null));
      await sub.cancel();
    });

    test('reauthenticate dùng nhà cung cấp của lần đăng nhập trước; chưa từng đăng nhập thì ném sessionExpired', () async {
      final repo = FakeAuthRepository();
      await expectLater(repo.reauthenticate(), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.sessionExpired)));
      await repo.signIn(AuthProviderKind.apple);
      repo.expireSession();
      final u = await repo.reauthenticate();
      expect(u.provider, AuthProviderKind.apple);
      expect(repo.currentUser, isNotNull);
    });
  });

  group('AuthController + session', () {
    test('đăng nhập thành công: phiên đăng nhập, không lỗi, không bận', () async {
      final repo = FakeAuthRepository();
      final c = make(repo);
      final ok = await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.google);
      expect(ok, isTrue);
      expect(c.read(sessionProvider).signedIn, isTrue);
      expect((c.read(authControllerProvider).busy, c.read(authControllerProvider).error), (false, null));
      expect(repo.currentUser?.provider, AuthProviderKind.google);
      expect(repo.signInCalls, 1);
    });

    test('Apple cũng đăng nhập được', () async {
      final repo = FakeAuthRepository();
      final c = make(repo);
      expect(await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.apple), isTrue);
      expect(repo.currentUser?.provider, AuthProviderKind.apple);
    });

    test('người dùng hủy: không đăng nhập, KHÔNG coi là lỗi', () async {
      final repo = FakeAuthRepository()..failNext(AuthErrorCode.cancelled);
      final c = make(repo);
      expect(await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.google), isFalse);
      expect(c.read(sessionProvider).signedIn, isFalse);
      expect((c.read(authControllerProvider).busy, c.read(authControllerProvider).error), (false, null));
    });

    test('lỗi mạng: báo mã lỗi, không đăng nhập; thử lại thành công thì xóa lỗi', () async {
      final repo = FakeAuthRepository()..failNext(AuthErrorCode.network);
      final c = make(repo);
      final n = c.read(authControllerProvider.notifier);
      expect(await n.signInWith(AuthProviderKind.google), isFalse);
      expect(c.read(authControllerProvider).error, AuthErrorCode.network);
      expect(c.read(sessionProvider).signedIn, isFalse);
      expect(await n.signInWith(AuthProviderKind.google), isTrue);
      expect(c.read(authControllerProvider).error, isNull);
    });

    test('tài khoản đã bị xóa: mã lỗi accountDeleted', () async {
      final repo = FakeAuthRepository()..failNext(AuthErrorCode.accountDeleted);
      final c = make(repo);
      await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.google);
      expect(c.read(authControllerProvider).error, AuthErrorCode.accountDeleted);
    });

    test('ngoại lệ lạ từ repository: gói thành lỗi unknown, không làm sập', () async {
      final repo = FakeAuthRepository()..throwNext(StateError('boom'));
      final c = make(repo);
      expect(await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.google), isFalse);
      expect(c.read(authControllerProvider).error, AuthErrorCode.unknown);
    });

    test('bấm đúp: chỉ một lần gọi repository, cả hai lần cùng kết quả; trong lúc chờ state.busy', () async {
      final gate = Completer<void>();
      final repo = FakeAuthRepository(gate: gate);
      final c = make(repo);
      final n = c.read(authControllerProvider.notifier);
      final a = n.signInWith(AuthProviderKind.google);
      final b = n.signInWith(AuthProviderKind.google);
      await pumpEventQueue();
      expect(c.read(authControllerProvider).busy, isTrue);
      expect(c.read(sessionProvider).signedIn, isFalse);
      gate.complete();
      expect(await Future.wait([a, b]), [true, true]);
      expect(repo.signInCalls, 1);
      expect(c.read(authControllerProvider).busy, isFalse);
    });

    test('đăng xuất: gọi repository, xóa phiên và đích đã lưu', () async {
      final repo = FakeAuthRepository(initial: quan);
      final c = make(repo);
      c.read(sessionProvider.notifier)
        ..signIn()
        ..pendingLocation = '/join/abc';
      await c.read(authControllerProvider.notifier).signOut();
      expect(repo.currentUser, isNull);
      expect(c.read(sessionProvider).signedIn, isFalse);
      expect(c.read(sessionProvider.notifier).pendingLocation, isNull);
      await c.read(authControllerProvider.notifier).signOut(); // gọi lại khi đã đăng xuất: không ném
    });

    test('bị đăng xuất từ xa (phiên hết hạn) khi đang đăng nhập: phiên của app cũng đăng xuất', () async {
      final repo = FakeAuthRepository();
      final c = make(repo);
      await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.google);
      repo.expireSession();
      await pumpEventQueue();
      expect(c.read(sessionProvider).signedIn, isFalse);
    });

    test('sự kiện đăng xuất khi chưa đăng nhập không làm gì', () async {
      final repo = FakeAuthRepository();
      final c = make(repo);
      c.read(authControllerProvider);
      repo.expireSession();
      await pumpEventQueue();
      expect(c.read(sessionProvider).signedIn, isFalse);
    });

    test('khởi động với phiên đã có (repository có currentUser): app vào thẳng trạng thái đã đăng nhập', () async {
      final c = make(FakeAuthRepository(initial: quan));
      c.read(authControllerProvider);
      await pumpEventQueue();
      expect(c.read(sessionProvider).signedIn, isTrue);
    });

    test('reauthenticate thành công giữ phiên; lỗi mạng trả false và báo lỗi', () async {
      final repo = FakeAuthRepository(initial: quan);
      final c = make(repo);
      c.read(authControllerProvider);
      await pumpEventQueue();
      final n = c.read(authControllerProvider.notifier);
      expect(await n.reauthenticate(), isTrue);
      expect(c.read(sessionProvider).signedIn, isTrue);
      repo.failNext(AuthErrorCode.network);
      expect(await n.reauthenticate(), isFalse);
      expect(c.read(authControllerProvider).error, AuthErrorCode.network);
    });

    test('đăng nhập không tự đồng ý hay chọn không gian (các bước đó do màn đồng ý và màn chọn)', () async {
      final c = make(FakeAuthRepository());
      await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.google);
      final s = c.read(sessionProvider);
      expect((s.signedIn, s.consented, s.workspaceChosen), (true, false, false));
    });
  });
}

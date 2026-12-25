import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

FirebaseAuthRepository repoOf(FakeFirebaseAuthGateway gw, {FakeProviderSignIn? google, FakeProviderSignIn? apple}) => FirebaseAuthRepository(gw, providers: {
      AuthProviderKind.google: google ?? FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An'),
      AuthProviderKind.apple: apple ?? FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example', authorizationCode: 'auth-code-1'),
    });

Matcher code(AuthErrorCode c) => throwsA(isA<AuthException>().having((e) => e.code, 'code', c));

void main() {
  group('cách xác minh lại (reauthMethods)', () {
    test('chỉ mật khẩu', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signUpWithEmail('a@x.example', 'matkhau1');
      expect(r.reauthMethods, [AuthProviderKind.password]);
    });
    test('chỉ Google → Google, không mật khẩu', () async {
      final r = repoOf(FakeFirebaseAuthGateway());
      await r.signIn(AuthProviderKind.google);
      expect(r.reauthMethods, [AuthProviderKind.google]);
    });
    test('có Apple → bắt buộc xác minh bằng Apple (để thu hồi token), dù còn cách khác', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.apple);
      await r.linkProvider(AuthProviderKind.google);
      expect(r.reauthMethods, [AuthProviderKind.apple]);
    });
    test('mật khẩu + Google → cả hai', () async {
      final gw = FakeFirebaseAuthGateway()..addAccount('an@gmail.example', 'matkhau1');
      final r = repoOf(gw);
      await r.signInWithEmail('an@gmail.example', 'matkhau1');
      await r.linkProvider(AuthProviderKind.google);
      expect(r.reauthMethods, containsAll([AuthProviderKind.password, AuthProviderKind.google]));
      expect(r.reauthMethods.length, 2);
    });
  });

  group('máy không có Apple (Android)', () {
    FirebaseAuthRepository android(FakeFirebaseAuthGateway gw) => FirebaseAuthRepository(gw, providers: {
          AuthProviderKind.google: FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An'),
          AuthProviderKind.apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.platformUnsupported),
        });

    test('Apple + Google: xác minh bằng Google rồi xóa được, báo cần tự gỡ quyền Apple', () async {
      final gw = FakeFirebaseAuthGateway();
      final ios = repoOf(gw);
      await ios.signIn(AuthProviderKind.google);
      await ios.linkProvider(AuthProviderKind.apple);
      expect(ios.appleAccessRemovedByHand, isFalse);
      final r = android(gw);
      expect(r.reauthMethods, [AuthProviderKind.google]);
      expect(r.appleAccessRemovedByHand, isTrue);
      await r.reauthenticateWithProvider(AuthProviderKind.google);
      await r.revokeProviderAccess();
      await r.deleteAccount();
      expect(gw.calls, contains('deleteCurrentUser'));
      expect(gw.calls, isNot(contains('revokeAppleToken')));
    });

    test('chỉ Apple: không có cách nào (không đưa nút hỏng)', () async {
      final gw = FakeFirebaseAuthGateway();
      await repoOf(gw).signIn(AuthProviderKind.apple);
      expect(android(gw).reauthMethods, isEmpty);
    });
  });

  group('xóa tài khoản', () {
    test('mật khẩu: luồng cũ, không đụng nhà cung cấp', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signUpWithEmail('a@x.example', 'matkhau1');
      await r.reauthenticateWithPassword('matkhau1');
      await r.deleteAccount();
      expect(gw.calls, containsAll(['reauthenticate', 'deleteCurrentUser']));
      expect(gw.calls, isNot(contains('revokeAppleToken')));
    });

    test('Google: xác minh lại bằng nhà cung cấp rồi xóa', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.google);
      await r.reauthenticateWithProvider(AuthProviderKind.google);
      await r.deleteAccount();
      expect(gw.calls, containsAllInOrder(['reauthenticateWithCredential', 'deleteCurrentUser']));
      expect(gw.calls, isNot(contains('revokeAppleToken')));
      expect(r.currentUser, isNull);
    });

    test('Apple: thu hồi token bằng authorizationCode MỚI trước khi xóa; mã không còn giữ sau đó', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.apple);
      await r.reauthenticateWithProvider(AuthProviderKind.apple);
      await r.deleteAccount();
      expect(gw.calls, containsAllInOrder(['reauthenticateWithCredential', 'revokeAppleToken', 'deleteCurrentUser']));
      expect(gw.revokedCodes, ['auth-code-1']);
    });

    test('Apple: thu hồi lỗi → báo revokeFailed, CHƯA xóa gì; thử lại được', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.apple);
      await r.reauthenticateWithProvider(AuthProviderKind.apple);
      gw.failNextRevoke = true;
      await expectLater(r.deleteAccount(), code(AuthErrorCode.revokeFailed));
      expect(gw.calls, isNot(contains('deleteCurrentUser')));
      expect(r.currentUser, isNotNull);
      await r.deleteAccount(); // mã vẫn còn trong bộ nhớ để thử lại
      expect(gw.calls, contains('deleteCurrentUser'));
      expect(gw.revokedCodes, ['auth-code-1']); // chỉ lần thành công được ghi nhận
    });

    test('Apple: xóa tài khoản lỗi SAU khi đã thu hồi → thử lại chỉ xóa, không thu hồi lần hai', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.apple);
      await r.reauthenticateWithProvider(AuthProviderKind.apple);
      gw.failNextDelete = 'network-request-failed';
      await expectLater(r.deleteAccount(), code(AuthErrorCode.network));
      await r.deleteAccount();
      expect(gw.revokedCodes, ['auth-code-1']);
      expect(gw.calls.where((c) => c == 'deleteCurrentUser').length, 2);
    });

    test('Apple: chưa xác minh bằng Apple (không có mã) → sessionExpired, không xóa', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.apple);
      await expectLater(r.deleteAccount(), code(AuthErrorCode.sessionExpired));
      expect(gw.calls, isNot(contains('deleteCurrentUser')));
    });

    test('hủy hoặc mất mạng khi xác minh → chưa xóa gì', () async {
      final gw = FakeFirebaseAuthGateway();
      final g = FakeProviderSignIn.google(email: 'an@gmail.example');
      final r = repoOf(gw, google: g);
      await r.signIn(AuthProviderKind.google);
      g.failNext(ProviderFailure.cancelled);
      await expectLater(r.reauthenticateWithProvider(AuthProviderKind.google), code(AuthErrorCode.cancelled));
      g.failNext(ProviderFailure.network);
      await expectLater(r.reauthenticateWithProvider(AuthProviderKind.google), code(AuthErrorCode.network));
      expect(gw.calls, isNot(contains('deleteCurrentUser')));
      expect(r.currentUser, isNotNull);
    });

    test('xác minh bằng Google khác tài khoản đang đăng nhập → không cho (user-mismatch)', () async {
      final gw = FakeFirebaseAuthGateway();
      final other = FakeProviderSignIn.google(email: 'nguoi-khac@gmail.example', sub: 'sub-khac');
      final r = repoOf(gw, google: other);
      await r.signIn(AuthProviderKind.google);
      gw.addAccount('mat-khau@x.example', 'matkhau1');
      await r.signOut();
      await r.signInWithEmail('mat-khau@x.example', 'matkhau1');
      await expectLater(r.reauthenticateWithProvider(AuthProviderKind.google), code(AuthErrorCode.wrongAccount));
    });

    test('đăng xuất xóa mã thu hồi còn nhớ', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.apple);
      await r.reauthenticateWithProvider(AuthProviderKind.apple);
      await r.signOut();
      await r.signIn(AuthProviderKind.apple);
      await expectLater(r.deleteAccount(), code(AuthErrorCode.sessionExpired));
    });
  });

  group('reauthenticate của phiên (màn hết hạn)', () {
    test('đã đăng nhập bằng Google: đăng nhập lại bằng Google', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await r.signIn(AuthProviderKind.google);
      gw.expireRemotely();
      final u = await r.reauthenticate();
      expect(u.provider, AuthProviderKind.google);
    });
    test('đăng nhập bằng mật khẩu hoặc chưa từng đăng nhập: sessionExpired (về màn đăng nhập)', () async {
      final gw = FakeFirebaseAuthGateway();
      final r = repoOf(gw);
      await expectLater(r.reauthenticate(), code(AuthErrorCode.sessionExpired));
      await r.signUpWithEmail('a@x.example', 'matkhau1');
      await expectLater(r.reauthenticate(), code(AuthErrorCode.sessionExpired));
    });
  });
}

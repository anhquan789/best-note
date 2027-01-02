import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const email = 'lan.anh@example.com', pw = 'mat-khau-bi-mat';

/// Q163: đăng nhập lại bằng mật khẩu (xác minh trước khi xóa) và xóa tài khoản Firebase Auth.
void main() {
  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository repo;
  setUp(() async {
    gw = FakeFirebaseAuthGateway();
    repo = FirebaseAuthRepository(gw);
    await repo.signUpWithEmail(email, pw);
  });

  Future<void> expectCode(Future<Object?> f, AuthErrorCode code) => expectLater(f, throwsA(isA<AuthException>().having((e) => e.code, 'code', code).having((e) => e.message, 'message', isEmpty)));

  test('repository là AccountAuth', () => expect(repo, isA<AccountAuth>()));

  test('đăng nhập lại bằng mật khẩu đúng: thành công, vẫn đúng người dùng', () async {
    final id = repo.currentUser!.id;
    await repo.reauthenticateWithPassword(pw);
    expect(repo.currentUser?.id, id);
    expect(gw.calls, contains('reauthenticate'));
  });

  test('sai mật khẩu → wrongCredentials, không ném lộ mật khẩu hay email; chưa đăng nhập → sessionExpired', () async {
    await expectCode(repo.reauthenticateWithPassword('sai-roi'), AuthErrorCode.wrongCredentials);
    await repo.signOut();
    await expectCode(repo.reauthenticateWithPassword(pw), AuthErrorCode.sessionExpired);
  });

  test('xóa tài khoản: tài khoản mất, phiên mất, phát null; đăng nhập lại bằng thông tin cũ không còn được', () async {
    final events = <AuthUser?>[];
    final sub = repo.authStateChanges.listen(events.add);
    await repo.deleteAccount();
    expect(repo.currentUser, isNull);
    expect(events, [null]);
    await expectCode(repo.signInWithEmail(email, pw), AuthErrorCode.wrongCredentials);
    await sub.cancel();
  });

  test('xóa khi cần đăng nhập lại gần đây → sessionExpired (tài khoản vẫn còn, phiên vẫn còn); lỗi lạ → unknown', () async {
    gw.failNext('requires-recent-login');
    await expectCode(repo.deleteAccount(), AuthErrorCode.sessionExpired);
    expect(repo.currentUser, isNotNull);
    gw.failNextWith(StateError('lạ'));
    await expectCode(repo.deleteAccount(), AuthErrorCode.unknown);
    await repo.deleteAccount();
    expect(repo.currentUser, isNull);
  });

  test('xóa khi chưa đăng nhập → sessionExpired', () async {
    await repo.signOut();
    await expectCode(repo.deleteAccount(), AuthErrorCode.sessionExpired);
  });
}

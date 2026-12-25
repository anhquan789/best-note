import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

FirebaseAuthRepository repo(FakeFirebaseAuthGateway gw, {FakeProviderSignIn? google, FakeProviderSignIn? apple}) => FirebaseAuthRepository(gw, providers: {
      AuthProviderKind.google: google ?? FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An Nguyen'),
      AuthProviderKind.apple: apple ?? FakeProviderSignIn.apple(email: 'abc123@privaterelay.appleid.example'),
    });

void main() {
  test('Google: lấy credential từ cổng nhà cung cấp rồi đăng nhập Firebase', () async {
    final gw = FakeFirebaseAuthGateway();
    final r = repo(gw);
    final u = await r.signIn(AuthProviderKind.google);
    expect(u.provider, AuthProviderKind.google);
    expect(u.name, 'An Nguyen');
    expect(r.currentUser?.id, u.id);
    expect(gw.calls, contains('signInWithCredential'));
  });

  test('Apple lần đầu: chỉ có tên ở credential → ghi vào hồ sơ; email relay giữ nguyên, không ghi ra ngoài', () async {
    final gw = FakeFirebaseAuthGateway();
    final r = repo(gw, apple: FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example', givenName: 'Lan', familyName: 'Tran'));
    final u = await r.signIn(AuthProviderKind.apple);
    expect(u.provider, AuthProviderKind.apple);
    expect(u.name, 'Lan Tran');
    expect(gw.calls, contains('updateDisplayName'));
  });

  test('Apple lần sau: không có tên → không ghi đè tên đã có', () async {
    final gw = FakeFirebaseAuthGateway();
    await repo(gw, apple: FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example', givenName: 'Lan', familyName: 'Tran')).signIn(AuthProviderKind.apple);
    gw.calls.clear();
    final u = await repo(gw, apple: FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example')).signIn(AuthProviderKind.apple);
    expect(u.name, 'Lan Tran');
    expect(gw.calls, isNot(contains('updateDisplayName')));
  });

  test('người dùng hủy → AuthErrorCode.cancelled, không gọi Firebase', () async {
    final gw = FakeFirebaseAuthGateway();
    final p = FakeProviderSignIn.google(email: 'a@x.example')..failNext(ProviderFailure.cancelled);
    await expectLater(repo(gw, google: p).signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.cancelled)));
    expect(gw.calls, isEmpty);
  });

  test('mất mạng ở nhà cung cấp và ở Firebase đều thành network', () async {
    final gw = FakeFirebaseAuthGateway();
    final p = FakeProviderSignIn.google(email: 'a@x.example')..failNext(ProviderFailure.network);
    await expectLater(repo(gw, google: p).signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.network)));
    gw.failNext('network-request-failed');
    await expectLater(repo(gw).signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.network)));
  });

  test('thiếu cấu hình (không khả dụng hoặc lỗi cấu hình) → notConfigured, không dùng bản giả âm thầm', () async {
    final gw = FakeFirebaseAuthGateway();
    final unavailable = FirebaseAuthRepository(gw, providers: {AuthProviderKind.apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.notConfigured)});
    await expectLater(unavailable.signIn(AuthProviderKind.apple), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.notConfigured)));
    await expectLater(unavailable.signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.notConfigured)));
    final p = FakeProviderSignIn.google(email: 'a@x.example')..failNext(ProviderFailure.notConfigured);
    await expectLater(repo(gw, google: p).signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.notConfigured)));
    expect(gw.calls, isEmpty);
  });

  test('email đã có tài khoản mật khẩu → account-exists… có kiểu; đăng nhập bằng cách cũ xong thì tự liên kết', () async {
    final gw = FakeFirebaseAuthGateway()..addAccount('an@gmail.example', 'matkhau1');
    final r = repo(gw);
    await expectLater(r.signIn(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.accountExistsWithDifferentCredential)));
    expect(r.currentUser, isNull);
    expect(r.hasPendingLink, isTrue);
    final u = await r.signInWithEmail('an@gmail.example', 'matkhau1');
    expect(gw.calls, contains('linkCredential'));
    expect(r.hasPendingLink, isFalse);
    expect(gw.linkedProviders(u.id), containsAll(['password', 'google.com']));
    // Lần sau Google vào đúng cùng uid.
    await r.signOut();
    final again = await r.signIn(AuthProviderKind.google);
    expect(again.id, u.id);
  });

  test('liên kết thủ công khi đã đăng nhập: cùng uid có nhiều nhà cung cấp', () async {
    final gw = FakeFirebaseAuthGateway()..addAccount('an@gmail.example', 'matkhau1');
    final r = repo(gw);
    final u = await r.signInWithEmail('an@gmail.example', 'matkhau1');
    await r.linkProvider(AuthProviderKind.google);
    expect(gw.linkedProviders(u.id), containsAll(['password', 'google.com']));
    expect(r.currentUser?.id, u.id);
  });

  test('liên kết credential đang thuộc uid khác → accountExistsWithDifferentCredential', () async {
    final gw = FakeFirebaseAuthGateway();
    await repo(gw).signIn(AuthProviderKind.google); // uid-1 giữ Google này
    await repo(gw).signOut();
    gw.addAccount('khac@x.example', 'matkhau1');
    final r = repo(gw);
    await r.signInWithEmail('khac@x.example', 'matkhau1');
    await expectLater(r.linkProvider(AuthProviderKind.google), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.accountExistsWithDifferentCredential)));
  });

  test('lỗi chứa email không lọt ra ngoài thông điệp', () async {
    final gw = FakeFirebaseAuthGateway()..failNextWith(const AuthGatewayExceptionStub());
    try {
      await repo(gw).signIn(AuthProviderKind.google);
      fail('phải ném');
    } on AuthException catch (e) {
      expect(e.message, isEmpty);
    }
  });
}

class AuthGatewayExceptionStub implements Exception {
  const AuthGatewayExceptionStub();
  @override
  String toString() => 'an@gmail.example';

  test('đăng xuất gọi signOut của từng nhà cung cấp; lỗi ở đó không chặn đăng xuất', () async {
    final gw = FakeFirebaseAuthGateway();
    final g = FakeProviderSignIn.google(email: 'an@gmail.example');
    final a = FakeProviderSignIn.apple(email: 'x@privaterelay.appleid.example');
    final r = repo(gw, google: g, apple: a);
    await r.signIn(AuthProviderKind.google);
    g.signOutError = StateError('sdk');
    await r.signOut();
    expect(g.signOuts, 1);
    expect(a.signOuts, 1);
    expect(r.currentUser, isNull);
  });
}

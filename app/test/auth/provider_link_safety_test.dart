import 'dart:convert';

import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Credential không kèm email (nhà cung cấp không cho biết): không bao giờ được tự gắn.
class _NoEmail implements ProviderSignIn {
  @override
  AuthProviderKind get kind => AuthProviderKind.google;
  @override
  ProviderAvailability get availability => const ProviderAvailability.available();
  @override
  Future<ProviderCredential> obtain() async => ProviderCredential(kind: kind, idToken: jsonEncode({'sub': 's-x', 'email': 'an@gmail.example', 'email_verified': true}));
  @override
  Future<void> signOut() async {}
}

/// Review #561 (Q197): credential chờ liên kết chỉ gắn vào đúng tài khoản cùng email; tên không làm hỏng đăng nhập.
void main() {
  var t = DateTime.utc(2026, 12, 1, 9);
  setUp(() => t = DateTime.utc(2026, 12, 1, 9));

  FirebaseAuthRepository repo(FakeFirebaseAuthGateway gw, {ProviderSignIn? google, FakeProviderSignIn? apple, void Function(String uid, String name)? remember}) => FirebaseAuthRepository(
        gw,
        now: () => t,
        rememberProfileName: remember == null ? null : (uid, name) async => remember(uid, name),
        providers: {
          AuthProviderKind.google: google ?? FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An Nguyen'),
          AuthProviderKind.apple: apple ?? FakeProviderSignIn.apple(email: 'abc123@privaterelay.appleid.example'),
        },
      );

  Future<FirebaseAuthRepository> aTriedGoogle(FakeFirebaseAuthGateway gw, {ProviderSignIn? google}) async {
    gw
      ..addAccount('an@gmail.example', 'matkhau1')
      ..addAccount('b@x.example', 'matkhau2');
    final r = repo(gw, google: google);
    await expectLater(r.signIn(AuthProviderKind.google), throwsA(isA<AuthException>()));
    expect(r.hasPendingLink, isTrue);
    return r;
  }

  test('A thử Google bị báo trùng email rồi bỏ đi; B đăng nhập email khác trên cùng máy: Google của A KHÔNG được gắn vào B', () async {
    final gw = FakeFirebaseAuthGateway();
    final r = await aTriedGoogle(gw);
    final b = await r.signInWithEmail('b@x.example', 'matkhau2');
    expect(gw.calls, isNot(contains('linkCredential')));
    expect(gw.linkedProviders(b.id), isNot(contains('google.com')));
    expect(r.hasPendingLink, isFalse, reason: 'credential chờ bị bỏ');
  });

  test('cùng email (khác hoa thường, thừa khoảng trắng) thì vẫn tự gắn', () async {
    final gw = FakeFirebaseAuthGateway();
    final r = await aTriedGoogle(gw);
    final u = await r.signInWithEmail('  AN@Gmail.Example ', 'matkhau1');
    expect(gw.linkedProviders(u.id), containsAll(['password', 'google.com']));
  });

  test('credential không biết email: không tự gắn, kể cả khi đăng nhập đúng tài khoản trùng', () async {
    final gw = FakeFirebaseAuthGateway();
    final r = await aTriedGoogle(gw, google: _NoEmail());
    await r.signInWithEmail('an@gmail.example', 'matkhau1');
    expect(gw.calls, isNot(contains('linkCredential')));
    expect(r.hasPendingLink, isFalse);
  });

  test('credential chờ bị bỏ khi đăng xuất, đăng ký, đăng nhập bằng nhà cung cấp khác, và sau 5 phút', () async {
    for (final how in ['signOut', 'signUp', 'apple', 'ttl']) {
      final gw = FakeFirebaseAuthGateway();
      final r = await aTriedGoogle(gw);
      switch (how) {
        case 'signOut':
          await r.signOut();
        case 'signUp':
          await r.signUpWithEmail('moi@x.example', 'matkhau3');
        case 'apple':
          await r.signIn(AuthProviderKind.apple);
        case 'ttl':
          t = t.add(const Duration(minutes: 6));
      }
      expect(r.hasPendingLink, isFalse, reason: how);
      if (how == 'ttl') {
        await r.signInWithEmail('an@gmail.example', 'matkhau1');
        expect(gw.calls, isNot(contains('linkCredential')), reason: 'quá hạn thì không gắn');
      }
    }
  });

  test('ghi tên lỗi (mất mạng) không làm đăng nhập thất bại: có phiên, tên được nhớ để tự đẩy lại', () async {
    final gw = FakeFirebaseAuthGateway()..failDisplayNameNext();
    final saved = <String>[];
    final r = repo(gw, apple: FakeProviderSignIn.apple(email: 'x@privaterelay.appleid.example', givenName: 'Lan', familyName: 'Tran'), remember: (uid, n) => saved.add('$uid|$n'));
    final u = await r.signIn(AuthProviderKind.apple);
    expect(r.currentUser?.id, u.id);
    expect(saved, ['${u.id}|Lan Tran']);
  });
}

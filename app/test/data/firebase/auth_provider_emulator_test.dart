@Tags(['emulator'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_auth.dart';

/// Credential giả của Google/Apple đổi được sang phiên Firebase trên Auth Emulator, và cùng một email/nhà cung cấp cho cùng một uid.
/// Chạy: `cd firebase && firebase emulators:exec --only auth --project demo-best-note "cd ../app && flutter test --tags emulator test/data/firebase/auth_provider_emulator_test.dart"`.
void main() {
  final skip = authEmulatorSkipReason;
  late EmulatorAuthRest rest;
  setUp(() => rest = EmulatorAuthRest());
  tearDown(() => rest.close());

  Map<String, Object?> claims(String sub, String email, {String? name}) => {'sub': sub, 'email': email, 'email_verified': true, if (name != null) 'display_name': name};

  test('Google giả: đăng nhập lần đầu tạo uid, lần sau cùng uid', () async {
    final a = await rest.signInWithIdp(providerId: 'google.com', claims: claims('g-1', 'an@gmail.example', name: 'An'));
    expect(a['isNewUser'], isTrue);
    expect(a['providerId'], 'google.com');
    final b = await rest.signInWithIdp(providerId: 'google.com', claims: claims('g-1', 'an@gmail.example'));
    expect(b['localId'], a['localId']);
    expect(b['isNewUser'], isNot(true));
  }, skip: skip);

  test('Apple giả với email ẩn (private relay): đăng nhập được, email relay là email của tài khoản', () async {
    final r = await rest.signInWithIdp(providerId: 'apple.com', claims: claims('a-1', 'abc123@privaterelay.appleid.example'));
    expect(r['email'], 'abc123@privaterelay.appleid.example');
    expect(r['providerId'], 'apple.com');
  }, skip: skip);

  test('email đã có tài khoản mật khẩu: Emulator tạo/gộp theo cấu hình; liên kết thủ công thêm nhà cung cấp vào cùng uid', () async {
    final signUp = await rest.signUpWithPassword('lien-ket@x.example', 'matkhau123');
    final uid = signUp['localId'] as String;
    final linked = await rest.linkIdp(idToken: signUp['idToken'] as String, providerId: 'google.com', claims: claims('g-link', 'lien-ket@x.example'));
    expect(linked['localId'], uid);
    final info = await rest.lookup(linked['idToken'] as String);
    final providers = ((info['users'] as List).first as Map)['providerUserInfo'] as List;
    expect(providers.map((p) => (p as Map)['providerId']), containsAll(['password', 'google.com']));
  }, skip: skip);

  test('credential Google đã gắn với uid khác: không cho liên kết', () async {
    await rest.signInWithIdp(providerId: 'google.com', claims: claims('g-owner', 'chu@x.example'));
    final other = await rest.signUpWithPassword('nguoi-khac@x.example', 'matkhau123');
    await expectLater(
      rest.linkIdp(idToken: other['idToken'] as String, providerId: 'google.com', claims: claims('g-owner', 'chu@x.example')),
      throwsA(isA<EmulatorAuthError>()),
    );
  }, skip: skip);
}

import 'dart:convert';

import 'package:best_note/data/auth/apple_provider_sign_in.dart';
import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAppleClient implements AppleSignInClient {
  bool available = true;
  Object? error;
  String? token = 'apple-id-token';
  String? given = 'Lan', family = 'Tran', mail = 'x1@privaterelay.appleid.example', code = 'auth-code-9';
  final hashedNonces = <String>[];
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<AppleAuthorization> authorize({required String hashedNonce}) async {
    hashedNonces.add(hashedNonce);
    final e = error;
    if (e != null) throw e;
    return AppleAuthorization(idToken: token, givenName: given, familyName: family, email: mail, authorizationCode: code);
  }
}

AppleProviderSignIn make(FakeAppleClient c, {AppleTarget target = AppleTarget.ios}) => AppleProviderSignIn(client: c, target: target);

void main() {
  test('chỉ iOS (lát 3): nền tảng khác → platformUnsupported', () {
    expect(make(FakeAppleClient()).availability.isAvailable, isTrue);
    expect(make(FakeAppleClient(), target: AppleTarget.other).availability.unavailableReason, ProviderUnavailableReason.platformUnsupported);
  });

  test('nonce: gửi cho Apple bản băm SHA-256, trả rawNonce cho Firebase; mỗi lần một nonce mới', () async {
    final c = FakeAppleClient();
    final p = make(c);
    final a = await p.obtain();
    final b = await p.obtain();
    expect(a.rawNonce, isNotEmpty);
    expect(a.rawNonce!.length, greaterThanOrEqualTo(32));
    expect(c.hashedNonces[0], sha256.convert(utf8.encode(a.rawNonce!)).toString());
    expect(c.hashedNonces[1], sha256.convert(utf8.encode(b.rawNonce!)).toString());
    expect(a.rawNonce, isNot(b.rawNonce));
  });

  test('credential mang idToken và tên (chỉ có lần đầu)', () async {
    final c = FakeAppleClient();
    final cred = await make(c).obtain();
    expect(cred.kind, AuthProviderKind.apple);
    expect(cred.idToken, 'apple-id-token');
    expect(cred.fullName, 'Lan Tran');
    c..given = null..family = null;
    expect((await make(c).obtain()).fullName, isNull);
  });

  test('credential mang email (chỉ để liên kết đúng tài khoản cùng email) và authorizationCode (để thu hồi khi xóa tài khoản)', () async {
    final cred = await make(FakeAppleClient()).obtain();
    expect(cred.email, 'x1@privaterelay.appleid.example');
    expect(cred.authorizationCode, 'auth-code-9');
  });

  test('signOut của Apple không làm gì và không lỗi (Apple không có phiên SDK để đăng xuất)', () async {
    await make(FakeAppleClient()).signOut();
  });

  test('không có idToken → failed', () async {
    final c = FakeAppleClient()..token = null;
    await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((e) => e.failure, 'failure', ProviderFailure.failed)));
  });

  test('máy không có Sign in with Apple (isAvailable false) → notConfigured, không gọi SDK', () async {
    final c = FakeAppleClient()..available = false;
    await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((e) => e.failure, 'failure', ProviderFailure.notConfigured)));
    expect(c.hashedNonces, isEmpty);
  });

  test('nền tảng khác: obtain từ chối notConfigured', () async {
    await expectLater(make(FakeAppleClient(), target: AppleTarget.other).obtain(), throwsA(isA<ProviderSignInException>().having((e) => e.failure, 'failure', ProviderFailure.notConfigured)));
  });

  group('ánh xạ lỗi SDK', () {
    const table = {
      AppleSignInFailureKind.canceled: ProviderFailure.cancelled,
      AppleSignInFailureKind.notHandled: ProviderFailure.notConfigured,
      AppleSignInFailureKind.notInteractive: ProviderFailure.cancelled,
      AppleSignInFailureKind.network: ProviderFailure.network,
      AppleSignInFailureKind.other: ProviderFailure.failed,
    };
    for (final e in table.entries) {
      test('${e.key.name} → ${e.value.name}', () async {
        final c = FakeAppleClient()..error = AppleSignInFailure(e.key);
        await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((x) => x.failure, 'failure', e.value)));
      });
    }
    test('lỗi lạ → failed', () async {
      final c = FakeAppleClient()..error = StateError('boom');
      await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((x) => x.failure, 'failure', ProviderFailure.failed)));
    });
  });
}

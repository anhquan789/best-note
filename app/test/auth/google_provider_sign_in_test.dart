import 'package:best_note/data/auth/google_provider_sign_in.dart';
import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeGoogleClient implements GoogleSignInClient {
  Object? error, initError;
  String? token = 'id-token-1';
  String? email = 'an@gmail.example';
  final inits = <(String?, String?)>[];
  int calls = 0, signOuts = 0;
  @override
  bool get supportsInteractiveSignIn => true;
  @override
  Future<void> initialize({String? clientId, String? serverClientId}) async {
    inits.add((clientId, serverClientId));
    final e = initError;
    if (e != null) {
      initError = null;
      throw e;
    }
  }

  @override
  Future<void> signOut() async => signOuts++;
  @override
  Future<GoogleAuthResult> authenticate() async {
    calls++;
    final e = error;
    if (e != null) throw e;
    return GoogleAuthResult(idToken: token, email: email);
  }
}

GoogleProviderSignIn make(FakeGoogleClient c, {GoogleTarget target = GoogleTarget.ios, String? ios = 'ios-id', String? server}) =>
    GoogleProviderSignIn(client: c, target: target, iosClientId: ios, serverClientId: server);

void main() {
  test('hủy rồi thử lại: initialize chỉ gọi MỘT lần (tài liệu google_sign_in 7.x)', () async {
    final c = FakeGoogleClient()..error = const GoogleSignInFailure(GoogleSignInFailureKind.canceled);
    final p = make(c);
    await expectLater(p.obtain(), throwsA(isA<ProviderSignInException>()));
    c.error = null;
    await p.obtain();
    expect(c.inits.length, 1);
  });

  test('chính initialize lỗi thì lần sau khởi tạo lại', () async {
    final c = FakeGoogleClient()..initError = StateError('init');
    final p = make(c);
    await expectLater(p.obtain(), throwsA(isA<ProviderSignInException>()));
    await p.obtain();
    expect(c.inits.length, 2);
  });

  test('credential mang email của tài khoản Google (để liên kết đúng tài khoản cùng email)', () async {
    final cred = await make(FakeGoogleClient()).obtain();
    expect(cred.email, 'an@gmail.example');
  });

  test('signOut của nhà cung cấp gọi signOut của SDK; chưa khởi tạo thì không làm gì và không lỗi', () async {
    final c = FakeGoogleClient();
    final p = make(c);
    await p.signOut();
    expect(c.signOuts, 0);
    await p.obtain();
    await p.signOut();
    expect(c.signOuts, 1);
  });

  test('iOS có iosClientId: khả dụng; thiếu: notConfigured', () {
    expect(make(FakeGoogleClient()).availability.isAvailable, isTrue);
    expect(make(FakeGoogleClient(), ios: null).availability.unavailableReason, ProviderUnavailableReason.notConfigured);
    expect(make(FakeGoogleClient(), ios: '').availability.unavailableReason, ProviderUnavailableReason.notConfigured);
  });

  test('Android: cần serverClientId (client web); chưa có thì notConfigured, có thì khả dụng', () {
    expect(make(FakeGoogleClient(), target: GoogleTarget.android).availability.unavailableReason, ProviderUnavailableReason.notConfigured);
    expect(make(FakeGoogleClient(), target: GoogleTarget.android, server: 'web-id').availability.isAvailable, isTrue);
  });

  test('nền tảng khác (web, máy tính) hoặc SDK không hỗ trợ: platformUnsupported', () {
    expect(make(FakeGoogleClient(), target: GoogleTarget.other).availability.unavailableReason, ProviderUnavailableReason.platformUnsupported);
  });

  test('obtain: khởi tạo SDK đúng một lần với clientId/serverClientId, trả credential có idToken', () async {
    final c = FakeGoogleClient();
    final p = make(c, server: 'web-id');
    final a = await p.obtain();
    await p.obtain();
    expect(c.inits, [('ios-id', 'web-id')]);
    expect(a.kind, AuthProviderKind.google);
    expect(a.idToken, 'id-token-1');
  });

  test('không lấy được idToken → failed', () async {
    final c = FakeGoogleClient()..token = null;
    await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((e) => e.failure, 'failure', ProviderFailure.failed)));
  });

  test('không khả dụng thì obtain từ chối notConfigured và không gọi SDK', () async {
    final c = FakeGoogleClient();
    await expectLater(make(c, ios: null).obtain(), throwsA(isA<ProviderSignInException>().having((e) => e.failure, 'failure', ProviderFailure.notConfigured)));
    expect(c.calls, 0);
  });

  group('ánh xạ lỗi SDK', () {
    const table = {
      GoogleSignInFailureKind.canceled: ProviderFailure.cancelled,
      GoogleSignInFailureKind.interrupted: ProviderFailure.cancelled,
      GoogleSignInFailureKind.clientConfiguration: ProviderFailure.notConfigured,
      GoogleSignInFailureKind.providerConfiguration: ProviderFailure.notConfigured,
      GoogleSignInFailureKind.network: ProviderFailure.network,
      GoogleSignInFailureKind.other: ProviderFailure.failed,
    };
    for (final e in table.entries) {
      test('${e.key.name} → ${e.value.name}', () async {
        final c = FakeGoogleClient()..error = GoogleSignInFailure(e.key);
        await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((x) => x.failure, 'failure', e.value)));
      });
    }
    test('lỗi lạ → failed', () async {
      final c = FakeGoogleClient()..error = StateError('boom');
      await expectLater(make(c).obtain(), throwsA(isA<ProviderSignInException>().having((x) => x.failure, 'failure', ProviderFailure.failed)));
    });
  });
}

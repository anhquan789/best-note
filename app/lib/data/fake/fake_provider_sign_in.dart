import 'dart:convert';

import '../auth/provider_sign_in.dart';
import '../repositories/auth_repository.dart';

/// Nhà cung cấp giả cho test. [idToken] là JSON `{"sub","email","display_name"}`, đúng dạng Firebase Auth Emulator chấp nhận,
/// nên cùng credential dùng được với cổng giả và với Emulator thật.
class FakeProviderSignIn implements ProviderSignIn {
  FakeProviderSignIn.google({required this.email, String? name, this.sub})
      : kind = AuthProviderKind.google,
        displayName = name,
        givenName = null,
        familyName = null;
  FakeProviderSignIn.apple({required this.email, this.givenName, this.familyName, this.sub, this.authorizationCode})
      : kind = AuthProviderKind.apple,
        displayName = null;

  @override
  final AuthProviderKind kind;
  final String email;
  final String? displayName, givenName, familyName, sub;

  /// Apple: mã thu hồi giả (mỗi lần xin cấp mới).
  String? authorizationCode;
  ProviderFailure? _next;
  int calls = 0, signOuts = 0;

  /// Lần signOut kế tiếp ném lỗi này (kiểm lỗi ở SDK không chặn đăng xuất).
  Object? signOutError;

  @override
  Future<void> signOut() async {
    signOuts++;
    final e = signOutError;
    if (e != null) {
      signOutError = null;
      throw e;
    }
  }

  void failNext(ProviderFailure f) => _next = f;

  @override
  ProviderAvailability get availability => const ProviderAvailability.available();

  @override
  Future<ProviderCredential> obtain() async {
    calls++;
    final f = _next;
    if (f != null) {
      _next = null;
      throw ProviderSignInException(f);
    }
    final token = jsonEncode({'sub': sub ?? 'sub-${kind.name}-$email', 'email': email, 'email_verified': true, if (displayName != null) 'display_name': displayName});
    return ProviderCredential(kind: kind, idToken: token, rawNonce: kind == AuthProviderKind.apple ? 'nonce' : null, givenName: givenName, familyName: familyName, email: email, authorizationCode: kind == AuthProviderKind.apple ? authorizationCode : null);
  }
}

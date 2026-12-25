// coverage:ignore-file
// Lớp mỏng duy nhất gọi `sign_in_with_apple` (cần iOS thật); logic nằm ở `apple_provider_sign_in.dart`.
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'apple_provider_sign_in.dart';

class PluginAppleSignInClient implements AppleSignInClient {
  @override
  Future<bool> isAvailable() => SignInWithApple.isAvailable();

  @override
  Future<AppleAuthorization> authorize({required String hashedNonce}) async {
    try {
      final c = await SignInWithApple.getAppleIDCredential(scopes: const [AppleIDAuthorizationScopes.fullName, AppleIDAuthorizationScopes.email], nonce: hashedNonce);
      return AppleAuthorization(idToken: c.identityToken, givenName: c.givenName, familyName: c.familyName, email: c.email, authorizationCode: c.authorizationCode);
    } on SignInWithAppleAuthorizationException catch (e) {
      throw AppleSignInFailure(switch (e.code) {
        AuthorizationErrorCode.canceled => AppleSignInFailureKind.canceled,
        AuthorizationErrorCode.notInteractive => AppleSignInFailureKind.notInteractive,
        AuthorizationErrorCode.notHandled => AppleSignInFailureKind.notHandled,
        _ => AppleSignInFailureKind.other,
      });
    }
  }
}

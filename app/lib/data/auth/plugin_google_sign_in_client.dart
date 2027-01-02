// coverage:ignore-file
// Lớp mỏng duy nhất gọi `google_sign_in` (cần nền tảng thật, không chạy được trong test); logic nằm ở `google_provider_sign_in.dart`.
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';

import 'google_provider_sign_in.dart';

class PluginGoogleSignInClient implements GoogleSignInClient {
  GoogleSignIn get _g => GoogleSignIn.instance;

  @override
  bool get supportsInteractiveSignIn => _g.supportsAuthenticate();

  @override
  Future<void> initialize({String? clientId, String? serverClientId}) => _g.initialize(clientId: clientId, serverClientId: serverClientId);

  @override
  Future<void> signOut() => _g.signOut();

  @override
  Future<GoogleAuthResult> authenticate() async {
    try {
      final account = await _g.authenticate();
      return GoogleAuthResult(idToken: account.authentication.idToken, email: account.email);
    } on GoogleSignInException catch (e) {
      throw GoogleSignInFailure(switch (e.code) {
        GoogleSignInExceptionCode.canceled => GoogleSignInFailureKind.canceled,
        GoogleSignInExceptionCode.interrupted => GoogleSignInFailureKind.interrupted,
        GoogleSignInExceptionCode.clientConfigurationError => GoogleSignInFailureKind.clientConfiguration,
        GoogleSignInExceptionCode.providerConfigurationError => GoogleSignInFailureKind.providerConfiguration,
        _ => GoogleSignInFailureKind.other,
      });
    } on PlatformException catch (e) {
      throw GoogleSignInFailure(e.code == 'network_error' ? GoogleSignInFailureKind.network : GoogleSignInFailureKind.other);
    }
  }
}

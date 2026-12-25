import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../repositories/auth_repository.dart';
import 'provider_sign_in.dart';

/// Lát 3 chỉ iOS; Android và web để sau (cần Services ID + khóa, xem docs/AUTH-PROVIDERS.md).
enum AppleTarget { ios, other }

enum AppleSignInFailureKind { canceled, notHandled, notInteractive, network, other }

class AppleSignInFailure implements Exception {
  const AppleSignInFailure(this.kind);
  final AppleSignInFailureKind kind;
  @override
  String toString() => 'AppleSignInFailure(${kind.name})';
}

/// Kết quả Apple trả. Tên và email chỉ có ở LẦN ĐẦU cấp quyền. Email chỉ để đối chiếu khi liên kết tài khoản (trong bộ nhớ, không lưu, không log);
/// [authorizationCode] dùng một lần để thu hồi token khi xóa tài khoản (không lưu, không log).
class AppleAuthorization {
  const AppleAuthorization({this.idToken, this.givenName, this.familyName, this.email, this.authorizationCode});
  final String? idToken, givenName, familyName, email, authorizationCode;
}

/// Lớp mỏng quanh `sign_in_with_apple` (bản thật: `PluginAppleSignInClient`). Lỗi chỉ ném [AppleSignInFailure].
abstract class AppleSignInClient {
  Future<bool> isAvailable();

  /// [hashedNonce]: SHA-256 (hex) của nonce gốc, Apple nhúng vào idToken.
  Future<AppleAuthorization> authorize({required String hashedNonce});
}

/// Đăng nhập Apple có nonce: mỗi lần tạo nonce gốc ngẫu nhiên, gửi bản băm cho Apple, đưa nonce gốc cho Firebase đối chiếu (chống phát lại).
class AppleProviderSignIn implements ProviderSignIn {
  AppleProviderSignIn({required this.client, required this.target, Random? random}) : _random = random ?? Random.secure();
  final AppleSignInClient client;
  final AppleTarget target;
  final Random _random;

  @override
  AuthProviderKind get kind => AuthProviderKind.apple;

  @override
  ProviderAvailability get availability =>
      target == AppleTarget.ios ? const ProviderAvailability.available() : const ProviderAvailability.unavailable(ProviderUnavailableReason.platformUnsupported);

  String _newNonce() {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  @override
  Future<void> signOut() async {} // Apple không có phiên SDK; đăng xuất Firebase là đủ

  @override
  Future<ProviderCredential> obtain() async {
    if (!availability.isAvailable) throw const ProviderSignInException(ProviderFailure.notConfigured);
    try {
      // Máy không bật được Sign in with Apple (iOS cũ, chưa đăng nhập iCloud…): coi như chưa cấu hình để nút nêu lý do.
      if (!await client.isAvailable()) throw const ProviderSignInException(ProviderFailure.notConfigured);
      final raw = _newNonce();
      final a = await client.authorize(hashedNonce: sha256.convert(utf8.encode(raw)).toString());
      final token = a.idToken;
      if (token == null || token.isEmpty) throw const ProviderSignInException(ProviderFailure.failed);
      return ProviderCredential(kind: AuthProviderKind.apple, idToken: token, rawNonce: raw, givenName: a.givenName, familyName: a.familyName, email: a.email, authorizationCode: a.authorizationCode);
    } on ProviderSignInException {
      rethrow;
    } on AppleSignInFailure catch (e) {
      throw ProviderSignInException(switch (e.kind) {
        AppleSignInFailureKind.canceled || AppleSignInFailureKind.notInteractive => ProviderFailure.cancelled,
        AppleSignInFailureKind.notHandled => ProviderFailure.notConfigured,
        AppleSignInFailureKind.network => ProviderFailure.network,
        AppleSignInFailureKind.other => ProviderFailure.failed,
      });
    } catch (_) {
      throw const ProviderSignInException(ProviderFailure.failed);
    }
  }
}

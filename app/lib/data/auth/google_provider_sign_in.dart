import '../repositories/auth_repository.dart';
import 'provider_sign_in.dart';

/// Nền tảng chạy app, rút gọn cho việc chọn cấu hình Google.
enum GoogleTarget { ios, android, other }

/// Loại lỗi của SDK Google, đã tách khỏi kiểu của plugin để test được.
enum GoogleSignInFailureKind { canceled, interrupted, clientConfiguration, providerConfiguration, network, other }

class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.kind);
  final GoogleSignInFailureKind kind;
  @override
  String toString() => 'GoogleSignInFailure(${kind.name})';
}

/// Lớp mỏng quanh `google_sign_in` (bản thật: `PluginGoogleSignInClient`). Lỗi chỉ ném [GoogleSignInFailure].
abstract class GoogleSignInClient {
  /// SDK có hỗ trợ đăng nhập tương tác trên nền tảng này.
  bool get supportsInteractiveSignIn;
  Future<void> initialize({String? clientId, String? serverClientId});

  /// Mở cửa sổ đăng nhập; trả idToken (null nếu SDK không cấp) và email của tài khoản Google.
  Future<GoogleAuthResult> authenticate();

  /// Đăng xuất khỏi SDK (chỉ gọi sau `initialize`).
  Future<void> signOut();
}

class GoogleAuthResult {
  const GoogleAuthResult({this.idToken, this.email});
  final String? idToken, email;
}

/// Đăng nhập Google. Cấu hình:
/// - **iOS:** `iosClientId` của `firebase_options_<flavor>.dart` (đồng thời URL scheme đảo ngược trong Info.plist theo flavor).
/// - **Android:** `serverClientId` = OAuth client loại **Web** của project (mặc định theo flavor ở `google_config.dart`, ghi đè bằng `--dart-define=GOOGLE_SERVER_CLIENT_ID`). Cần cả SHA-1 đã đăng ký.
///   `androidClientId` trong firebase_options KHÔNG dùng ở đây (client Android không phải `serverClientId`).
/// Thiếu cấu hình → [ProviderUnavailableReason.notConfigured] (nút nêu lý do, không đăng nhập giả).
class GoogleProviderSignIn implements ProviderSignIn {
  GoogleProviderSignIn({required this.client, required this.target, this.iosClientId, this.serverClientId});
  final GoogleSignInClient client;
  final GoogleTarget target;
  final String? iosClientId, serverClientId;
  Future<void>? _init;

  static bool _has(String? s) => s != null && s.trim().isNotEmpty;

  @override
  AuthProviderKind get kind => AuthProviderKind.google;

  @override
  ProviderAvailability get availability {
    if (target == GoogleTarget.other || !client.supportsInteractiveSignIn) return const ProviderAvailability.unavailable(ProviderUnavailableReason.platformUnsupported);
    final ok = target == GoogleTarget.ios ? _has(iosClientId) : _has(serverClientId);
    return ok ? const ProviderAvailability.available() : const ProviderAvailability.unavailable(ProviderUnavailableReason.notConfigured);
  }

  @override
  Future<ProviderCredential> obtain() async {
    if (!availability.isAvailable) throw const ProviderSignInException(ProviderFailure.notConfigured);
    try {
      await _ensureInitialized();
      final r = await client.authenticate();
      final token = r.idToken;
      if (token == null || token.isEmpty) throw const ProviderSignInException(ProviderFailure.failed);
      return ProviderCredential(kind: AuthProviderKind.google, idToken: token, email: r.email);
    } on ProviderSignInException {
      rethrow;
    } on GoogleSignInFailure catch (e) {
      throw ProviderSignInException(switch (e.kind) {
        GoogleSignInFailureKind.canceled || GoogleSignInFailureKind.interrupted => ProviderFailure.cancelled,
        GoogleSignInFailureKind.clientConfiguration || GoogleSignInFailureKind.providerConfiguration => ProviderFailure.notConfigured,
        GoogleSignInFailureKind.network => ProviderFailure.network,
        GoogleSignInFailureKind.other => ProviderFailure.failed,
      });
    } catch (_) {
      throw const ProviderSignInException(ProviderFailure.failed);
    }
  }

  /// `initialize` của google_sign_in 7.x chỉ được gọi MỘT lần: hủy hay lỗi lúc đăng nhập KHÔNG đặt lại; chỉ khi chính `initialize` lỗi mới cho khởi tạo lại.
  Future<void> _ensureInitialized() async {
    final f = _init ??= client.initialize(clientId: _has(iosClientId) ? iosClientId : null, serverClientId: _has(serverClientId) ? serverClientId : null);
    try {
      await f;
    } catch (_) {
      _init = null;
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    if (_init == null) return; // chưa từng dùng SDK
    try {
      await client.signOut();
    } catch (_) {}
  }
}

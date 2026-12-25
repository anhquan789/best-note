import '../auth/provider_sign_in.dart';
import '../repositories/auth_repository.dart';

/// Người dùng như cổng Firebase Auth báo về (không lộ kiểu của `firebase_auth` ra ngoài lớp mỏng).
class AuthGatewayUser {
  const AuthGatewayUser({required this.id, required this.email, this.displayName, this.providerId = 'password'});
  final String id, email;
  final String? displayName;

  /// Nhà cung cấp của LẦN đăng nhập này: `password`, `google.com`, `apple.com`.
  final String providerId;
}

/// Lỗi của cổng: [code] là mã của Firebase (`wrong-password`, ...). [message] có thể chứa email, nên KHÔNG được chuyển ra ngoài repository.
class AuthGatewayException implements Exception {
  const AuthGatewayException(this.code, [this.message]);
  final String code;
  final String? message;
}

/// Cổng mỏng tới Firebase Auth (bản thật: `PluginFirebaseAuthGateway`), để logic đăng nhập test được không cần mạng.
abstract class FirebaseAuthGateway {
  /// Người dùng đang đăng nhập (phiên khôi phục từ lần mở trước có ngay sau khi khởi tạo Firebase).
  AuthGatewayUser? get currentUser;

  /// Phát khi người dùng đổi (đăng nhập, đăng xuất, phiên bị hủy); có thể phát giá trị hiện tại lúc đầu.
  Stream<AuthGatewayUser?> get userChanges;
  Future<AuthGatewayUser> signUp(String email, String password);
  Future<AuthGatewayUser> signIn(String email, String password);
  Future<void> signOut();

  /// Đổi credential của nhà cung cấp sang phiên Firebase. Email đã thuộc tài khoản khác phương thức → `account-exists-with-different-credential`.
  Future<AuthGatewayUser> signInWithCredential(ProviderCredential credential);

  /// Liên kết credential vào người dùng hiện tại. Đã thuộc uid khác → `credential-already-in-use`. Chưa đăng nhập → `no-current-user`.
  Future<void> linkCredential(ProviderCredential credential);
  Future<void> sendPasswordReset(String email);

  /// Đăng nhập lại người dùng hiện tại bằng mật khẩu (không đổi phiên). Chưa đăng nhập → mã `no-current-user`.
  Future<void> reauthenticate(String password);

  /// Nhà cung cấp đã liên kết với người dùng hiện tại (`password`, `google.com`, `apple.com`); rỗng khi chưa đăng nhập.
  List<String> get linkedProviderIds;

  /// Đăng nhập lại người dùng hiện tại bằng credential của nhà cung cấp (không đổi phiên). Credential của tài khoản khác → `user-mismatch`.
  Future<void> reauthenticateWithCredential(ProviderCredential credential);

  /// Thu hồi token Apple bằng `authorizationCode` vừa xin (bắt buộc của Apple khi xóa tài khoản). Mã không được lưu hay ghi log.
  Future<void> revokeAppleToken(String authorizationCode);

  /// Xóa vĩnh viễn tài khoản của người dùng hiện tại. Cần đăng nhập lại gần đây (`requires-recent-login`). Chưa đăng nhập → `no-current-user`.
  Future<void> deleteCurrentUser();

  /// Đổi tên hiển thị của người dùng hiện tại và LÀM MỚI token để tên mới có trong token ngay. Chưa đăng nhập → `no-current-user`.
  Future<void> updateDisplayName(String name);
}

/// Mã lỗi Firebase → mã của app. Sai mật khẩu và không có tài khoản đều thành [AuthErrorCode.wrongCredentials] để không lộ email nào đã đăng ký.
AuthErrorCode authCodeOfFirebase(String code) => switch (code) {
      'invalid-email' => AuthErrorCode.invalidEmail,
      'user-mismatch' => AuthErrorCode.wrongCredentials,
      'wrong-password' || 'invalid-credential' || 'invalid-login-credentials' || 'user-not-found' => AuthErrorCode.wrongCredentials,
      'email-already-in-use' => AuthErrorCode.emailInUse,
      'weak-password' => AuthErrorCode.weakPassword,
      'too-many-requests' => AuthErrorCode.tooManyRequests,
      'user-disabled' => AuthErrorCode.accountDisabled,
      'network-request-failed' => AuthErrorCode.network,
      'account-exists-with-different-credential' || 'credential-already-in-use' => AuthErrorCode.accountExistsWithDifferentCredential,
      'operation-not-allowed' => AuthErrorCode.notConfigured,
      'user-token-expired' || 'requires-recent-login' || 'no-current-user' => AuthErrorCode.sessionExpired,
      _ => AuthErrorCode.unknown,
    };

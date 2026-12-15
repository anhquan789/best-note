/// Nhà cung cấp đăng nhập (không dùng mật khẩu của app).
/// [local]: phiên cục bộ của bản chưa nối đăng nhập đám mây (không phải Google/Apple).
enum AuthProviderKind { google, apple, local }

class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email, required this.provider});
  final String id, name, email;
  final AuthProviderKind provider;
}

/// [cancelled]: người dùng đóng cửa sổ đăng nhập (không phải lỗi); [sessionExpired]: phải đăng nhập lại; [accountDeleted]: tài khoản đã bị xóa.
enum AuthErrorCode { cancelled, network, accountDeleted, sessionExpired, unknown }

class AuthException implements Exception {
  const AuthException(this.code, [this.message = '']);
  final AuthErrorCode code;
  final String message;
  @override
  String toString() => 'AuthException(${code.name}${message.isEmpty ? '' : ': $message'})';
}

/// Đăng nhập và phiên. M1: bản thật bọc Firebase Auth (Google, Apple). Bản giả cho dev nằm ở `FakeAuthRepository`.
/// Quyền truy cập dữ liệu KHÔNG dựa vào trạng thái này ở phía máy khách: Security Rules kiểm token ở máy chủ.
abstract class AuthRepository {
  /// Người dùng hiện tại (null = chưa đăng nhập hoặc phiên đã mất).
  AuthUser? get currentUser;

  /// Phát khi phiên ĐỔI (đăng nhập, đăng xuất, hết hạn, bị xóa từ xa); không phát giá trị ban đầu.
  Stream<AuthUser?> get authStateChanges;
  Future<AuthUser> signIn(AuthProviderKind kind);

  /// Đăng nhập lại bằng nhà cung cấp đã dùng trước đó (màn "phiên hết hạn"). Chưa từng đăng nhập → [AuthErrorCode.sessionExpired].
  Future<AuthUser> reauthenticate();
  Future<void> signOut();
}

/// Nhà cung cấp đăng nhập (không dùng mật khẩu của app).
/// [local]: phiên cục bộ của bản chưa nối đăng nhập đám mây (không phải Google/Apple).
enum AuthProviderKind { google, apple, local, password }

class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email, required this.provider});
  final String id, name, email;
  final AuthProviderKind provider;
}

/// [cancelled]: người dùng đóng cửa sổ đăng nhập (không phải lỗi); [sessionExpired]: phải đăng nhập lại; [accountDeleted]: tài khoản đã bị xóa;
/// [notConfigured]: nhà cung cấp chưa được cấu hình ở bản này; [accountExistsWithDifferentCredential]: email đã có tài khoản bằng phương thức khác (cần đăng nhập bằng cách cũ để liên kết).
enum AuthErrorCode { cancelled, network, accountDeleted, sessionExpired, unknown, invalidEmail, wrongCredentials, emailInUse, weakPassword, tooManyRequests, accountDisabled, notConfigured, accountExistsWithDifferentCredential, revokeFailed, wrongAccount }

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

/// Repository nhớ người dùng cuối cùng ngay cả khi phiên vừa mất từ xa (hết hạn): màn "phiên hết hạn" cần biết tiếp tục với tài khoản nào.
/// Đăng xuất hoặc xóa tài khoản chủ động thì quên. Chỉ trong bộ nhớ.
abstract class LastUserAware {
  AuthUser? get lastUser;
}

/// Đăng nhập bằng email và mật khẩu (bản Firebase). Mật khẩu chỉ đi qua tham số, không được lưu hay ghi log.
abstract class EmailPasswordAuth {
  Future<AuthUser> signUpWithEmail(String email, String password);
  Future<AuthUser> signInWithEmail(String email, String password);

  /// Gửi thư đặt lại mật khẩu; email chưa đăng ký vẫn trả thành công (không lộ tài khoản).
  Future<void> sendPasswordReset(String email);
}

/// Ghi tên hiển thị lên tài khoản đăng nhập, để token (nguồn tên của Cloud Functions) mang tên mới.
abstract class ProfileNamePublisher {
  Future<void> publishDisplayName(String name);
}

/// Xác minh lại và xóa tài khoản đăng nhập (bản Firebase email/mật khẩu). Mật khẩu chỉ đi qua tham số, không được lưu hay ghi log.
abstract class AccountAuth {
  /// Đăng nhập lại bằng mật khẩu để xác minh trước thao tác nhạy cảm. Sai mật khẩu → [AuthErrorCode.wrongCredentials]; chưa đăng nhập → [AuthErrorCode.sessionExpired].
  Future<void> reauthenticateWithPassword(String password);

  /// Cách xác minh lại dùng được cho tài khoản hiện tại. Có Apple thì CHỈ Apple (cần mã mới để thu hồi token); còn lại: mật khẩu và/hoặc Google.
  /// Máy không có đăng nhập Apple (Android): các cách còn lại; rỗng = phải xóa trên máy Apple.
  List<AuthProviderKind> get reauthMethods;

  /// Tài khoản có Apple nhưng máy này không thu hồi được token: người dùng tự gỡ quyền trong cài đặt Tài khoản Apple.
  bool get appleAccessRemovedByHand;

  /// Xác minh lại bằng [kind] (Google/Apple). Hủy → [AuthErrorCode.cancelled]; sai tài khoản → [AuthErrorCode.wrongAccount].
  /// Apple: giữ authorizationCode trong bộ nhớ cho [deleteAccount].
  Future<void> reauthenticateWithProvider(AuthProviderKind kind);

  /// Thu hồi quyền của nhà cung cấp (Apple) nếu cần; không có gì để thu hồi thì không làm gì. Gọi TRƯỚC khi xóa dữ liệu đám mây để lỗi thì chưa xóa gì.
  /// Cần đã xác minh lại bằng Apple, nếu không → [AuthErrorCode.sessionExpired]; thu hồi lỗi → [AuthErrorCode.revokeFailed].
  Future<void> revokeProviderAccess();

  /// Xóa vĩnh viễn tài khoản đăng nhập. Cần đã đăng nhập lại gần đây, nếu không → [AuthErrorCode.sessionExpired] (tài khoản và phiên còn nguyên).
  /// Tài khoản có Apple: thu hồi token trước; lỗi → [AuthErrorCode.revokeFailed], chưa xóa gì.
  Future<void> deleteAccount();
}

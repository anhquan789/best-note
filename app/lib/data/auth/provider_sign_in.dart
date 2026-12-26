import '../repositories/auth_repository.dart';

/// Credential do nhà cung cấp (Google/Apple) trả về, CHƯA đổi sang Firebase. Chỉ sống trong bộ nhớ, không lưu, không ghi log.
class ProviderCredential {
  const ProviderCredential({required this.kind, this.idToken, this.accessToken, this.rawNonce, this.givenName, this.familyName, this.email, this.authorizationCode});
  final AuthProviderKind kind;
  final String? idToken, accessToken;

  /// Apple: nonce gốc (bản băm đã gửi cho Apple) để Firebase đối chiếu.
  final String? rawNonce;

  /// Apple chỉ trả tên ở LẦN ĐẦU cấp quyền; các lần sau là null.
  final String? givenName, familyName;

  /// Email nhà cung cấp cho biết (dùng để chỉ liên kết vào đúng tài khoản cùng email); null = không biết thì không tự liên kết. Không ghi log.
  final String? email;

  /// Apple: mã dùng một lần để thu hồi token khi xóa tài khoản. Chỉ giữ trong bộ nhớ tới khi dùng; KHÔNG lưu, KHÔNG ghi log.
  final String? authorizationCode;

  /// Tên đầy đủ nếu nhà cung cấp có trả; null khi trống.
  String? get fullName {
    final s = [givenName, familyName].whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).join(' ');
    return s.isEmpty ? null : s;
  }
}

/// Vì sao nút đăng nhập nhà cung cấp chưa dùng được (hiện lý do cho người dùng, không giả vờ).
enum ProviderUnavailableReason { notBuilt, notConfigured, platformUnsupported }

class ProviderAvailability {
  const ProviderAvailability.available() : unavailableReason = null;
  const ProviderAvailability.unavailable(ProviderUnavailableReason this.unavailableReason);
  final ProviderUnavailableReason? unavailableReason;
  bool get isAvailable => unavailableReason == null;
}

/// [cancelled]: người dùng đóng cửa sổ; [network]: mất mạng; [notConfigured]: thiếu cấu hình (SHA-1, client id, capability…); [failed]: lỗi khác.
enum ProviderFailure { cancelled, network, notConfigured, failed }

class ProviderSignInException implements Exception {
  const ProviderSignInException(this.failure);
  final ProviderFailure failure;
  @override
  String toString() => 'ProviderSignInException(${failure.name})';
}

/// Cổng tới SDK của nhà cung cấp (bản thật: google_sign_in, sign_in_with_apple). Chỉ LẤY credential; đổi sang Firebase do cổng Firebase làm.
abstract class ProviderSignIn {
  AuthProviderKind get kind;
  ProviderAvailability get availability;

  /// Mở cửa sổ đăng nhập của nhà cung cấp. Lỗi chỉ ném [ProviderSignInException].
  Future<ProviderCredential> obtain();

  /// Đăng xuất khỏi SDK của nhà cung cấp (máy dùng chung không giữ tài khoản người trước). Không ném; chưa dùng thì không làm gì.
  Future<void> signOut();
}

/// Nhà cung cấp chưa khả dụng trong bản này; [obtain] luôn từ chối.
class UnavailableProviderSignIn implements ProviderSignIn {
  const UnavailableProviderSignIn(this.kind, this.reason);
  @override
  final AuthProviderKind kind;
  final ProviderUnavailableReason reason;

  @override
  ProviderAvailability get availability => ProviderAvailability.unavailable(reason);

  @override
  Future<ProviderCredential> obtain() => Future.error(const ProviderSignInException(ProviderFailure.notConfigured));

  @override
  Future<void> signOut() async {}
}

/// Nhà cung cấp tách rời nhà cung cấp Firebase: có thể liên kết thêm Google/Apple vào tài khoản đang đăng nhập.
abstract class ProviderLinking {
  /// Liên kết [kind] vào uid hiện tại. Credential đã thuộc uid khác → [AuthErrorCode.accountExistsWithDifferentCredential].
  Future<void> linkProvider(AuthProviderKind kind);

  /// Có credential đang chờ liên kết sau lần đăng nhập vừa bị từ chối vì trùng email.
  bool get hasPendingLink;
}

/// Nhà cung cấp đăng nhập (khung khai báo, bước ĐỎ).
enum AuthProviderKind { google, apple }

class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email, required this.provider});
  final String id, name, email;
  final AuthProviderKind provider;
}

enum AuthErrorCode { cancelled, network, accountDeleted, sessionExpired, unknown }

class AuthException implements Exception {
  const AuthException(this.code, [this.message = '']);
  final AuthErrorCode code;
  final String message;
}

abstract class AuthRepository {
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;
  Future<AuthUser> signIn(AuthProviderKind kind);
  Future<AuthUser> reauthenticate();
  Future<void> signOut();
}

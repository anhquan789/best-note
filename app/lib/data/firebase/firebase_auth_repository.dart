import 'dart:async';

import '../repositories/auth_repository.dart';
import 'firebase_auth_gateway.dart';

/// Đăng nhập thật bằng Firebase Auth (Email/Password). Phiên do SDK lưu và khôi phục khi mở lại app.
/// Quyền riêng tư: không lưu mật khẩu, không ghi email vào nhật ký hay đo lường, và mọi lỗi ra ngoài chỉ mang mã ([AuthException.message] luôn rỗng).
class FirebaseAuthRepository implements AuthRepository, EmailPasswordAuth, AccountAuth, ProfileNamePublisher {

  FirebaseAuthRepository(this.gateway) {
    _user = _map(gateway.currentUser);
    _sub = gateway.userChanges.listen((u) {
      final next = _map(u);
      if (next?.id == _user?.id) {
        _user = next ?? _user;
        return;
      }
      _user = next;
      _changes.add(next);
    });
  }

  final FirebaseAuthGateway gateway;
  AuthUser? _user;
  // ignore: unused_field
  late final StreamSubscription<AuthGatewayUser?> _sub;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  static AuthUser? _map(AuthGatewayUser? u) => u == null ? null : AuthUser(id: u.id, name: u.displayName ?? '', email: u.email, provider: AuthProviderKind.password);

  static String _normalize(String email) => email.trim().toLowerCase();

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges => _changes.stream;

  @override
  Future<void> publishDisplayName(String name) => _run(() async {
        await gateway.updateDisplayName(name);
        return gateway.currentUser!;
      });

  Future<AuthUser> _run(Future<AuthGatewayUser> Function() op) async {
    try {
      final u = _map(await op())!;
      _user = u;
      return u;
    } on AuthGatewayException catch (e) {
      throw AuthException(authCodeOfFirebase(e.code));
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
  }

  @override
  Future<AuthUser> signUpWithEmail(String email, String password) => _run(() => gateway.signUp(_normalize(email), password));

  @override
  Future<AuthUser> signInWithEmail(String email, String password) => _run(() => gateway.signIn(_normalize(email), password));

  /// Email không có tài khoản vẫn coi như đã gửi (không lộ email nào đã đăng ký).
  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await gateway.sendPasswordReset(_normalize(email));
    } on AuthGatewayException catch (e) {
      if (e.code == 'user-not-found') return;
      throw AuthException(authCodeOfFirebase(e.code));
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
  }

  /// Google/Apple chưa hỗ trợ (làm ở lát sau): lỗi rõ ràng, không đăng nhập.
  @override
  Future<AuthUser> signIn(AuthProviderKind kind) => Future.error(const AuthException(AuthErrorCode.unknown));

  /// Đăng nhập lại cần mật khẩu: để màn đăng nhập hỏi lại.
  @override
  Future<AuthUser> reauthenticate() => Future.error(const AuthException(AuthErrorCode.sessionExpired));

  @override
  Future<void> signOut() async {
    try {
      await gateway.signOut();
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
    _user = null;
  }

  Future<void> _guard(Future<void> Function() op) async {
    try {
      await op();
    } on AuthGatewayException catch (e) {
      throw AuthException(authCodeOfFirebase(e.code));
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
  }

  @override
  Future<void> reauthenticateWithPassword(String password) => _guard(() => gateway.reauthenticate(password));

  /// Sau khi xóa, cổng báo người dùng null nên [authStateChanges] phát null (cùng đường với đăng xuất từ xa).
  @override
  Future<void> deleteAccount() async {
    await _guard(gateway.deleteCurrentUser);
    _user = null;
  }
}

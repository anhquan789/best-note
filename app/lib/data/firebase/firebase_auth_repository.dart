import 'dart:async';

import '../auth/provider_sign_in.dart';
import '../repositories/auth_repository.dart';
import 'firebase_auth_gateway.dart';

/// Đăng nhập thật bằng Firebase Auth (Email/Password). Phiên do SDK lưu và khôi phục khi mở lại app.
/// Quyền riêng tư: không lưu mật khẩu, không ghi email vào nhật ký hay đo lường, và mọi lỗi ra ngoài chỉ mang mã ([AuthException.message] luôn rỗng).
class FirebaseAuthRepository implements AuthRepository, EmailPasswordAuth, AccountAuth, ProfileNamePublisher, ProviderLinking {
  FirebaseAuthRepository(this.gateway, {this.providers = const {}}) {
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

  /// Cổng nhà cung cấp theo loại; loại không có trong bản đồ thì coi như chưa cấu hình (không dùng bản giả âm thầm).
  final Map<AuthProviderKind, ProviderSignIn> providers;
  ProviderCredential? _pending; // chỉ trong bộ nhớ
  AuthUser? _user;
  // ignore: unused_field
  late final StreamSubscription<AuthGatewayUser?> _sub;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  static AuthUser? _map(AuthGatewayUser? u) => u == null ? null : AuthUser(id: u.id, name: u.displayName ?? '', email: u.email, provider: switch (u.providerId) { 'google.com' => AuthProviderKind.google, 'apple.com' => AuthProviderKind.apple, _ => AuthProviderKind.password });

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
  Future<AuthUser> signInWithEmail(String email, String password) async {
    final u = await _run(() => gateway.signIn(_normalize(email), password));
    await _linkPending();
    return u;
  }

  @override
  bool get hasPendingLink => _pending != null;

  /// Sau khi đăng nhập được bằng phương thức cũ, gắn nhà cung cấp đã bị từ chối vì trùng email. Thất bại không làm hỏng đăng nhập.
  Future<void> _linkPending() async {
    final c = _pending;
    if (c == null) return;
    _pending = null;
    try {
      await gateway.linkCredential(c);
    } catch (_) {}
  }

  Future<ProviderCredential> _obtain(AuthProviderKind kind) async {
    final p = providers[kind];
    if (p == null || !p.availability.isAvailable) throw const AuthException(AuthErrorCode.notConfigured);
    try {
      return await p.obtain();
    } on ProviderSignInException catch (e) {
      throw AuthException(switch (e.failure) {
        ProviderFailure.cancelled => AuthErrorCode.cancelled,
        ProviderFailure.network => AuthErrorCode.network,
        ProviderFailure.notConfigured => AuthErrorCode.notConfigured,
        ProviderFailure.failed => AuthErrorCode.unknown,
      });
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
  }

  @override
  Future<void> linkProvider(AuthProviderKind kind) async {
    final c = await _obtain(kind);
    await _guard(() => gateway.linkCredential(c));
  }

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

  /// Google/Apple: lấy credential từ nhà cung cấp rồi đổi sang phiên Firebase. Email trùng tài khoản khác phương thức → giữ credential chờ liên kết.
  /// Apple chỉ trả tên ở lần đầu: tên (nếu có và hồ sơ chưa có tên) được ghi vào tên hiển thị; email (kể cả relay) không được ghi đi đâu.
  @override
  Future<AuthUser> signIn(AuthProviderKind kind) async {
    if (kind != AuthProviderKind.google && kind != AuthProviderKind.apple) throw const AuthException(AuthErrorCode.unknown);
    final c = await _obtain(kind);
    try {
      var g = await gateway.signInWithCredential(c);
      final name = c.fullName;
      if ((g.displayName ?? '').trim().isEmpty && name != null) {
        await gateway.updateDisplayName(name);
        g = gateway.currentUser ?? g;
      }
      final u = _map(g)!;
      _user = u;
      return u;
    } on AuthGatewayException catch (e) {
      if (e.code == 'account-exists-with-different-credential') _pending = c;
      // invalid-credential ở đây là credential của nhà cung cấp hỏng/hết hạn, không phải sai mật khẩu.
      throw AuthException(e.code == 'invalid-credential' ? AuthErrorCode.unknown : authCodeOfFirebase(e.code));
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
  }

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

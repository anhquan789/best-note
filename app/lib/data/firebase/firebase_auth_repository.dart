import 'dart:async';

import '../auth/provider_sign_in.dart';
import '../repositories/auth_repository.dart';
import 'firebase_auth_gateway.dart';

/// Đăng nhập thật bằng Firebase Auth (Email/Password). Phiên do SDK lưu và khôi phục khi mở lại app.
/// Quyền riêng tư: không lưu mật khẩu, không ghi email vào nhật ký hay đo lường, và mọi lỗi ra ngoài chỉ mang mã ([AuthException.message] luôn rỗng).
class FirebaseAuthRepository implements AuthRepository, EmailPasswordAuth, AccountAuth, ProfileNamePublisher, ProviderLinking, LastUserAware {
  FirebaseAuthRepository(this.gateway, {this.providers = const {}, DateTime Function()? now, this.rememberProfileName}) : _now = now ?? DateTime.now {
    _user = _map(gateway.currentUser);
    _sub = gateway.userChanges.listen((u) {
      final next = _map(u);
      if (next?.id == _user?.id) {
        _user = next ?? _user;
        return;
      }
      if (next == null && _user != null) _lastUser = _user; // mất phiên từ xa: nhớ để màn hết hạn biết tài khoản
      _user = next;
      _changes.add(next);
    });
  }

  final FirebaseAuthGateway gateway;

  /// Cổng nhà cung cấp theo loại; loại không có trong bản đồ thì coi như chưa cấu hình (không dùng bản giả âm thầm).
  final Map<AuthProviderKind, ProviderSignIn> providers;
  final DateTime Function() _now;

  /// Nhớ tên chưa ghi được lên tài khoản (mất mạng lúc đăng nhập; Apple chỉ trả tên một lần) để cơ chế tự đẩy lại (`PendingProfileNames`) ghi sau.
  final Future<void> Function(String uid, String name)? rememberProfileName;

  /// Credential chờ liên kết (chỉ trong bộ nhớ): chỉ gắn vào tài khoản cùng email, bỏ sau [_pendingTtl] và khi có đăng xuất/đăng ký/đăng nhập khác.
  ProviderCredential? _pending;
  DateTime? _pendingAt;
  static const _pendingTtl = Duration(minutes: 5);

  void _dropPending() {
    _pending = null;
    _pendingAt = null;
  }
  AuthUser? _user, _lastUser;
  AuthProviderKind? _lastKind; // cách đăng nhập gần nhất trong phiên app này (cho màn hết hạn)
  String? _revokeCode; // authorizationCode Apple vừa xin; chỉ trong bộ nhớ
  bool _revoked = false;
  // ignore: unused_field
  late final StreamSubscription<AuthGatewayUser?> _sub;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  static AuthUser? _map(AuthGatewayUser? u) => u == null ? null : AuthUser(id: u.id, name: u.displayName ?? '', email: u.email, provider: switch (u.providerId) { 'google.com' => AuthProviderKind.google, 'apple.com' => AuthProviderKind.apple, _ => AuthProviderKind.password });

  static String _normalize(String email) => email.trim().toLowerCase();

  @override
  AuthUser? get currentUser => _user;

  @override
  AuthUser? get lastUser => _user ?? _lastUser;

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
  Future<AuthUser> signUpWithEmail(String email, String password) async {
    final u = await _run(() => gateway.signUp(_normalize(email), password));
    _dropPending();
    return u;
  }

  @override
  Future<AuthUser> signInWithEmail(String email, String password) async {
    final u = await _run(() => gateway.signIn(_normalize(email), password));
    _lastKind = AuthProviderKind.password;
    _resetRevoke();
    await _linkPending(u.email);
    return u;
  }

  @override
  bool get hasPendingLink {
    final at = _pendingAt;
    if (_pending != null && at != null && _now().difference(at) > _pendingTtl) _dropPending();
    return _pending != null;
  }

  /// Sau khi đăng nhập được bằng phương thức cũ, gắn nhà cung cấp đã bị từ chối vì trùng email. Thất bại không làm hỏng đăng nhập.
  Future<void> _linkPending(String? accountEmail) async {
    final c = hasPendingLink ? _pending : null;
    _dropPending();
    if (c == null) return;
    // Không biết email của một trong hai bên, hoặc khác email: KHÔNG gắn (tránh gắn Google/Apple của người này vào tài khoản người khác).
    final ce = c.email == null ? '' : _normalize(c.email!), ae = accountEmail == null ? '' : _normalize(accountEmail);
    if (ce.isEmpty || ce != ae) return;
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
      _dropPending(); // đăng nhập thành công bằng nhà cung cấp khác: credential chờ cũ không còn ý nghĩa
      final name = c.fullName;
      if ((g.displayName ?? '').trim().isEmpty && name != null) {
        // Ghi tên lỗi KHÔNG được làm đăng nhập thất bại (phiên đã có); nhớ tên để tự đẩy lại.
        try {
          await gateway.updateDisplayName(name);
          g = gateway.currentUser ?? g;
        } catch (_) {
          try {
            await rememberProfileName?.call(g.id, name);
          } catch (_) {}
        }
      }
      final u = _map(g)!;
      _user = u;
      _lastKind = kind;
      _resetRevoke();
      return u;
    } on AuthGatewayException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        _pending = c;
        _pendingAt = _now();
      }
      // invalid-credential ở đây là credential của nhà cung cấp hỏng/hết hạn, không phải sai mật khẩu.
      throw AuthException(e.code == 'invalid-credential' ? AuthErrorCode.unknown : authCodeOfFirebase(e.code));
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    }
  }

  /// Đăng nhập lại bằng Google/Apple nếu đó là cách đã dùng (trong phiên app này, hoặc của tài khoản vừa hết phiên khi app đã mở lại); mật khẩu hoặc chưa biết: để màn đăng nhập hỏi lại.
  @override
  Future<AuthUser> reauthenticate() {
    final k = _lastKind ?? lastUser?.provider;
    if (k == AuthProviderKind.google || k == AuthProviderKind.apple) return signIn(k!);
    return Future.error(const AuthException(AuthErrorCode.sessionExpired));
  }

  void _resetRevoke() {
    _revokeCode = null;
    _revoked = false;
  }

  @override
  Future<void> signOut() async {
    try {
      await gateway.signOut();
    } catch (_) {
      throw const AuthException(AuthErrorCode.unknown);
    } finally {
      // Đăng xuất cả SDK của nhà cung cấp để máy dùng chung không giữ tài khoản người trước; lỗi ở đó không chặn đăng xuất.
      for (final p in providers.values) {
        try {
          await p.signOut();
        } catch (_) {}
      }
    }
    _user = null;
    _lastUser = null;
    _lastKind = null;
    _resetRevoke();
    _dropPending();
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

  bool get _hasApple => gateway.linkedProviderIds.contains('apple.com');
  bool get _appleHere => providers[AuthProviderKind.apple]?.availability.isAvailable ?? false;

  @override
  bool get appleAccessRemovedByHand => _hasApple && !_appleHere;

  @override
  List<AuthProviderKind> get reauthMethods {
    final ids = gateway.linkedProviderIds;
    if (_hasApple && _appleHere) return const [AuthProviderKind.apple];
    final m = <AuthProviderKind>[
      if (ids.contains('password')) AuthProviderKind.password,
      if (ids.contains('google.com')) AuthProviderKind.google,
    ];
    return m.isEmpty && !_hasApple ? const [AuthProviderKind.password] : m;
  }

  @override
  Future<void> reauthenticateWithProvider(AuthProviderKind kind) async {
    final c = await _obtain(kind);
    await _guard(() => gateway.reauthenticateWithCredential(c));
    if (kind == AuthProviderKind.apple) {
      _revokeCode = c.authorizationCode;
      _revoked = false;
    }
  }

  /// Sau khi xóa, cổng báo người dùng null nên [authStateChanges] phát null (cùng đường với đăng xuất từ xa).
  /// Apple: thu hồi token bằng mã vừa xin TRƯỚC khi xóa (lỗi thì chưa xóa gì, mã còn để thử lại); thu hồi xong thì không thu hồi lần hai.
  @override
  Future<void> revokeProviderAccess() async {
    if (!_hasApple || !_appleHere || _revoked) return;
    final code = _revokeCode;
    if (code == null) throw const AuthException(AuthErrorCode.sessionExpired); // phải xác minh lại bằng Apple để có mã
    try {
      await gateway.revokeAppleToken(code);
    } catch (_) {
      throw const AuthException(AuthErrorCode.revokeFailed);
    }
    _revoked = true;
    _revokeCode = null;
  }

  @override
  Future<void> deleteAccount() async {
    await revokeProviderAccess();
    await _guard(gateway.deleteCurrentUser);
    _user = null;
    _lastUser = null;
    _lastKind = null;
    _resetRevoke();
  }
}

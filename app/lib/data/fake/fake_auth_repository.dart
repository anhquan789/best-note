import 'dart:async';

import '../repositories/auth_repository.dart';

/// Bản giả cho dev và test: đăng nhập tức thì (hoặc chờ [gate]), có thể buộc lần gọi kế tiếp lỗi, và mô phỏng phiên hết hạn.
class FakeAuthRepository implements AuthRepository, LastUserAware {
  FakeAuthRepository({AuthUser? initial, this.gate})
      : _user = initial,
        _lastKind = initial?.provider;

  /// Nếu có, signIn/reauthenticate chờ tới khi gate hoàn tất (mô phỏng chờ cửa sổ đăng nhập).
  final Completer<void>? gate;
  AuthUser? _user, _lastUser;
  AuthProviderKind? _lastKind;
  Object? _next;
  int _signInCalls = 0;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  /// Số lần `signIn` đã được gọi (kiểm bấm đúp).
  int get signInCalls => _signInCalls;

  /// Lần gọi signIn/reauthenticate kế tiếp ném [AuthException] với [code].
  void failNext(AuthErrorCode code) => _next = AuthException(code);

  /// Lần gọi kế tiếp ném đúng đối tượng [error] (kiểm xử lý ngoại lệ lạ).
  void throwNext(Object error) => _next = error;

  /// Phiên hết hạn/bị đăng xuất từ xa: mất người dùng hiện tại và phát null.
  void expireSession() {
    if (_user == null) return;
    _lastUser = _user;
    _user = null;
    _changes.add(null);
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  AuthUser? get lastUser => _user ?? _lastUser;

  @override
  Stream<AuthUser?> get authStateChanges => _changes.stream;

  Future<AuthUser> _complete(AuthProviderKind kind) async {
    await gate?.future;
    final e = _next;
    if (e != null) {
      _next = null;
      throw e;
    }
    _lastKind = kind;
    final u = AuthUser(id: 'fake-u1', name: 'Quân Phạm', email: 'quan@example.com', provider: kind);
    _user = u;
    _changes.add(u);
    return u;
  }

  @override
  Future<AuthUser> signIn(AuthProviderKind kind) {
    _signInCalls++;
    return _complete(kind);
  }

  @override
  Future<AuthUser> reauthenticate() {
    final kind = _lastKind;
    if (kind == null) return Future.error(const AuthException(AuthErrorCode.sessionExpired, 'Chưa từng đăng nhập'));
    return _complete(kind);
  }

  @override
  Future<void> signOut() async {
    _lastUser = null;
    if (_user == null) return;
    _user = null;
    _changes.add(null);
  }
}

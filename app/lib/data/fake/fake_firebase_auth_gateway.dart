import 'dart:async';

import '../firebase/firebase_auth_gateway.dart';

/// Cổng Firebase Auth giả (test): tài khoản trong bộ nhớ, ghi lại lệnh đã gọi, giả lập lỗi và phiên bị hủy từ xa.
class FakeFirebaseAuthGateway implements FirebaseAuthGateway {
  final _accounts = <String, String>{}; // email → mật khẩu
  final _ids = <String, String>{};
  final calls = <String>[];
  final resetSent = <String>[];
  String? lastEmail;

  /// Nếu có, signIn/signUp chờ tới khi gate hoàn tất (mô phỏng chờ mạng).
  Completer<void>? gate;
  AuthGatewayUser? _user;
  Object? _next;
  final _changes = StreamController<AuthGatewayUser?>.broadcast(sync: true);

  void addAccount(String email, String password) {
    _accounts[email.toLowerCase()] = password;
    _ids.putIfAbsent(email.toLowerCase(), () => 'uid-${_ids.length + 1}');
  }

  /// Có sẵn một phiên (mô phỏng khôi phục phiên khi mở lại app).
  void restore({required String email, String? displayName}) {
    addAccount(email, 'x-restored');
    _user = AuthGatewayUser(id: _ids[email.toLowerCase()]!, email: email, displayName: displayName);
  }

  void failNext(String code) => _next = AuthGatewayException(code);
  void failNextWith(Object error) => _next = error;

  /// Phiên bị hủy từ xa (đổi mật khẩu ở máy khác, tài khoản bị khóa…).
  void expireRemotely() {
    _user = null;
    _changes.add(null);
  }

  void _maybeFail() {
    final e = _next;
    if (e != null) {
      _next = null;
      throw e;
    }
  }

  AuthGatewayUser _login(String email) {
    final u = AuthGatewayUser(id: _ids[email]!, email: email);
    _user = u;
    _changes.add(u);
    return u;
  }

  @override
  AuthGatewayUser? get currentUser => _user;

  @override
  Stream<AuthGatewayUser?> get userChanges => _changes.stream;

  @override
  Future<AuthGatewayUser> signUp(String email, String password) async {
    calls.add('signUp');
    lastEmail = email;
    _maybeFail();
    if (_accounts.containsKey(email)) throw const AuthGatewayException('email-already-in-use');
    if (password.length < 6) throw const AuthGatewayException('weak-password');
    addAccount(email, password);
    return _login(email);
  }

  @override
  Future<AuthGatewayUser> signIn(String email, String password) async {
    calls.add('signIn');
    lastEmail = email;
    await gate?.future;
    _maybeFail();
    if (_accounts[email] != password) throw const AuthGatewayException('invalid-credential');
    return _login(email);
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    if (_user == null) return;
    _user = null;
    _changes.add(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset');
    _maybeFail();
    resetSent.add(email);
  }

  @override
  Future<void> reauthenticate(String password) async {
    calls.add('reauthenticate');
    _maybeFail();
    final u = _user;
    if (u == null) throw const AuthGatewayException('no-current-user');
    if (_accounts[u.email.toLowerCase()] != password) throw const AuthGatewayException('invalid-credential');
  }

  @override
  Future<void> deleteCurrentUser() async {
    calls.add('deleteCurrentUser');
    _maybeFail();
    final u = _user;
    if (u == null) throw const AuthGatewayException('no-current-user');
    _accounts.remove(u.email.toLowerCase());
    _user = null;
    _changes.add(null);
  }

  @override
  Future<void> updateDisplayName(String name) async {
    calls.add('updateDisplayName');
    _maybeFail();
    final u = _user;
    if (u == null) throw const AuthGatewayException('no-current-user');
    _user = AuthGatewayUser(id: u.id, email: u.email, displayName: name);
  }
}

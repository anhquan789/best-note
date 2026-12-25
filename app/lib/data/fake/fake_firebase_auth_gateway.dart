import 'dart:async';
import 'dart:convert';

import '../auth/provider_sign_in.dart';
import '../firebase/firebase_auth_gateway.dart';
import '../repositories/auth_repository.dart';

/// Cổng Firebase Auth giả (test): tài khoản trong bộ nhớ, ghi lại lệnh đã gọi, giả lập lỗi và phiên bị hủy từ xa.
class FakeFirebaseAuthGateway implements FirebaseAuthGateway {
  final _accounts = <String, String>{}; // email → mật khẩu
  final _ids = <String, String>{};
  final _providers = <String, Set<String>>{}; // uid → nhà cung cấp đã liên kết
  final _idp = <String, String>{}; // 'google.com|sub' → uid
  final _names = <String, String>{};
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
    _providers.putIfAbsent(_ids[email.toLowerCase()]!, () => {}).add('password');
  }

  /// Các nhà cung cấp đã liên kết với [uid] (kiểm một uid nhiều phương thức).
  Set<String> linkedProviders(String uid) => _providers[uid] ?? {};

  /// Có sẵn một phiên (mô phỏng khôi phục phiên khi mở lại app).
  void restore({required String email, String? displayName}) {
    addAccount(email, 'x-restored');
    _user = AuthGatewayUser(id: _ids[email.toLowerCase()]!, email: email, displayName: displayName);
  }

  void failNext(String code) => _next = AuthGatewayException(code);

  /// Lần thu hồi Apple kế tiếp lỗi.
  bool failNextRevoke = false;

  /// Lần xóa tài khoản kế tiếp lỗi với mã này.
  String? failNextDelete;

  /// Các authorizationCode đã được dùng để thu hồi (kiểm mã được dùng đúng và chỉ khi cần).
  final revokedCodes = <String>[];
  void failNextWith(Object error) => _next = error;

  /// Lần `updateDisplayName` kế tiếp lỗi mạng (các lệnh khác không bị ảnh hưởng).
  void failDisplayNameNext() => _failName = true;
  bool _failName = false;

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
    final u = AuthGatewayUser(id: _ids[email]!, email: email, displayName: _names[_ids[email]]);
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

  static String _providerId(AuthProviderKind k) => k == AuthProviderKind.apple ? 'apple.com' : 'google.com';

  Map<String, Object?> _claims(ProviderCredential c) => (jsonDecode(c.idToken ?? '{}') as Map).cast<String, Object?>();

  @override
  Future<AuthGatewayUser> signInWithCredential(ProviderCredential credential) async {
    calls.add('signInWithCredential');
    await gate?.future;
    _maybeFail();
    final pid = _providerId(credential.kind);
    final claims = _claims(credential);
    final email = (claims['email'] as String).toLowerCase();
    final key = '$pid|${claims['sub']}';
    var uid = _idp[key];
    if (uid == null) {
      final owner = _ids[email];
      if (owner != null) throw const AuthGatewayException('account-exists-with-different-credential');
      uid = 'uid-${_ids.length + 1}';
      _ids[email] = uid;
      _idp[key] = uid;
      _providers[uid] = {pid};
      if (claims['display_name'] != null) _names[uid] = claims['display_name'] as String;
    }
    final u = AuthGatewayUser(id: uid, email: email, displayName: _names[uid], providerId: pid);
    _user = u;
    _changes.add(u);
    return u;
  }

  @override
  Future<void> linkCredential(ProviderCredential credential) async {
    calls.add('linkCredential');
    _maybeFail();
    final u = _user;
    if (u == null) throw const AuthGatewayException('no-current-user');
    final pid = _providerId(credential.kind);
    final key = '$pid|${_claims(credential)['sub']}';
    final owner = _idp[key];
    if (owner != null && owner != u.id) throw const AuthGatewayException('credential-already-in-use');
    _idp[key] = u.id;
    _providers.putIfAbsent(u.id, () => {}).add(pid);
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
  List<String> get linkedProviderIds => _user == null ? const [] : (_providers[_user!.id] ?? {'password'}).toList();

  @override
  Future<void> reauthenticateWithCredential(ProviderCredential credential) async {
    calls.add('reauthenticateWithCredential');
    _maybeFail();
    final u = _user;
    if (u == null) throw const AuthGatewayException('no-current-user');
    final owner = _idp['${_providerId(credential.kind)}|${_claims(credential)['sub']}'];
    if (owner != u.id) throw const AuthGatewayException('user-mismatch');
  }

  @override
  Future<void> revokeAppleToken(String authorizationCode) async {
    calls.add('revokeAppleToken');
    if (failNextRevoke) {
      failNextRevoke = false;
      throw const AuthGatewayException('revoke-failed');
    }
    revokedCodes.add(authorizationCode);
  }

  @override
  Future<void> deleteCurrentUser() async {
    calls.add('deleteCurrentUser');
    final f = failNextDelete;
    if (f != null) {
      failNextDelete = null;
      throw AuthGatewayException(f);
    }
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
    if (_failName) {
      _failName = false;
      throw const AuthGatewayException('network-request-failed');
    }
    _maybeFail();
    final u = _user;
    if (u == null) throw const AuthGatewayException('no-current-user');
    _names[u.id] = name;
    _user = AuthGatewayUser(id: u.id, email: u.email, displayName: name, providerId: u.providerId);
  }
}

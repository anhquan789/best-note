// coverage:ignore-file
// Lớp mỏng duy nhất gọi `firebase_auth` (cần Firebase đã khởi tạo, không chạy được trong test); logic nằm ở `firebase_auth_repository.dart`.
import 'package:firebase_auth/firebase_auth.dart';

import '../auth/provider_sign_in.dart';
import '../repositories/auth_repository.dart' show AuthProviderKind;
import 'firebase_auth_gateway.dart';

class PluginFirebaseAuthGateway implements FirebaseAuthGateway {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // Nhà cung cấp của lần đăng nhập gần nhất trong phiên này (phiên khôi phục khi mở lại app: lấy nhà cung cấp đầu tiên trong `providerData`).
  static String? _lastProviderId;

  static AuthCredential _credential(ProviderCredential c) => c.kind == AuthProviderKind.apple
      ? OAuthProvider('apple.com').credential(idToken: c.idToken, rawNonce: c.rawNonce, accessToken: c.accessToken)
      : GoogleAuthProvider.credential(idToken: c.idToken, accessToken: c.accessToken);

  static AuthGatewayUser? _map(User? u) => u == null ? null : AuthGatewayUser(id: u.uid, email: u.email ?? '', displayName: u.displayName, providerId: _lastProviderId ?? (u.providerData.isEmpty ? 'password' : u.providerData.first.providerId));

  // Chỉ chuyển mã lỗi; thông báo gốc có thể chứa email nên không mang theo.
  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on FirebaseAuthException catch (e) {
      throw AuthGatewayException(e.code);
    }
  }

  @override
  AuthGatewayUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AuthGatewayUser?> get userChanges => _auth.authStateChanges().map(_map);

  @override
  Future<AuthGatewayUser> signUp(String email, String password) =>
      _guard(() async {
        final r = await _auth.createUserWithEmailAndPassword(email: email, password: password);
        _lastProviderId = 'password';
        return _map(r.user)!;
      });

  @override
  Future<AuthGatewayUser> signIn(String email, String password) =>
      _guard(() async {
        final r = await _auth.signInWithEmailAndPassword(email: email, password: password);
        _lastProviderId = 'password';
        return _map(r.user)!;
      });

  @override
  Future<AuthGatewayUser> signInWithCredential(ProviderCredential credential) => _guard(() async {
        final r = await _auth.signInWithCredential(_credential(credential));
        _lastProviderId = credential.kind == AuthProviderKind.apple ? 'apple.com' : 'google.com';
        return _map(r.user)!;
      });

  @override
  Future<void> linkCredential(ProviderCredential credential) => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) throw const AuthGatewayException('no-current-user');
        await u.linkWithCredential(_credential(credential));
      });

  @override
  Future<void> signOut() => _guard(() async {
        _lastProviderId = null;
        await _auth.signOut();
      });

  @override
  Future<void> sendPasswordReset(String email) => _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> reauthenticate(String password) => _guard(() async {
        final u = _auth.currentUser;
        final email = u?.email;
        if (u == null || email == null) throw const AuthGatewayException('no-current-user');
        await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: email, password: password));
      });

  @override
  List<String> get linkedProviderIds => [for (final i in _auth.currentUser?.providerData ?? const <UserInfo>[]) i.providerId];

  @override
  Future<void> reauthenticateWithCredential(ProviderCredential credential) => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) throw const AuthGatewayException('no-current-user');
        await u.reauthenticateWithCredential(_credential(credential));
      });

  @override
  Future<void> revokeAppleToken(String authorizationCode) => _guard(() => _auth.revokeTokenWithAuthorizationCode(authorizationCode));

  @override
  Future<void> deleteCurrentUser() => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) throw const AuthGatewayException('no-current-user');
        await u.delete();
      });

  @override
  Future<void> updateDisplayName(String name) => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) throw const AuthGatewayException('no-current-user');
        await u.updateDisplayName(name);
        await u.getIdToken(true);
      });
}

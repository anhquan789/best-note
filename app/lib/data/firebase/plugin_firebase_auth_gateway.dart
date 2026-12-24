// coverage:ignore-file
// Lớp mỏng duy nhất gọi `firebase_auth` (cần Firebase đã khởi tạo, không chạy được trong test); logic nằm ở `firebase_auth_repository.dart`.
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_auth_gateway.dart';

class PluginFirebaseAuthGateway implements FirebaseAuthGateway {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  static AuthGatewayUser? _map(User? u) => u == null ? null : AuthGatewayUser(id: u.uid, email: u.email ?? '', displayName: u.displayName);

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
      _guard(() async => _map((await _auth.createUserWithEmailAndPassword(email: email, password: password)).user)!);

  @override
  Future<AuthGatewayUser> signIn(String email, String password) =>
      _guard(() async => _map((await _auth.signInWithEmailAndPassword(email: email, password: password)).user)!);

  @override
  Future<void> signOut() => _guard(_auth.signOut);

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

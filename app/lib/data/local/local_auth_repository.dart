import 'dart:async';

import '../repositories/auth_repository.dart';

/// Phiên cục bộ MỘT người dùng cho bản release khi chưa nối Firebase Auth (R0): không đăng nhập đám mây, không bản giả mạo danh ai.
/// Lúc đầu chưa có phiên; `signIn` (bất kể nút nào) và `reauthenticate` tạo/khôi phục đúng người dùng cục bộ duy nhất.
/// Người dùng này không có tên, email hay nhà cung cấp thật (`AuthProviderKind.local`); tên hiển thị lấy ở hồ sơ thành viên.
class LocalAuthRepository implements AuthRepository {
  static const localUser = AuthUser(id: 'local', name: '', email: '', provider: AuthProviderKind.local);

  AuthUser? _user;
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges => _changes.stream;

  @override
  Future<AuthUser> signIn(AuthProviderKind kind) async {
    _user = localUser;
    _changes.add(localUser);
    return localUser;
  }

  @override
  Future<AuthUser> reauthenticate() => signIn(AuthProviderKind.local);

  @override
  Future<void> signOut() async {
    if (_user == null) return;
    _user = null;
    _changes.add(null);
  }
}

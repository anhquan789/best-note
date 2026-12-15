import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/router/guards.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../../core/state/app_state.dart' show CurrentRoleNotifier;
import '../fake/fake_auth_repository.dart';
import '../local/local_auth_repository.dart';
import 'reminder_providers.dart' show releaseModeProvider;
import '../repositories/auth_repository.dart';

/// Bản release phải nối Firebase Auth thật (M1); chỉ debug/test/flavor dev dùng bản giả.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // Release chưa nối Firebase Auth: phiên cục bộ một người dùng (R0), không dùng bản giả mạo danh.
  if (ref.watch(releaseModeProvider)) return LocalAuthRepository(prefs: ref.watch(sharedPreferencesProvider));
  return FakeAuthRepository();
});

/// Đang dùng phiên cục bộ (chưa nối đăng nhập đám mây): màn đăng nhập chỉ cho "Dùng trên máy này", không giả vờ có Google/Apple.
final localAuthModeProvider = Provider<bool>((ref) => ref.watch(authRepositoryProvider) is LocalAuthRepository);

/// Vai trò ở bản chưa có đăng nhập đám mây: người dùng duy nhất của máy là Chủ sở hữu dữ liệu cục bộ của mình (nếu để mặc định
/// "chỉ xem" thì sau khi tạo không gian vẫn không tạo/sửa được gì). Có đăng nhập thật thì vai trò phải đọc từ thành viên (M1) nên giữ mặc định.
class LocalModeRoleNotifier extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => ref.watch(localAuthModeProvider) ? WorkspaceRole.owner : WorkspaceRole.viewer;
}

/// Trạng thái giao diện của luồng đăng nhập: đang chờ ([busy]) hoặc lỗi gần nhất ([error]; null kể cả khi người dùng tự hủy).
class AuthUiState {
  const AuthUiState({this.busy = false, this.error});
  final bool busy;
  final AuthErrorCode? error;
}

/// Nối [AuthRepository] với [sessionProvider] (cổng điều hướng). Không đụng tới bước đồng ý và chọn không gian.
class AuthController extends Notifier<AuthUiState> {
  Future<bool>? _inFlight;

  @override
  AuthUiState build() {
    final repo = ref.watch(authRepositoryProvider);
    // Phiên bị mất ở nơi khác (hết hạn, đăng xuất từ xa) thì app cũng đăng xuất.
    final sub = repo.authStateChanges.listen((u) {
      if (u == null && ref.read(sessionProvider).signedIn) ref.read(sessionProvider.notifier).signOut();
    });
    ref.onDispose(sub.cancel);
    // Có phiên sẵn (khởi động lại app): vào thẳng trạng thái đã đăng nhập. Không sửa provider khác ngay trong build.
    if (repo.currentUser != null) {
      Future.microtask(() {
        if (ref.mounted) ref.read(sessionProvider.notifier).signIn();
      });
    }
    return const AuthUiState();
  }

  /// Đăng nhập bằng [kind]. Trả true nếu thành công. Người dùng hủy → false và KHÔNG có lỗi. Bấm đúp/gọi chồng dùng chung một lần gọi.
  Future<bool> signInWith(AuthProviderKind kind) => _run(() => ref.read(authRepositoryProvider).signIn(kind));

  /// Đăng nhập lại bằng nhà cung cấp trước đó (màn phiên hết hạn).
  Future<bool> reauthenticate() => _run(() => ref.read(authRepositoryProvider).reauthenticate());

  Future<bool> _run(Future<AuthUser> Function() op) => _inFlight ??= _attempt(op).whenComplete(() => _inFlight = null);

  Future<bool> _attempt(Future<AuthUser> Function() op) async {
    state = const AuthUiState(busy: true);
    try {
      await op();
      if (!ref.mounted) return true;
      ref.read(sessionProvider.notifier).signIn();
      state = const AuthUiState();
      return true;
    } on AuthException catch (e) {
      if (ref.mounted) state = AuthUiState(error: e.code == AuthErrorCode.cancelled ? null : e.code);
      return false;
    } catch (_) {
      if (ref.mounted) state = const AuthUiState(error: AuthErrorCode.unknown);
      return false;
    }
  }

  /// Đăng xuất khỏi repository rồi xóa phiên và đích đã lưu. Gọi khi đã đăng xuất không ném.
  Future<void> signOut() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      // Dù máy chủ không trả lời, app vẫn phải thoát phiên cục bộ.
    }
    if (!ref.mounted) return;
    ref.read(sessionProvider.notifier).signOut();
    state = const AuthUiState();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthUiState>(AuthController.new);

/// Người dùng đang đăng nhập để hiện ở màn Tài khoản. Bản release chưa nối Firebase nên repository ném lỗi: coi như chưa có người dùng.
final currentAccountProvider = Provider<AuthUser?>((ref) {
  try {
    return ref.watch(authRepositoryProvider).currentUser;
  } catch (_) {
    return null;
  }
});

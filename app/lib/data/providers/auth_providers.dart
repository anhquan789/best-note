import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/router/guards.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../../core/state/app_state.dart' show CurrentRoleNotifier;
import '../auth/provider_sign_in.dart';
import '../fake/fake_auth_repository.dart';
import '../local/local_auth_repository.dart';
import 'reminder_providers.dart' show releaseModeProvider;
import '../firebase/firebase_auth_gateway.dart';
import '../firebase/firebase_auth_repository.dart';
import '../firebase/plugin_firebase_auth_gateway.dart';
import '../repositories/auth_repository.dart';
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider, pendingProfileNamesProvider;
import '../workspace/last_workspace.dart';

/// Firebase đã khởi tạo thành công và flavor có project (dev/staging); `bootstrap` ghi đè bằng kết quả `initFirebase`. Prod và khi khởi tạo lỗi: false.
final firebaseReadyProvider = Provider<bool>((_) => false);

/// Lý do `initFirebase` thất bại (kiểu lỗi + thông điệp, đã cắt ngắn) để Trung tâm đồng bộ nêu đúng nguyên nhân; null khi thành công, chưa thử hoặc flavor không có project.
final firebaseInitErrorProvider = Provider<String?>((_) => null);

/// Cổng tới Firebase Auth; chỉ được dựng khi [firebaseReadyProvider] true. Test ghi đè bằng cổng giả.
final firebaseAuthGatewayProvider = Provider<FirebaseAuthGateway>((_) => PluginFirebaseAuthGateway());

/// Cổng Google/Apple theo loại. Mặc định "chưa có trong bản này": nút hiện lý do, KHÔNG dùng bản giả âm thầm. Bản thật (google_sign_in, sign_in_with_apple) ghi đè ở bootstrap; test ghi đè bằng bản giả.
final providerSignInsProvider = Provider<Map<AuthProviderKind, ProviderSignIn>>((_) => const {
      AuthProviderKind.google: UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notBuilt),
      AuthProviderKind.apple: UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.notBuilt),
    });

/// Nút Google/Apple dùng được không. Có Firebase: theo cổng nhà cung cấp thật (nêu lý do nếu chưa). Không có Firebase (debug/test, bản giả): luôn dùng được.
final providerAvailabilityProvider = Provider.family<ProviderAvailability, AuthProviderKind>((ref, kind) {
  if (!ref.watch(firebaseReadyProvider)) return const ProviderAvailability.available();
  return ref.watch(providerSignInsProvider)[kind]?.availability ?? const ProviderAvailability.unavailable(ProviderUnavailableReason.notBuilt);
});

/// Đăng nhập: Firebase Auth khi Firebase đã khởi tạo (dev/staging), ngược lại release dùng phiên cục bộ và debug/test dùng bản giả.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(firebaseReadyProvider)) {
    return FirebaseAuthRepository(
      ref.watch(firebaseAuthGatewayProvider),
      providers: ref.watch(providerSignInsProvider),
      rememberProfileName: (uid, name) => ref.read(pendingProfileNamesProvider).write(uid, name), // tên chưa ghi được: tự đẩy lại khi mở app/có mạng
    );
  }
  // Release chưa nối Firebase Auth: phiên cục bộ một người dùng (R0), không dùng bản giả mạo danh.
  // Dev/staging chạy dữ liệu thật thì `releaseModeProvider` cũng true (xem `dataModeOverrides`): Firebase lỗi thì dùng phiên cục bộ, không mạo danh bằng bản giả.
  if (ref.watch(releaseModeProvider)) return LocalAuthRepository(prefs: ref.watch(sharedPreferencesProvider));
  return FakeAuthRepository();
});

/// Đang dùng phiên cục bộ (chưa nối đăng nhập đám mây): màn đăng nhập chỉ cho "Dùng trên máy này", không giả vờ có Google/Apple.
final localAuthModeProvider = Provider<bool>((ref) => ref.watch(authRepositoryProvider) is LocalAuthRepository);

/// Vai trò khi người dùng duy nhất của máy ([soleUserModeProvider]) là Chủ sở hữu dữ liệu trên máy của mình (nếu để mặc định "chỉ xem" thì
/// sau khi tạo không gian vẫn không tạo/sửa được gì). Khi có thành viên thật (R3) vai trò phải đọc từ `members/{uid}`.
class LocalModeRoleNotifier extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() {
    final uid = ref.watch(cloudAdminUidProvider); // đổi tài khoản/đăng xuất: bỏ vai của không gian chung, cùng lúc mã không gian đổi theo
    // Mở lại vào không gian chung: dùng vai đã nhớ; chưa biết thì chỉ xem, không bao giờ tự nhận quyền chủ sở hữu (Q267).
    final last = uid == null ? null : LastWorkspace.read(ref.read(sharedPreferencesProvider), uid);
    if (last != null) return last.role ?? WorkspaceRole.viewer;
    return ref.watch(soleUserModeProvider) ? WorkspaceRole.owner : WorkspaceRole.viewer;
  }
}

/// Đăng nhập bằng email/mật khẩu, null khi không dùng Firebase.
final emailAuthProvider = Provider<EmailPasswordAuth?>((ref) {
  final r = ref.watch(authRepositoryProvider);
  return r is EmailPasswordAuth ? r as EmailPasswordAuth : null;
});

/// Người dùng duy nhất của máy: phiên cục bộ hoặc Firebase (chưa có thành viên thật `members/{uid}`; R3 mới có nhiều người). Họ là Chủ sở hữu
/// dữ liệu trên máy của mình. Bản giả (debug/test) thì không.
final soleUserModeProvider = Provider<bool>((ref) {
  final r = ref.watch(authRepositoryProvider);
  return r is LocalAuthRepository || r is FirebaseAuthRepository;
});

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
    var uid = _currentUid();
    final sub = repo.authStateChanges.listen((u) {
      if (u != null) uid = u.id;
      if (u == null && ref.read(sessionProvider).signedIn) ref.read(sessionProvider.notifier).loseSession(uid: uid);
    });
    ref.onDispose(sub.cancel);
    // Có phiên sẵn (khởi động lại app): vào thẳng trạng thái đã đăng nhập. Không sửa provider khác ngay trong build.
    if (repo.currentUser != null) {
      Future.microtask(() {
        if (ref.mounted) ref.read(sessionProvider.notifier).signIn(uid: _currentUid());
      });
    }
    return const AuthUiState();
  }

  /// Đăng nhập bằng [kind]. Trả true nếu thành công. Người dùng hủy → false và KHÔNG có lỗi. Bấm đúp/gọi chồng dùng chung một lần gọi.
  Future<bool> signInWith(AuthProviderKind kind) => _run(() => ref.read(authRepositoryProvider).signIn(kind));

  /// Đăng nhập lại bằng nhà cung cấp trước đó (màn phiên hết hạn).
  Future<bool> reauthenticate() => _run(() => ref.read(authRepositoryProvider).reauthenticate());

  EmailPasswordAuth _email() => ref.read(emailAuthProvider) ?? (throw const AuthException(AuthErrorCode.unknown));

  Future<bool> signInWithEmail(String email, String password) => _run(() async => _email().signInWithEmail(email, password));

  Future<bool> signUpWithEmail(String email, String password) => _run(() async => _email().signUpWithEmail(email, password));

  /// Gửi thư đặt lại mật khẩu. Không đổi phiên; lỗi để lại trong [AuthUiState.error].
  Future<bool> sendPasswordReset(String email) async {
    state = const AuthUiState(busy: true);
    try {
      await _email().sendPasswordReset(email);
      if (ref.mounted) state = const AuthUiState();
      return true;
    } on AuthException catch (e) {
      if (ref.mounted) state = AuthUiState(error: e.code);
      return false;
    } catch (_) {
      if (ref.mounted) state = const AuthUiState(error: AuthErrorCode.unknown);
      return false;
    }
  }

  Future<bool> _run(Future<AuthUser> Function() op) => _inFlight ??= _attempt(op).whenComplete(() => _inFlight = null);

  Future<bool> _attempt(Future<AuthUser> Function() op) async {
    state = const AuthUiState(busy: true);
    try {
      final user = await op();
      if (!ref.mounted) return true;
      ref.read(sessionProvider.notifier).signIn(uid: user.id);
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

  /// Bản release chưa nối Firebase có repository ném lỗi khi hỏi người dùng: coi như không có.
  String? _currentUid() {
    try {
      return ref.read(authRepositoryProvider).currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  /// Đăng xuất khỏi repository rồi xóa phiên và đích đã lưu. Gọi khi đã đăng xuất không ném.
  Future<void> signOut() async {
    // Đăng xuất thì bỏ tên chưa đẩy của tài khoản này.
    final uid = _currentUid();
    if (uid != null) await ref.read(pendingProfileNamesProvider).clear(uid);
    if (!ref.mounted) return;
    // Tự đăng xuất: mất phiên do chính mình, không phải hết phiên.
    ref.read(sessionProvider.notifier).expectSessionLoss();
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

/// Lời báo lỗi đăng nhập đang hiện trên màn đăng nhập: CHỈ MỘT, thuộc về cách vừa thử (biểu mẫu email hoặc nút Google/Apple).
/// Thử cách khác là lời báo cũ mất, để hai ô không báo lệch nhau (Q348). Rời màn là xóa.
typedef LoginFailure = ({bool fromEmail, AuthErrorCode code});

class LoginFailureNotifier extends Notifier<LoginFailure?> {
  @override
  LoginFailure? build() => null;
  void show(bool fromEmail, AuthErrorCode code) => state = (fromEmail: fromEmail, code: code);
  void clear() => state = null;
}

final loginFailureProvider = NotifierProvider.autoDispose<LoginFailureNotifier, LoginFailure?>(LoginFailureNotifier.new);

/// Người dùng đang đăng nhập để hiện ở màn Tài khoản. Bản release chưa nối Firebase nên repository ném lỗi: coi như chưa có người dùng.
final currentAccountProvider = Provider<AuthUser?>((ref) {
  try {
    return ref.watch(authRepositoryProvider).currentUser;
  } catch (_) {
    return null;
  }
});

/// Tài khoản vừa hết phiên (hoặc đang đăng nhập) để màn "phiên hết hạn" nêu đúng email và nhà cung cấp; null nếu chưa biết.
/// autoDispose: mỗi lần mở màn đọc lại, không giữ tài khoản của lần hết phiên trước.
final expiredAccountProvider = Provider.autoDispose<AuthUser?>((ref) {
  try {
    final r = ref.watch(authRepositoryProvider);
    return r is LastUserAware ? (r as LastUserAware).lastUser : r.currentUser;
  } catch (_) {
    return null;
  }
});

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/local/local_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/bootstrap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// LOGIC-FIRST L2: chọn repository đăng nhập theo việc khởi tạo Firebase, và các hệ quả (id người dùng, vai trò).
void main() {
  ProviderContainer make({bool release = true, bool ready = false, FakeFirebaseAuthGateway? gw}) {
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(release),
      firebaseReadyProvider.overrideWithValue(ready),
      firebaseAuthGatewayProvider.overrideWithValue(gw ?? FakeFirebaseAuthGateway()),
      bootRoleOverride(debug: false),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  group('chọn repository', () {
    test('Firebase khởi tạo thành công (dev/staging): FirebaseAuthRepository, kể cả ở release', () {
      expect(make(ready: true).read(authRepositoryProvider), isA<FirebaseAuthRepository>());
      expect(make(release: false, ready: true).read(authRepositoryProvider), isA<FirebaseAuthRepository>());
    });
    test('Firebase không khởi tạo được hoặc flavor prod (ready=false): release giữ phiên cục bộ', () {
      expect(make().read(authRepositoryProvider), isA<LocalAuthRepository>());
    });
    test('debug/test không có Firebase: vẫn bản giả', () {
      expect(make(release: false).read(authRepositoryProvider), isA<FakeAuthRepository>());
    });
    test('emailAuthProvider: có khi dùng Firebase, null khi cục bộ/giả', () {
      expect(make(ready: true).read(emailAuthProvider), isNotNull);
      expect(make().read(emailAuthProvider), isNull);
      expect(make(release: false).read(emailAuthProvider), isNull);
    });
    test('localAuthModeProvider chỉ true với phiên cục bộ', () {
      expect(make().read(localAuthModeProvider), isTrue);
      expect(make(ready: true).read(localAuthModeProvider), isFalse);
    });
  });

  group('người dùng duy nhất của máy (chưa có thành viên thật)', () {
    test('soleUserMode: cục bộ và Firebase đều true; bản giả false', () {
      expect(make().read(soleUserModeProvider), isTrue);
      expect(make(ready: true).read(soleUserModeProvider), isTrue);
      expect(make(release: false).read(soleUserModeProvider), isFalse);
    });
    test('vai trò: Chủ sở hữu khi là người dùng duy nhất (Firebase cũng vậy, tới khi có members/{uid}); bản giả chỉ xem', () {
      expect(make(ready: true).read(currentRoleProvider), WorkspaceRole.owner);
      expect(make().read(currentRoleProvider), WorkspaceRole.owner);
      expect(make(release: false).read(currentRoleProvider), WorkspaceRole.viewer);
    });
    test('currentUserIdProvider: "local" khi chưa đăng nhập; sau đăng nhập Firebase là uid', () async {
      final gw = FakeFirebaseAuthGateway();
      final c = make(ready: true, gw: gw);
      c.read(sessionProvider);
      expect(c.read(currentUserIdProvider), 'local');
      final signed = await (c.read(emailAuthProvider)!).signUpWithEmail('a@example.com', 'secret1');
      c.read(sessionProvider.notifier).signIn();
      expect(c.read(currentUserIdProvider), signed.id);
      expect(signed.id, isNot('local'));
    });
  });

  group('AuthController với email', () {
    test('đăng ký/đăng nhập thành công → session đăng nhập; sai mật khẩu → lỗi wrongCredentials, session không đổi', () async {
      final c = make(ready: true);
      final ctl = c.read(authControllerProvider.notifier);
      expect(await ctl.signUpWithEmail('a@example.com', 'secret1'), isTrue);
      expect(c.read(sessionProvider).signedIn, isTrue);
      await ctl.signOut();
      expect(c.read(sessionProvider).signedIn, isFalse);
      expect(await ctl.signInWithEmail('a@example.com', 'sai-roi'), isFalse);
      expect(c.read(authControllerProvider).error, AuthErrorCode.wrongCredentials);
      expect(c.read(sessionProvider).signedIn, isFalse);
      expect(await ctl.signInWithEmail('a@example.com', 'secret1'), isTrue);
    });
    test('đặt lại mật khẩu: true khi gửi được; lỗi mạng → false kèm mã', () async {
      final gw = FakeFirebaseAuthGateway();
      final c = make(ready: true, gw: gw);
      final ctl = c.read(authControllerProvider.notifier);
      expect(await ctl.sendPasswordReset('a@example.com'), isTrue);
      gw.failNext('network-request-failed');
      expect(await ctl.sendPasswordReset('a@example.com'), isFalse);
      expect(c.read(authControllerProvider).error, AuthErrorCode.network);
    });
    test('không dùng Firebase (cục bộ): các lệnh email báo lỗi unknown thay vì ném', () async {
      final c = make();
      expect(await c.read(authControllerProvider.notifier).signInWithEmail('a@example.com', 'secret1'), isFalse);
      expect(c.read(authControllerProvider).error, AuthErrorCode.unknown);
    });
    test('phiên có sẵn khi mở lại app: AuthController khôi phục trạng thái đăng nhập', () async {
      final gw = FakeFirebaseAuthGateway()..restore(email: 'a@example.com');
      final c = make(ready: true, gw: gw);
      c.read(authControllerProvider);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(sessionProvider).signedIn, isTrue);
    });
  });
}

import 'dart:io';

import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const email = 'lan.anh@example.com', pw = 'mat-khau-bi-mat';

/// LOGIC-FIRST L2 (Q148): đăng nhập Email/Password qua cổng giả của FirebaseAuth (không mạng).
void main() {
  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository repo;
  setUp(() {
    gw = FakeFirebaseAuthGateway();
    repo = FirebaseAuthRepository(gw);
  });

  Future<void> expectCode(Future<Object?> f, AuthErrorCode code) => expectLater(f, throwsA(isA<AuthException>().having((e) => e.code, 'code', code)));

  group('luồng chính', () {
    test('chưa đăng nhập: currentUser null', () => expect(repo.currentUser, isNull));
    test('đăng ký: tạo tài khoản, đăng nhập luôn, người dùng có uid, email, provider password', () async {
      final u = await repo.signUpWithEmail(email, pw);
      expect((u.email, u.provider), (email, AuthProviderKind.password));
      expect(u.id, isNotEmpty);
      expect(repo.currentUser?.id, u.id);
    });
    test('đăng nhập đúng; sai mật khẩu → wrongCredentials; email lạ cũng wrongCredentials (không lộ tài khoản có tồn tại)', () async {
      await repo.signUpWithEmail(email, pw);
      await repo.signOut();
      expect((await repo.signInWithEmail(email, pw)).email, email);
      await repo.signOut();
      await expectCode(repo.signInWithEmail(email, 'sai-roi'), AuthErrorCode.wrongCredentials);
      await expectCode(repo.signInWithEmail('khong-co@example.com', pw), AuthErrorCode.wrongCredentials);
      expect(repo.currentUser, isNull);
    });
    test('email gõ thừa khoảng trắng và hoa/thường được chuẩn hóa trước khi gửi', () async {
      await repo.signUpWithEmail('  Lan.Anh@Example.com ', pw);
      expect(gw.lastEmail, email);
    });
    test('đăng xuất: mất người dùng và phát null; đăng xuất khi chưa đăng nhập không ném', () async {
      await repo.signOut();
      await repo.signUpWithEmail(email, pw);
      final events = <AuthUser?>[];
      final sub = repo.authStateChanges.listen(events.add);
      await repo.signOut();
      expect(repo.currentUser, isNull);
      expect(events, [null]);
      await sub.cancel();
    });
    test('authStateChanges chỉ phát khi ĐỔI (không phát giá trị ban đầu); đăng nhập phát người dùng', () async {
      gw.restore(email: email);
      final events = <AuthUser?>[];
      final sub = repo.authStateChanges.listen(events.add);
      await Future<void>.delayed(Duration.zero);
      expect(events, isEmpty);
      await repo.signUpWithEmail('khac@example.com', pw);
      expect(events.single?.email, 'khac@example.com');
      await sub.cancel();
    });
    test('phiên bị hủy từ xa (cổng phát null): phát null và mất người dùng', () async {
      await repo.signUpWithEmail(email, pw);
      final events = <AuthUser?>[];
      final sub = repo.authStateChanges.listen(events.add);
      gw.expireRemotely();
      expect(events, [null]);
      expect(repo.currentUser, isNull);
      await sub.cancel();
    });
    test('khôi phục phiên khi mở lại app: cổng đã có người dùng thì currentUser có ngay', () {
      gw.restore(email: email, displayName: 'Lan Anh');
      final r = FirebaseAuthRepository(gw);
      expect((r.currentUser?.email, r.currentUser?.name), (email, 'Lan Anh'));
    });
    test('tên hiển thị trống thì name rỗng (không bịa tên)', () async {
      expect((await repo.signUpWithEmail(email, pw)).name, '');
    });
    test('gửi thư đặt lại mật khẩu: cổng nhận đúng email; email không có tài khoản vẫn coi như đã gửi (không lộ)', () async {
      await repo.signUpWithEmail(email, pw);
      await repo.sendPasswordReset(email);
      await repo.sendPasswordReset('khong-co@example.com');
      expect(gw.resetSent, [email, 'khong-co@example.com']);
    });
    test('reauthenticate cần mật khẩu nên báo sessionExpired (UI đưa về màn đăng nhập)', () async {
      await expectCode(repo.reauthenticate(), AuthErrorCode.sessionExpired);
    });
    test('signIn theo Google/Apple khi chưa nối cổng nhà cung cấp: notConfigured, không đăng nhập', () async {
      await expectCode(repo.signIn(AuthProviderKind.google), AuthErrorCode.notConfigured);
      expect(repo.currentUser, isNull);
    });
  });

  group('ánh xạ mã lỗi Firebase → AuthErrorCode', () {
    const table = {
      'invalid-email': AuthErrorCode.invalidEmail,
      'wrong-password': AuthErrorCode.wrongCredentials,
      'invalid-credential': AuthErrorCode.wrongCredentials,
      'invalid-login-credentials': AuthErrorCode.wrongCredentials,
      'user-not-found': AuthErrorCode.wrongCredentials,
      'email-already-in-use': AuthErrorCode.emailInUse,
      'weak-password': AuthErrorCode.weakPassword,
      'too-many-requests': AuthErrorCode.tooManyRequests,
      'user-disabled': AuthErrorCode.accountDisabled,
      'network-request-failed': AuthErrorCode.network,
      'user-token-expired': AuthErrorCode.sessionExpired,
      'requires-recent-login': AuthErrorCode.sessionExpired,
      'operation-not-allowed': AuthErrorCode.notConfigured,
      'mã-lạ-chưa-từng-thấy': AuthErrorCode.unknown,
    };
    for (final e in table.entries) {
      test('${e.key} → ${e.value.name}', () {
        expect(authCodeOfFirebase(e.key), e.value);
      });
      test('qua repository: ${e.key}', () async {
        gw.failNext(e.key);
        await expectCode(repo.signInWithEmail(email, pw), e.value);
      });
    }
    test('lỗi không phải của Firebase (ngoại lệ bất ngờ) → unknown, không rò chuỗi gốc', () async {
      gw.failNextWith(StateError('lỗi lạ có $email và $pw'));
      await expectLater(repo.signInWithEmail(email, pw), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.unknown)));
    });
  });

  group('quyền riêng tư: không để email/mật khẩu lọt vào thông báo lỗi', () {
    test('AuthException do repository ném không mang thông báo gốc của cổng (có thể chứa email)', () async {
      gw.failNextWith(AuthGatewayException('wrong-password', 'The password is invalid for $email / $pw'));
      try {
        await repo.signInWithEmail(email, pw);
        fail('phải ném');
      } on AuthException catch (e) {
        expect(e.toString(), isNot(contains(email)));
        expect(e.toString(), isNot(contains(pw)));
        expect(e.message, isEmpty);
      }
    });
    test('mã nguồn lớp Firebase không ghi log/analytics/print', () {
      // Bắt cả việc ai đó sau này thêm print/debugPrint/log hay analytics vào đường đăng nhập.
      for (final f in ['firebase_auth_repository.dart', 'firebase_auth_gateway.dart']) {
        final src = _read('lib/data/firebase/$f');
        for (final bad in ['print(', 'debugPrint(', 'developer.log', 'analytics', 'crashReporter', 'ErrorLog']) {
          expect(src.contains(bad), isFalse, reason: '$f chứa $bad');
        }
      }
    });
  });
}

String _read(String path) => File(path).readAsStringSync();

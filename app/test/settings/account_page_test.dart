import 'dart:async';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/settings/account_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const google = AuthUser(id: 'u1', name: 'Quân Phạm', email: 'quan@example.com', provider: AuthProviderKind.google);
const apple = AuthUser(id: 'u2', name: 'hạ vy', email: 'vy@example.com', provider: AuthProviderKind.apple);

/// Bản thật ở release ném UnimplementedError (chưa nối Firebase); màn không được sập vì điều đó.
class _Throwing implements AuthRepository {
  @override
  AuthUser? get currentUser => throw UnimplementedError('chưa nối');
  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();
  @override
  Future<AuthUser> signIn(AuthProviderKind kind) => throw UnimplementedError();
  @override
  Future<AuthUser> reauthenticate() => throw UnimplementedError();
  @override
  Future<void> signOut() async {}
}

Future<void> open(WidgetTester tester, AuthRepository repo, {double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [authRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: AccountPage()),
    ),
  ));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Tài khoản và đăng nhập" dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'account');
    expect(item.route, '/settings/account');
  });

  group('currentAccountProvider', () {
    ProviderContainer make(AuthRepository r) {
      final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(r)]);
      addTearDown(c.dispose);
      return c;
    }

    test('trả người dùng của repository; chưa đăng nhập thì null', () {
      expect(make(FakeAuthRepository(initial: google)).read(currentAccountProvider), google);
      expect(make(FakeAuthRepository()).read(currentAccountProvider), isNull);
    });

    test('repository chưa nối (ném lỗi) thì null thay vì sập', () {
      expect(make(_Throwing()).read(currentAccountProvider), isNull);
    });
  });

  group('AccountPage', () {
    testWidgets('đã đăng nhập Google: tên, email, nhà cung cấp, chữ cái đầu và ghi chú không có mật khẩu', (tester) async {
      await open(tester, FakeAuthRepository(initial: google));
      expect(find.text('Quân Phạm'), findsOneWidget);
      expect(find.text('quan@example.com'), findsOneWidget);
      expect(find.text('Đăng nhập bằng Google'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('account-initial'))).data, 'Q');
      expect(find.byKey(const Key('account-no-password')), findsOneWidget);
      expect(find.byKey(const Key('account-signed-out')), findsNothing);
    });

    testWidgets('Apple: nhãn đúng và chữ cái đầu viết hoa', (tester) async {
      await open(tester, FakeAuthRepository(initial: apple));
      expect(find.text('Đăng nhập bằng Apple'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('account-initial'))).data, 'H');
    });

    testWidgets('chưa đăng nhập hoặc repository chưa nối: báo chưa đăng nhập, không hiện tên/email', (tester) async {
      for (final repo in <AuthRepository>[FakeAuthRepository(), _Throwing()]) {
        await open(tester, repo);
        expect(find.byKey(const Key('account-signed-out')), findsOneWidget);
        expect(find.byKey(const Key('account-initial')), findsNothing);
      }
    });

    testWidgets('chữ 200% không tràn, kể cả tên và email dài', (tester) async {
      await open(
        tester,
        FakeAuthRepository(initial: const AuthUser(id: 'u3', name: 'Nguyễn Thị Hồng Nhung Trần Lê Phạm Hoàng', email: 'nguyen.thi.hong.nhung.tran.le.pham@congty-rat-dai.example.com', provider: AuthProviderKind.google)),
        scale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });
}

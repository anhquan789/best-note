import 'dart:async';

import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

Future<GoRouter> pumpLogin(WidgetTester tester, FakeAuthRepository repo) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/login', routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/consent', builder: (_, _) => const Scaffold(body: Text('màn đồng ý'))),
  ]);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [authRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await tester.pump();
  return router;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('chạm Google: đăng nhập bằng repository giả rồi sang màn đồng ý', (tester) async {
    final repo = FakeAuthRepository();
    final router = await pumpLogin(tester, repo);
    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/consent');
    expect(repo.currentUser?.provider, AuthProviderKind.google);
  });

  testWidgets('chạm Apple dùng nhà cung cấp Apple', (tester) async {
    final repo = FakeAuthRepository();
    await pumpLogin(tester, repo);
    await tester.tap(find.text('Đăng nhập bằng Apple'));
    await tester.pumpAndSettle();
    expect(repo.currentUser?.provider, AuthProviderKind.apple);
  });

  testWidgets('hủy: ở lại màn đăng nhập, không thông báo lỗi', (tester) async {
    final repo = FakeAuthRepository()..failNext(AuthErrorCode.cancelled);
    final router = await pumpLogin(tester, repo);
    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/login');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('lỗi mạng: ở lại và báo bằng thông báo rõ ràng', (tester) async {
    final repo = FakeAuthRepository()..failNext(AuthErrorCode.network);
    final router = await pumpLogin(tester, repo);
    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/login');
    expect(find.text('Không có mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
  });

  testWidgets('lỗi lạ: thông báo chung, vẫn thử lại được', (tester) async {
    final repo = FakeAuthRepository()..throwNext(StateError('boom'));
    final router = await pumpLogin(tester, repo);
    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập chưa thành công. Hãy thử lại.'), findsOneWidget);
    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/consent');
  });

  testWidgets('bấm đúp nhanh chỉ gọi repository một lần', (tester) async {
    final gate = Completer<void>();
    final repo = FakeAuthRepository(gate: gate);
    await pumpLogin(tester, repo);
    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pump();
    await tester.tap(find.text('Đăng nhập bằng Apple'));
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(repo.signInCalls, 1);
  });
}

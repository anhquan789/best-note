import 'dart:async';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/login_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

Finder k(String key) => find.byKey(Key(key));

class Rig {
  Rig(this.gw, this.google, this.apple, this.router);
  final FakeFirebaseAuthGateway gw;
  final ProviderSignIn google, apple;
  final GoRouter router;
}

Future<Rig> pump(WidgetTester tester,
    {ProviderSignIn? google, ProviderSignIn? apple, FakeFirebaseAuthGateway? gw, String lang = 'vi', bool dark = false, double scale = 1}) async {
  final g = gw ?? FakeFirebaseAuthGateway();
  final gp = google ?? FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An Nguyen');
  final ap = apple ?? FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example', givenName: 'Lan', familyName: 'Tran');
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/login', routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/consent', builder: (_, _) => const Scaffold(body: Text('màn đồng ý'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      releaseModeProvider.overrideWithValue(true),
      firebaseReadyProvider.overrideWithValue(true),
      firebaseAuthGatewayProvider.overrideWithValue(g),
      providerSignInsProvider.overrideWithValue({AuthProviderKind.google: gp, AuthProviderKind.apple: ap}),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  return Rig(g, gp, ap, router);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.pump();
  await tester.tap(k(key));
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('Firebase: có ô email và hai nút Google/Apple, vùng chạm ≥ 44', (tester) async {
    await pump(tester);
    expect(k('login-email'), findsOneWidget);
    for (final key in ['login-google', 'login-apple']) {
      await tester.ensureVisible(k(key));
      expect(tester.getSize(k(key)).height, greaterThanOrEqualTo(44));
    }
    expect(find.text('Đăng nhập bằng Google'), findsOneWidget);
  });

  testWidgets('chạm Google: đăng nhập thật qua cổng rồi sang màn đồng ý', (tester) async {
    final r = await pump(tester);
    await tapKey(tester, 'login-google');
    await tester.pumpAndSettle();
    expect(r.router.state.uri.path, '/consent');
    expect(r.gw.calls, contains('signInWithCredential'));
  });

  testWidgets('chạm Apple: tên lần đầu được ghi vào hồ sơ', (tester) async {
    final r = await pump(tester);
    await tapKey(tester, 'login-apple');
    await tester.pumpAndSettle();
    expect(r.router.state.uri.path, '/consent');
    expect(r.gw.calls, contains('updateDisplayName'));
  });

  testWidgets('chưa khả dụng: nút vô hiệu, hiện lý do, chạm không làm gì', (tester) async {
    final r = await pump(tester,
        google: const UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notBuilt),
        apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.platformUnsupported));
    expect(k('login-google-reason'), findsOneWidget);
    expect(find.text('Chưa khả dụng trong bản này'), findsOneWidget);
    expect(find.text('Chưa hỗ trợ trên thiết bị này'), findsOneWidget);
    await tapKey(tester, 'login-google');
    expect(r.router.state.uri.path, '/login');
    expect(r.gw.calls, isEmpty);
  });

  testWidgets('hủy: ở lại, không báo lỗi', (tester) async {
    final g = FakeProviderSignIn.google(email: 'an@gmail.example')..failNext(ProviderFailure.cancelled);
    final r = await pump(tester, google: g);
    await tapKey(tester, 'login-google');
    expect(r.router.state.uri.path, '/login');
    expect(k('login-provider-error'), findsNothing);
  });

  testWidgets('mất mạng: báo lỗi mạng', (tester) async {
    final g = FakeProviderSignIn.google(email: 'an@gmail.example')..failNext(ProviderFailure.network);
    await pump(tester, google: g);
    await tapKey(tester, 'login-google');
    expect(find.text('Không có mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
  });

  testWidgets('thiếu cấu hình khi bấm: báo chưa cấu hình', (tester) async {
    final g = FakeProviderSignIn.google(email: 'an@gmail.example')..failNext(ProviderFailure.notConfigured);
    await pump(tester, google: g);
    await tapKey(tester, 'login-google');
    expect(find.textContaining('chưa được cấu hình'), findsOneWidget);
  });

  testWidgets('email đã có tài khoản mật khẩu: hướng dẫn liên kết', (tester) async {
    final gw = FakeFirebaseAuthGateway()..addAccount('an@gmail.example', 'matkhau1');
    await pump(tester, gw: gw);
    await tapKey(tester, 'login-google');
    expect(find.textContaining('đăng nhập bằng cách đó'), findsOneWidget);
  });

  testWidgets('đang tải: cả hai nút vô hiệu, bấm đúp chỉ gọi một lần', (tester) async {
    final gw = FakeFirebaseAuthGateway()..gate = Completer<void>();
    final google = FakeProviderSignIn.google(email: 'an@gmail.example');
    await pump(tester, gw: gw, google: google);
    await tapKey(tester, 'login-google');
    await tapKey(tester, 'login-apple');
    expect(google.calls, 1);
    expect(k('login-providers-busy'), findsOneWidget);
    gw.gate!.complete();
    await tester.pumpAndSettle();
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('$lang: nút và lý do dịch đủ', (tester) async {
      await pump(tester,
          lang: lang,
          google: const UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notBuilt),
          apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.notConfigured));
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l.authSignInGoogle), findsOneWidget);
      expect(find.text(l.authProviderUnavailableNotBuilt), findsOneWidget);
      expect(find.text(l.authProviderUnavailableNotConfigured), findsOneWidget);
      expect(l.authProviderUnavailableNotBuilt, isNot(contains('Chưa')));
    });
  }

  testWidgets('chữ 200% + tối: không tràn', (tester) async {
    await pump(tester, scale: 2, dark: true, google: const UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notBuilt));
    await tester.ensureVisible(k('login-apple'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a11y: nút nêu cả lý do khi chưa khả dụng', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, google: const UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notBuilt));
    await tester.ensureVisible(k('login-google'));
    expect(find.bySemanticsLabel(RegExp('Google.*Chưa khả dụng')), findsOneWidget);
    h.dispose();
  });
}

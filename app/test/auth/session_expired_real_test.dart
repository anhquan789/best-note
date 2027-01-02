import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/router/guards.dart' show sessionProvider;
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/session_expired_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Màn phiên hết hạn dùng dữ liệu thật: email và nhà cung cấp của tài khoản vừa hết phiên (không còn email giả, không còn logo Google cứng).
void main() {
  setUpAll(loadTestFonts);

  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository auth;
  late FakeProviderSignIn google;

  Future<GoRouter> boot(WidgetTester tester, {AuthProviderKind? signedWith, bool expire = true, String lang = 'vi', bool dark = false, double scale = 1}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    gw = FakeFirebaseAuthGateway()..addAccount('mk@x.example', 'matkhau1');
    google = FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An');
    auth = FirebaseAuthRepository(gw, providers: {
      AuthProviderKind.google: google,
      AuthProviderKind.apple: FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example'),
    });
    if (signedWith == AuthProviderKind.password) await auth.signInWithEmail('mk@x.example', 'matkhau1');
    if (signedWith == AuthProviderKind.google || signedWith == AuthProviderKind.apple) await auth.signIn(signedWith!);
    if (signedWith != null && expire) gw.expireRemotely();
    final router = GoRouter(initialLocation: '/session-expired', routes: [
      GoRoute(path: '/session-expired', builder: (_, _) => const SessionExpiredPage()),
      GoRoute(path: '/notes/n1', builder: (_, _) => const Scaffold(body: Text('GHI CHU N1'))),
      GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('GHI CHU'))),
      GoRoute(path: '/login', builder: (_, _) => const Scaffold(body: Text('DANG NHAP'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    return router;
  }

  testWidgets('Google vừa hết phiên: hiện email thật, nút Tiếp tục bằng Google; không còn email giả', (tester) async {
    await boot(tester, signedWith: AuthProviderKind.google);
    expect(find.text('an@gmail.example'), findsOneWidget);
    expect(find.text('quan@example.com'), findsNothing);
    expect(find.byKey(const Key('expired-continue-google')), findsOneWidget);
    expect(find.byKey(const Key('expired-continue-apple')), findsNothing);
  });

  testWidgets('Apple hết phiên: nút theo Apple (không phải logo Google)', (tester) async {
    await boot(tester, signedWith: AuthProviderKind.apple);
    expect(find.byKey(const Key('expired-continue-apple')), findsOneWidget);
    expect(find.byKey(const Key('expired-continue-google')), findsNothing);
    expect(find.text('x1@privaterelay.appleid.example'), findsOneWidget);
  });

  testWidgets('bấm Tiếp tục: đăng nhập lại thật bằng nhà cung cấp rồi vào /notes', (tester) async {
    final r = await boot(tester, signedWith: AuthProviderKind.google);
    await tester.tap(find.byKey(const Key('expired-continue-google')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(google.calls, 2, reason: 'lần đăng nhập đầu + lần đăng nhập lại');
    expect(r.state.uri.path, '/notes');
    expect(auth.currentUser?.provider, AuthProviderKind.google);
  });

  testWidgets('không bịa số liệu: không nêu số thay đổi hay giờ hết hạn khi app không biết', (tester) async {
    for (final lang in ['vi', 'en', 'ja']) {
      final l = lookupAppLocalizations(Locale(lang));
      expect(l.authExpiredKept, isNot(matches(RegExp(r'\d'))), reason: lang);
      expect(l.authExpiredFooter, isNot(matches(RegExp(r'\d'))), reason: lang);
    }
  });

  test('hết phiên lần hai bằng tài khoản khác: nêu tài khoản mới nhất, không giữ tài khoản lần trước', () async {
    final gw = FakeFirebaseAuthGateway()..addAccount('mk@x.example', 'matkhau1');
    final repo = FirebaseAuthRepository(gw, providers: {AuthProviderKind.google: FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An')});
    final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    await repo.signIn(AuthProviderKind.google);
    gw.expireRemotely();
    await pumpEventQueue();
    final first = c.listen(expiredAccountProvider, (_, _) {});
    expect(first.read()?.email, 'an@gmail.example');
    first.close();
    await pumpEventQueue();
    await repo.signInWithEmail('mk@x.example', 'matkhau1');
    gw.expireRemotely();
    await pumpEventQueue();
    expect(c.read(expiredAccountProvider)?.email, 'mk@x.example');
  });

  test('mở lại app rồi mới hết phiên: vẫn đăng nhập lại được bằng đúng nhà cung cấp', () async {
    final gw = FakeFirebaseAuthGateway();
    final google = FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An');
    await FirebaseAuthRepository(gw, providers: {AuthProviderKind.google: google}).signIn(AuthProviderKind.google);
    final reopened = FirebaseAuthRepository(gw, providers: {AuthProviderKind.google: google});
    gw.expireRemotely();
    await pumpEventQueue();
    expect(reopened.lastUser?.provider, AuthProviderKind.google);
    expect((await reopened.reauthenticate()).email, 'an@gmail.example');
  });

  testWidgets('hủy cửa sổ đăng nhập lại: ở lại màn, không lỗi', (tester) async {
    final r = await boot(tester, signedWith: AuthProviderKind.google);
    google.failNext(ProviderFailure.cancelled);
    await tester.tap(find.byKey(const Key('expired-continue-google')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(r.state.uri.path, '/session-expired');
    expect(find.byKey(const Key('expired-error')), findsNothing);
  });

  testWidgets('mất mạng khi đăng nhập lại: báo lỗi, ở lại màn', (tester) async {
    final r = await boot(tester, signedWith: AuthProviderKind.google);
    google.failNext(ProviderFailure.network);
    await tester.tap(find.byKey(const Key('expired-continue-google')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(r.state.uri.path, '/session-expired');
    expect(find.byKey(const Key('expired-error')), findsOneWidget);
  });

  // Q348: đăng nhập lại hỏng vì nhà cung cấp chưa bật / tài khoản bị khóa / đăng nhập nhầm tài khoản / lỗi lạ: nói rõ, không mã thô, thử lại được.
  for (final c in [('operation-not-allowed', 'chưa được cấu hình'), ('user-disabled', 'khóa'), ('internal-error', 'chưa thành công')]) {
    testWidgets('đăng nhập lại hỏng (${c.$1}): báo rõ, không mã thô, nút bấm lại được', (tester) async {
      final r = await boot(tester, signedWith: AuthProviderKind.google);
      gw.failNext(c.$1);
      await tester.tap(find.byKey(const Key('expired-continue-google')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(r.state.uri.path, '/session-expired');
      final text = tester.widget<Text>(find.byKey(const Key('expired-error'))).data!;
      expect(text, contains(c.$2));
      expect(RegExp(r'operation-not-allowed|user-disabled|internal-error|Exception').hasMatch(text), isFalse, reason: text);
      final before = google.calls;
      await tester.tap(find.byKey(const Key('expired-continue-google')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(google.calls, greaterThan(before));
    });
  }

  testWidgets('tài khoản mật khẩu hoặc chưa biết tài khoản nào: không có nút nhà cung cấp, chỉ "Dùng tài khoản khác"', (tester) async {
    await boot(tester, signedWith: AuthProviderKind.password);
    expect(find.byKey(const Key('expired-continue-google')), findsNothing);
    expect(find.byKey(const Key('expired-continue-apple')), findsNothing);
    expect(find.text('quan@example.com'), findsNothing);
  });

  testWidgets('chưa từng đăng nhập: không có nút, không email giả', (tester) async {
    await boot(tester);
    expect(find.byKey(const Key('expired-continue-google')), findsNothing);
    expect(find.text('quan@example.com'), findsNothing);
  });

  testWidgets('"Dùng tài khoản khác" về màn đăng nhập', (tester) async {
    final r = await boot(tester, signedWith: AuthProviderKind.google);
    await tester.tap(find.text(lookupAppLocalizations(const Locale('vi')).authExpiredOther));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(r.state.uri.path, '/login');
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('$lang, tối, chữ 200%: không tràn', (tester) async {
      await boot(tester, signedWith: AuthProviderKind.google, lang: lang, dark: true, scale: 2);
      expect(find.byKey(const Key('expired-continue-google')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Tiếp tục: về đúng màn đang mở lúc mất phiên (đích đã lưu)', (tester) async {
    await boot(tester, signedWith: AuthProviderKind.google);
    ProviderScope.containerOf(tester.element(find.byType(SessionExpiredPage))).read(sessionProvider.notifier).pendingLocation = '/notes/n1';
    await tester.tap(find.byKey(const Key('expired-continue-google')));
    await tester.pumpAndSettle();
    expect(find.text('GHI CHU N1'), findsOneWidget);
  });

  // Ảnh cho docs/features/login-cleanup/screenshots (chỉ khi có SHOTS_DIR).
  final dir = Platform.environment['SHOTS_DIR'];
  for (final kind in [AuthProviderKind.google, AuthProviderKind.apple]) {
    for (final dark in [false, true]) {
      testWidgets('ảnh ${kind.name} ${dark ? 'tối' : 'sáng'}', (tester) async {
        await boot(tester, signedWith: kind, dark: dark);
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
        await tester.runAsync(() async {
          final bytes = (await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png))!;
          File('$dir/session-expired-${kind.name}-${dark ? 'dark' : 'light'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes.buffer.asUint8List());
        });
      }, skip: dir == null);
    }
  }
}

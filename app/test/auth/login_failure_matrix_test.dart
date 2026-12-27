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

/// Q348: bảng "cách đăng nhập × lần hỏng". Mỗi ô: app nói rõ bằng lời đã dịch (không mã thô), nút không kẹt bận, thử lại được.
Finder k(String key) => find.byKey(Key(key));

enum Way { google, apple, email }

enum Fail { cancelled, network, providerOff, existsElsewhere, disabled }

class Rig {
  Rig(this.gw, this.google, this.apple, this.router, this.container);
  final FakeFirebaseAuthGateway gw;
  final FakeProviderSignIn google, apple;
  final GoRouter router;
  final ProviderContainer container;
}

Future<Rig> pump(WidgetTester tester, {FakeFirebaseAuthGateway? gw, String lang = 'vi'}) async {
  final g = gw ?? FakeFirebaseAuthGateway();
  final gp = FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An Nguyen');
  final ap = FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example', givenName: 'Lan', familyName: 'Tran');
  await tester.binding.setSurfaceSize(const Size(402, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/login', routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/consent', builder: (_, _) => const Scaffold(body: Text('màn đồng ý'))),
    GoRoute(path: '/other', builder: (_, _) => const Scaffold(body: Text('màn khác'))),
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
      theme: buildTheme(Brightness.light),
      routerConfig: router,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  return Rig(g, gp, ap, router, ProviderScope.containerOf(tester.element(find.byType(LoginPage))));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.pump();
  await tester.tap(k(key));
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> startEmail(WidgetTester tester, {bool signUp = false, bool settle = true}) async {
  if (signUp) await tapKey(tester, 'login-toggle-mode');
  await tester.enterText(find.descendant(of: k('login-email'), matching: find.byType(EditableText)), 'an@gmail.example');
  await tester.enterText(find.descendant(of: k('login-password'), matching: find.byType(EditableText)), 'matkhau1');
  await tester.pump();
  if (settle) return tapKey(tester, 'login-submit');
  await tester.ensureVisible(k('login-submit'));
  await tester.tap(k('login-submit'));
}

/// Chạm mà không chờ xong (để rời màn khi lần đăng nhập còn treo).
Future<void> tapOnly(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.pump();
  await tester.tap(k(key));
}

/// Lời báo của ô lỗi (đã dịch). Mã kỹ thuật không bao giờ được lộ ra.
final _raw = RegExp(r'operation-not-allowed|user-disabled|network-request-failed|account-exists|AuthException|ProviderSignInException|Exception|Instance of|cancelled|AuthErrorCode');

void main() {
  setUpAll(loadTestFonts);

  const code = {
    Fail.network: 'network-request-failed',
    Fail.providerOff: 'operation-not-allowed',
    Fail.existsElsewhere: 'account-exists-with-different-credential',
    Fail.disabled: 'user-disabled',
  };
  const expected = {
    Fail.network: 'Không có mạng',
    Fail.providerOff: 'chưa được cấu hình',
    Fail.existsElsewhere: 'đăng nhập bằng cách đó',
    Fail.disabled: 'khóa',
  };

  for (final way in Way.values) {
    final errKey = way == Way.email ? 'login-error' : 'login-provider-error';
    Future<void> attemptNoWait(WidgetTester tester) => switch (way) {
          Way.google => tapOnly(tester, 'login-google'),
          Way.apple => tapOnly(tester, 'login-apple'),
          Way.email => startEmail(tester, settle: false),
        };
    Future<void> attempt(WidgetTester tester) => switch (way) {
          Way.google => tapKey(tester, 'login-google'),
          Way.apple => tapKey(tester, 'login-apple'),
          Way.email => startEmail(tester),
        };
    int calls(Rig r) => switch (way) { Way.google => r.google.calls, Way.apple => r.apple.calls, Way.email => r.gw.calls.where((c) => c == 'signIn').length };

    for (final f in Fail.values) {
      if (way == Way.email && f == Fail.cancelled) continue; // email không có cửa sổ nhà cung cấp để hủy
      testWidgets('${way.name} × ${f.name}: nói rõ, nút không kẹt, thử lại được', (tester) async {
        final r = await pump(tester);
        if (f == Fail.cancelled) {
          (way == Way.google ? r.google : r.apple).failNext(ProviderFailure.cancelled);
        } else if (f == Fail.network && way != Way.email) {
          (way == Way.google ? r.google : r.apple).failNext(ProviderFailure.network); // mất mạng ngay ở cửa sổ nhà cung cấp
        } else {
          r.gw.failNext(code[f]!); // lỗi từ Firebase
        }
        await attempt(tester);
        expect(r.router.state.uri.path, '/login');
        expect(k('login-providers-busy'), findsNothing, reason: 'không kẹt vòng xoay');
        if (f == Fail.cancelled) {
          expect(k(errKey), findsNothing, reason: 'hủy thì im lặng');
        } else {
          expect(k(errKey), findsOneWidget, reason: 'phải có lời báo');
          final text = tester.widget<Text>(k(errKey)).data!;
          expect(text, contains(expected[f]!));
          expect(_raw.hasMatch(text), isFalse, reason: 'không lộ mã thô: $text');
        }
        // Thử lại được: nút không còn vô hiệu.
        final before = calls(r);
        await attempt(tester);
        expect(calls(r), greaterThan(before), reason: 'nút phải bấm lại được');
      });
    }

    testWidgets('${way.name} × rời màn giữa chừng: không ném lỗi, không kẹt trạng thái bận', (tester) async {
      final gw = FakeFirebaseAuthGateway()..gate = Completer<void>();
      final r = await pump(tester, gw: gw);
      gw.failNext('network-request-failed');
      await attemptNoWait(tester);
      await tester.pump(const Duration(milliseconds: 100));
      r.router.go('/other');
      await tester.pump(const Duration(milliseconds: 300));
      gw.gate!.complete();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      expect(r.container.read(authControllerProvider).busy, isFalse, reason: 'xong rồi thì không còn bận');
      expect(find.text('màn khác'), findsOneWidget);
    });
  }

  testWidgets('email: đăng ký bằng email đã có → nói email đã dùng', (tester) async {
    final gw = FakeFirebaseAuthGateway()..addAccount('an@gmail.example', 'matkhau1');
    await pump(tester, gw: gw);
    await startEmail(tester, signUp: true);
    expect(find.textContaining('đã có tài khoản'), findsOneWidget);
  });

  testWidgets('Google thành công sau một lần hỏng: lời báo cũ biến mất', (tester) async {
    final r = await pump(tester);
    r.google.failNext(ProviderFailure.network);
    await tapKey(tester, 'login-google');
    expect(k('login-provider-error'), findsOneWidget);
    await tapKey(tester, 'login-google');
    expect(k('login-provider-error'), findsNothing);
    expect(r.router.state.uri.path, '/consent');
  });

  for (final way in [Way.google, Way.apple, Way.email]) {
    testWidgets('${way.name} × lỗi lạ: báo chung bằng lời đã dịch, không mã thô, thử lại được', (tester) async {
      final r = await pump(tester);
      if (way == Way.email) {
        r.gw.failNext('internal-error');
      } else {
        (way == Way.google ? r.google : r.apple).failNext(ProviderFailure.failed);
      }
      final key = way == Way.email ? 'login-error' : 'login-provider-error';
      if (way == Way.email) {
        await startEmail(tester);
      } else {
        await tapKey(tester, 'login-${way.name}');
      }
      final text = tester.widget<Text>(k(key)).data!;
      expect(_raw.hasMatch(text), isFalse, reason: text);
      expect(text.trim(), isNotEmpty);
      expect(k('login-providers-busy'), findsNothing);
    });
  }

  testWidgets('hỏng ở Google rồi thử email: không để hai lời báo lệch nhau cùng lúc', (tester) async {
    final r = await pump(tester);
    r.google.failNext(ProviderFailure.network);
    await tapKey(tester, 'login-google');
    expect(k('login-provider-error'), findsOneWidget);
    r.gw.failNext('user-disabled');
    await startEmail(tester);
    expect(k('login-error'), findsOneWidget);
    expect(k('login-provider-error'), findsNothing, reason: 'lời báo cũ của Google phải mất khi thử cách khác');
  });

  testWidgets('hỏng ở email rồi bấm Google: lời báo cũ của email mất', (tester) async {
    final r = await pump(tester);
    r.gw.failNext('user-disabled');
    await startEmail(tester);
    expect(k('login-error'), findsOneWidget);
    r.google.failNext(ProviderFailure.network);
    await tapKey(tester, 'login-google');
    expect(k('login-provider-error'), findsOneWidget);
    expect(k('login-error'), findsNothing, reason: 'lời báo cũ của email phải mất khi thử cách khác');
  });
}

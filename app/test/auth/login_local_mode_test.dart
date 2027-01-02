import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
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

Future<GoRouter> pumpLogin(WidgetTester tester, {required bool release, String lang = 'vi', bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/login', routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/consent', builder: (_, _) => const Scaffold(body: Text('màn đồng ý'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [releaseModeProvider.overrideWithValue(release)],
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
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return router;
}

/// Q147: ở bản chưa có Firebase (phiên cục bộ) màn đăng nhập không giả vờ có Google/Apple mà chỉ có "Dùng trên máy này".
void main() {
  setUpAll(loadTestFonts);

  test('localAuthModeProvider: true khi repository là phiên cục bộ (release), false với bản giả', () {
    final r = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true)]);
    addTearDown(r.dispose);
    expect(r.read(localAuthModeProvider), isTrue);
    final d = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false)]);
    addTearDown(d.dispose);
    expect(d.read(localAuthModeProvider), isFalse);
    final f = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(FakeAuthRepository())]);
    addTearDown(f.dispose);
    expect(f.read(localAuthModeProvider), isFalse);
  });

  testWidgets('release: không còn chữ Google/Apple, có nút "Dùng trên máy này" và dòng giải thích dữ liệu ở lại trong máy', (tester) async {
    await pumpLogin(tester, release: true);
    expect(find.textContaining('Google'), findsNothing);
    expect(find.textContaining('Apple'), findsNothing);
    expect(find.text('Dùng trên máy này'), findsOneWidget);
    expect(find.descendant(of: k('login-local-note'), matching: find.textContaining('trong máy')), findsOneWidget);
  });

  testWidgets('release: chạm "Dùng trên máy này" tạo phiên cục bộ và sang màn đồng ý', (tester) async {
    final router = await pumpLogin(tester, release: true);
    await tester.tap(k('login-local'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/consent');
    final c = ProviderScope.containerOf(tester.element(find.text('màn đồng ý')));
    expect(c.read(authRepositoryProvider).currentUser?.provider, AuthProviderKind.local);
    expect(c.read(sessionProvider).signedIn, isTrue);
  });

  testWidgets('không phải release (dev/staging/test): vẫn đủ nút Google và Apple, không có nút "Dùng trên máy này"', (tester) async {
    await pumpLogin(tester, release: false);
    expect(find.text('Đăng nhập bằng Google'), findsOneWidget);
    expect(find.text('Đăng nhập bằng Apple'), findsOneWidget);
    expect(find.text('Dùng trên máy này'), findsNothing);
    expect(k('login-local-note'), findsNothing);
  });

  testWidgets('đi hết luồng ở release: /login → Dùng trên máy này → đồng ý → /notes không có ngoại lệ', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: [releaseModeProvider.overrideWithValue(true)], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    c.read(routerProvider).go('/login');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.tap(find.text('Dùng trên máy này'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(c.read(sessionProvider).signedIn, isTrue);
    c.read(sessionProvider.notifier)
      ..consent()
      ..chooseWorkspace();
    c.read(routerProvider).go('/notes');
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Ghi chú'), findsWidgets);
  });

  for (final (lang, label, note) in [('en', 'Use on this device', 'stay on this device'), ('ja', 'この端末で使う', '端末')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pumpLogin(tester, release: true, lang: lang);
      expect(find.text(label), findsOneWidget);
      expect(find.descendant(of: k('login-local-note'), matching: find.textContaining(note)), findsOneWidget);
    });
  }

  testWidgets('tối và chữ 200% không tràn; nút ≥ 44; nút là Semantics nút', (tester) async {
    final h = tester.ensureSemantics();
    await pumpLogin(tester, release: true, dark: true, scale: 2);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(k('login-local')).height, greaterThanOrEqualTo(44));
    expect(tester.getSemantics(k('login-local')).label, contains('Dùng trên máy này'));
    h.dispose();
  });
}

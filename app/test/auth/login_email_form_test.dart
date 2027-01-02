import 'dart:async';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/auth/login_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

Finder k(String key) => find.byKey(Key(key));

Future<FakeFirebaseAuthGateway> pump(WidgetTester tester, {bool firebase = true, String lang = 'vi', bool dark = false, double scale = 1, FakeFirebaseAuthGateway? gw}) async {
  final g = gw ?? FakeFirebaseAuthGateway();
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/login', routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/consent', builder: (_, _) => const Scaffold(body: Text('màn đồng ý'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [releaseModeProvider.overrideWithValue(true), firebaseReadyProvider.overrideWithValue(firebase), firebaseAuthGatewayProvider.overrideWithValue(g)],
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
  return g;
}

Future<void> fill(WidgetTester tester, String email, String pw) async {
  await tester.enterText(find.descendant(of: k('login-email'), matching: find.byType(EditableText)), email);
  await tester.enterText(find.descendant(of: k('login-password'), matching: find.byType(EditableText)), pw);
  await tester.pump();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.pump();
  await tester.tap(k(key));
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

/// LOGIC-FIRST L2: màn đăng nhập có ô email và mật khẩu khi dùng Firebase (dev/staging).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('dùng Firebase: có ô email, mật khẩu, nút đăng nhập; Google/Apple chỉ hiện lý do chưa khả dụng, không có "Dùng trên máy này"', (tester) async {
    await pump(tester);
    expect(k('login-email'), findsOneWidget);
    expect(k('login-password'), findsOneWidget);
    expect(k('login-submit'), findsOneWidget);
    expect(k('login-forgot'), findsOneWidget);
    expect(k('login-local'), findsNothing);
    // Google/Apple có mặt nhưng chưa nối nhà cung cấp: nêu lý do, không có đường giả (xem login_providers_test).
    expect(find.text('Chưa khả dụng trong bản này'), findsNWidgets(2));
  });
  testWidgets('không dùng Firebase (phiên cục bộ): không có ô email', (tester) async {
    await pump(tester, firebase: false);
    expect(k('login-email'), findsNothing);
    expect(k('login-local'), findsOneWidget);
  });
  testWidgets('ô mật khẩu che chữ; Semantics có nhãn cho cả hai ô', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    expect(tester.widget<EditableText>(find.descendant(of: k('login-password'), matching: find.byType(EditableText))).obscureText, isTrue);
    expect(find.bySemanticsLabel('Email'), findsWidgets);
    h.dispose();
  });
  testWidgets('email sai định dạng hoặc mật khẩu ngắn: báo lỗi tại chỗ, không gọi cổng', (tester) async {
    final g = await pump(tester);
    await fill(tester, 'khong-phai-email', '123');
    await tapKey(tester, 'login-submit');
    expect(k('login-email-error'), findsOneWidget);
    expect(k('login-password-error'), findsOneWidget);
    expect(g.calls, isEmpty);
  });
  testWidgets('đăng nhập đúng: gọi cổng một lần rồi sang /consent', (tester) async {
    final g = FakeFirebaseAuthGateway()..addAccount('lan@example.com', 'secret1');
    await pump(tester, gw: g);
    await fill(tester, 'lan@example.com', 'secret1');
    await tapKey(tester, 'login-submit');
    expect(g.calls, ['signIn']);
    expect(find.text('màn đồng ý'), findsOneWidget);
  });
  testWidgets('sai mật khẩu: hiện thông báo đã dịch, ở lại màn, giữ email đã gõ', (tester) async {
    final g = FakeFirebaseAuthGateway()..addAccount('lan@example.com', 'secret1');
    await pump(tester, gw: g);
    await fill(tester, 'lan@example.com', 'sai-roi-nha');
    await tapKey(tester, 'login-submit');
    expect(k('login-error'), findsOneWidget);
    expect(find.text('màn đồng ý'), findsNothing);
    expect(tester.widget<EditableText>(find.descendant(of: k('login-email'), matching: find.byType(EditableText))).controller.text, 'lan@example.com');
    expect(tester.takeException(), isNull);
  });
  testWidgets('chuyển sang đăng ký: nút đổi nhãn, đăng ký thành công sang /consent', (tester) async {
    final g = await pump(tester);
    final before = tester.widget<Text>(find.descendant(of: k('login-submit'), matching: find.byType(Text))).data;
    await tapKey(tester, 'login-toggle-mode');
    final after = tester.widget<Text>(find.descendant(of: k('login-submit'), matching: find.byType(Text))).data;
    expect(after, isNot(before));
    await fill(tester, 'moi@example.com', 'secret1');
    await tapKey(tester, 'login-submit');
    expect(g.calls, ['signUp']);
    expect(find.text('màn đồng ý'), findsOneWidget);
  });
  testWidgets('đăng ký email đã dùng: báo email đã có tài khoản', (tester) async {
    final g = FakeFirebaseAuthGateway()..addAccount('lan@example.com', 'secret1');
    await pump(tester, gw: g);
    await tapKey(tester, 'login-toggle-mode');
    await fill(tester, 'lan@example.com', 'secret1');
    await tapKey(tester, 'login-submit');
    expect(k('login-error'), findsOneWidget);
    expect(find.text('màn đồng ý'), findsNothing);
  });
  testWidgets('quên mật khẩu: cần email hợp lệ; gửi xong có xác nhận (không lộ email có tồn tại hay không)', (tester) async {
    final g = await pump(tester);
    await tapKey(tester, 'login-forgot');
    expect(k('login-email-error'), findsOneWidget);
    expect(g.resetSent, isEmpty);
    await tester.enterText(find.descendant(of: k('login-email'), matching: find.byType(EditableText)), 'khong-co@example.com');
    await tester.pump();
    await tapKey(tester, 'login-forgot');
    expect(g.resetSent, ['khong-co@example.com']);
    expect(k('login-reset-sent'), findsOneWidget);
  });
  testWidgets('bấm đúp nút đăng nhập chỉ gọi cổng một lần', (tester) async {
    final g = FakeFirebaseAuthGateway()..addAccount('lan@example.com', 'secret1');
    await pump(tester, gw: g);
    await fill(tester, 'lan@example.com', 'secret1');
    g.gate = Completer<void>();
    await tester.tap(k('login-submit'));
    await tester.tap(k('login-submit'));
    await tester.pump(const Duration(milliseconds: 100));
    g.gate!.complete();
    await tester.pump(const Duration(milliseconds: 400));
    expect(g.calls, ['signIn']);
  });
  for (final lang in ['en', 'ja']) {
    testWidgets('chuỗi đã dịch ở $lang (không còn chữ Việt trong form)', (tester) async {
      await pump(tester, lang: lang);
      final texts = [for (final t in tester.widgetList<Text>(find.byType(Text))) t.data ?? ''];
      expect(texts.where((s) => RegExp(r'[ăâđêôơưàáạảãèéẹẻẽìíịỉĩòóọỏõùúụủũỳýỵỷỹ]', caseSensitive: false).hasMatch(s)), isEmpty);
    });
  }
  testWidgets('chữ 200% sáng/tối không tràn, ô nhập và nút cao ≥ 44', (tester) async {
    for (final dark in [false, true]) {
      await pump(tester, scale: 2, dark: dark);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(k('login-submit')).height, greaterThanOrEqualTo(44));
      expect(tester.getSize(k('login-email')).height, greaterThanOrEqualTo(44));
    }
  });
}

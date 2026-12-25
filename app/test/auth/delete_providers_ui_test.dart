import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/delete/delete_confirm_page.dart';
import 'package:best_note/features/auth/delete/delete_done_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

AppLocalizations l(String lang) => lookupAppLocalizations(Locale(lang));

/// Q199: xóa tài khoản cho người chỉ dùng Google/Apple (không có mật khẩu): xác minh lại bằng nhà cung cấp; Apple thu hồi token trước khi xóa.
void main() {
  setUpAll(loadTestFonts);
  final shots = Platform.environment['SHOTS_DIR'];

  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository auth;
  late InMemoryDocStore store;
  late String uid;
  late FakeProviderSignIn google, apple;

  Future<void> boot(WidgetTester tester, AuthProviderKind kind, {String lang = 'vi', bool dark = false, double scale = 1, bool android = false, bool alsoGoogle = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    gw = FakeFirebaseAuthGateway();
    google = FakeProviderSignIn.google(email: 'an@gmail.example', name: 'An');
    apple = FakeProviderSignIn.apple(email: 'x1@privaterelay.appleid.example', authorizationCode: 'code-apple-1');
    auth = FirebaseAuthRepository(gw, providers: {AuthProviderKind.google: google, AuthProviderKind.apple: apple});
    await auth.signIn(kind);
    if (alsoGoogle) await auth.linkProvider(AuthProviderKind.google);
    if (android) {
      auth = FirebaseAuthRepository(gw, providers: {
        AuthProviderKind.google: google,
        AuthProviderKind.apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.platformUnsupported),
      });
    }
    uid = auth.currentUser!.id;
    store = InMemoryDocStore();
    await store.commit([
      DocWrite.set('users/$uid', {'name': 'An'}),
      DocWrite.set('workspaces/p_$uid', {'name': 'Nhà'}),
      DocWrite.set('workspaces/p_$uid/members/$uid', {'role': 'owner'}),
    ]);
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(c.dispose);
    final router = GoRouter(initialLocation: '/delete/confirm', routes: [
      GoRoute(path: '/delete/confirm', builder: (_, _) => const DeleteConfirmPage()),
      GoRoute(path: '/delete/done', builder: (_, state) => DeleteDonePage(cloud: state.uri.queryParameters['cloud'] == '1')),
      GoRoute(path: '/settings/profile', builder: (_, _) => const Scaffold(body: Text('HO SO'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    final b = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final bytes = (await (await b.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png))!;
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes.buffer.asUint8List());
    });
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> typeAndConfirm(WidgetTester tester) async {
    final vi = l('vi');
    await tapText(tester, vi.authDelConfirmTypeInstead);
    await tester.enterText(find.byType(TextField), vi.authDelConfirmWord);
    await tester.pump();
    await tester.tap(find.text(vi.authDelConfirmFinal));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('chỉ Google: không có ô mật khẩu, có nút xác minh bằng Google; xác minh rồi xóa được', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.google);
    expect(find.byKey(const Key('del-password')), findsNothing);
    expect(find.byKey(const Key('del-reauth-apple')), findsNothing);
    expect(find.text(vi.authDelConfirmVerifyGoogle), findsOneWidget);
    await shot(tester, 'delete-google-verify-${shotsMode(tester)}');
    await tapText(tester, vi.authDelConfirmVerifyGoogle);
    expect(find.text(vi.authDelConfirmVerified), findsOneWidget);
    await typeAndConfirm(tester);
    expect(await store.get('workspaces/p_$uid'), isNull);
    expect(auth.currentUser, isNull);
    expect(find.text(vi.authDelDoneTitle), findsOneWidget);
    expect(gw.calls, isNot(contains('revokeAppleToken')));
  });

  testWidgets('Apple: xác minh bằng Apple rồi xóa; token Apple bị thu hồi bằng mã vừa xin', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.apple);
    expect(find.text(vi.authDelConfirmVerifyApple), findsOneWidget);
    expect(find.byKey(const Key('del-password')), findsNothing);
    await tapText(tester, vi.authDelConfirmVerifyApple);
    await typeAndConfirm(tester);
    expect(gw.revokedCodes, ['code-apple-1']);
    expect(auth.currentUser, isNull);
    expect(find.text(vi.authDelDoneTitle), findsOneWidget);
  });

  testWidgets('Apple: thu hồi lỗi → báo rõ, chưa xóa gì, thử lại được', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.apple);
    await tapText(tester, vi.authDelConfirmVerifyApple);
    gw.failNextRevoke = true;
    await typeAndConfirm(tester);
    expect(find.byKey(const Key('del-final-error')), findsOneWidget);
    expect(find.text(vi.authLoginErrRevoke), findsOneWidget);
    expect(auth.currentUser, isNotNull);
    expect(await store.get('workspaces/p_$uid'), isNotNull, reason: 'dữ liệu đám mây chưa bị xóa khi thu hồi lỗi');
    await shot(tester, 'delete-apple-revoke-error-${shotsMode(tester)}');
  });

  testWidgets('Android, tài khoản Apple + Google: xóa được bằng Google, báo trước phần quyền Apple', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.apple, alsoGoogle: true, android: true);
    expect(find.byKey(const Key('del-reauth-apple')), findsNothing);
    expect(find.text(vi.authDelAppleByHand), findsOneWidget);
    await shot(tester, 'delete-android-apple-google-${shotsMode(tester)}');
    await tapText(tester, vi.authDelConfirmVerifyGoogle);
    await typeAndConfirm(tester);
    expect(auth.currentUser, isNull);
    expect(find.text(vi.authDelDoneTitle), findsOneWidget);
  });

  testWidgets('Android, chỉ Apple: nói rõ phải xóa trên iPhone hoặc iPad, không có nút hỏng', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.apple, android: true);
    expect(find.text(vi.authDelAppleOtherDevice), findsOneWidget);
    expect(find.byKey(const Key('del-password')), findsNothing);
    expect(find.byKey(const Key('del-reauth-apple')), findsNothing);
    expect(find.text(vi.authDelAppleByHand), findsNothing);
  });

  testWidgets('chọn nhầm tài khoản Google: câu riêng, không nói về mật khẩu', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.google);
    gw.failNext('user-mismatch');
    await tapText(tester, vi.authDelConfirmVerifyGoogle);
    expect(find.text(vi.authErrWrongAccount), findsOneWidget);
  });

  testWidgets('hủy cửa sổ xác minh: im lặng, ở lại bước xác minh', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.google);
    google.failNext(ProviderFailure.cancelled);
    await tapText(tester, vi.authDelConfirmVerifyGoogle);
    expect(find.byKey(const Key('del-auth-error')), findsNothing);
    expect(find.text(vi.authDelConfirmVerified), findsNothing);
  });

  testWidgets('mất mạng khi xác minh: báo lỗi mạng, chưa xóa gì', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.google);
    google.failNext(ProviderFailure.network);
    await tapText(tester, vi.authDelConfirmVerifyGoogle);
    expect(find.text(vi.authLoginErrNetwork), findsOneWidget);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('ảnh tối: xác minh Google (chỉ khi có SHOTS_DIR)', (tester) async {
    await boot(tester, AuthProviderKind.google, dark: true);
    await shot(tester, 'delete-google-verify-dark');
  }, skip: shots == null);

  testWidgets('ảnh tối: Android Apple + Google (chỉ khi có SHOTS_DIR)', (tester) async {
    await boot(tester, AuthProviderKind.apple, dark: true, alsoGoogle: true, android: true);
    await shot(tester, 'delete-android-apple-google-dark');
  }, skip: shots == null);

  testWidgets('ảnh tối: Apple thu hồi lỗi (chỉ khi có SHOTS_DIR)', (tester) async {
    final vi = l('vi');
    await boot(tester, AuthProviderKind.apple, dark: true);
    await tapText(tester, vi.authDelConfirmVerifyApple);
    gw.failNextRevoke = true;
    await typeAndConfirm(tester);
    await shot(tester, 'delete-apple-revoke-error-dark');
    expect(find.byKey(const Key('del-final-error')), findsOneWidget);
  }, skip: shots == null);

  for (final lang in ['en', 'ja']) {
    testWidgets('$lang: nút xác minh và lỗi thu hồi đã dịch, chữ 200% không tràn', (tester) async {
      final t = l(lang);
      await boot(tester, AuthProviderKind.apple, lang: lang, scale: 2);
      expect(find.text(t.authDelConfirmVerifyApple), findsOneWidget);
      expect(t.authLoginErrRevoke, isNot(contains('Không')));
      expect(tester.takeException(), isNull);
    });
  }
}

String shotsMode(WidgetTester tester) => Theme.of(tester.element(find.byType(Scaffold).first)).brightness == Brightness.dark ? 'dark' : 'light';

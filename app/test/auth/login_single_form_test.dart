import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/login_page.dart';
import 'package:best_note/features/auth/widgets/provider_sign_in_section.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Chỉ MỘT khối nút Google/Apple trên màn đăng nhập: bản giả (debug/test) dùng chung `ProviderSignInSection` với bản Firebase.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('bản giả: nút Google/Apple đến từ ProviderSignInSection, không còn nút trần và câu "không cần mật khẩu" cũ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = FakeAuthRepository();
    final router = GoRouter(initialLocation: '/login', routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/consent', builder: (_, _) => const Scaffold(body: Text('DONG Y'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildTheme(Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ProviderSignInSection), findsOneWidget);
    expect(find.byKey(const Key('login-google')), findsOneWidget);
    expect(find.byKey(const Key('login-apple')), findsOneWidget);
    expect(find.text('hoặc'), findsNothing, reason: 'không có biểu mẫu email phía trên nên không cần dòng "hoặc"');
    expect(find.textContaining('Không cần mật khẩu mới'), findsNothing);
    await tester.tap(find.byKey(const Key('login-apple')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/consent');
    expect(repo.currentUser?.provider, AuthProviderKind.apple);
  });
}

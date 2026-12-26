import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/choose_page.dart';
import 'package:best_note/features/auth/consent_page.dart';
import 'package:best_note/features/auth/intro_page.dart';
import 'package:best_note/features/auth/login_page.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:best_note/features/auth/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

/// Golden: 6 màn mở đầu × sáng/tối × cỡ chữ 100%/200%.
/// Cập nhật ảnh: `flutter test --update-goldens test/golden`.
/// Dùng Roboto thật (không Ahem) và KHÔNG bỏ qua lỗi tràn chữ: tràn ở 200% làm test đỏ.
void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  final screens = <String, Widget Function()>{
    'welcome': () => const WelcomePage(),
    'login': () => const LoginPage(),
    'consent': () => const ConsentPage(),
    'intro': () => const IntroPage(),
    'choose': () => const ChoosePage(),
    'profile': () => const Scaffold(body: ProfilePage()), // trang con của tab Cài đặt, không tự có Scaffold
  };

  for (final entry in screens.entries) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final name = '${entry.key}_${dark ? 'dark' : 'light'}_${(scale * 100).round()}';
        testWidgets('golden $name', (tester) async {
          await tester.binding.setSurfaceSize(const Size(402, 874));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => entry.value())]);
          addTearDown(router.dispose);
          await tester.pumpWidget(ProviderScope(
            // Hồ sơ cần tài khoản đang đăng nhập để ô email không trống.
            overrides: [if (entry.key == 'profile') authRepositoryProvider.overrideWithValue(FakeAuthRepository(initial: const AuthUser(id: 'u1', name: 'Quân Phạm', email: 'quan@example.com', provider: AuthProviderKind.google)))],
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: buildTheme(dark ? Brightness.dark : Brightness.light),
              routerConfig: router,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
            ),
          ));
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump(const Duration(milliseconds: 600));
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('$name.png'));
        });
      }
    }
  }
}

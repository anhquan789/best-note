import 'package:best_note/core/theme/app_theme.dart';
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

import 'support/test_fonts.dart';

/// Cỡ chữ 200%: không màn nào được tràn bố cục (RenderFlex overflow). Dùng Roboto thật, không nuốt lỗi.
void main() {
  setUpAll(loadTestFonts);

  final screens = <String, Widget Function()>{
    'welcome': () => const WelcomePage(),
    'login': () => const LoginPage(),
    'consent': () => const ConsentPage(),
    'intro': () => const IntroPage(),
    'choose': () => const ChoosePage(),
    'profile': () => const Scaffold(body: ProfilePage()),
  };

  for (final entry in screens.entries) {
    for (final dark in [false, true]) {
      testWidgets('${entry.key} ${dark ? 'tối' : 'sáng'} ở 200% không tràn', (tester) async {
        await tester.binding.setSurfaceSize(const Size(402, 874));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => entry.value())]);
        addTearDown(router.dispose);
        await tester.pumpWidget(ProviderScope(
          child: MaterialApp.router(
            theme: buildTheme(dark ? Brightness.dark : Brightness.light),
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 800));
        expect(tester.takeException(), isNull);
      });
    }
  }
}

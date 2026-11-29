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

/// Golden: 6 màn mở đầu × sáng/tối × cỡ chữ 100%/200%.
/// Cập nhật ảnh: `flutter test --update-goldens test/golden`.
/// Font mặc định của flutter_test (Ahem) rộng hơn font thật nên bỏ qua lỗi tràn chữ; bố cục thật kiểm trên simulator.
void main() {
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
          final prev = FlutterError.onError;
          FlutterError.onError = (d) {
            if (!d.exceptionAsString().contains('overflowed')) prev?.call(d);
          };
          addTearDown(() => FlutterError.onError = prev);
          await tester.binding.setSurfaceSize(const Size(402, 874));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => entry.value())]);
          addTearDown(router.dispose);
          await tester.pumpWidget(ProviderScope(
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

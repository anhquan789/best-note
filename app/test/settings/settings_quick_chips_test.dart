import 'dart:ui' show Tristate;
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

Future<GoRouter> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool signedIn = true, bool dark = false, double scale = 1, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SettingsPage())),
    GoRoute(path: '/settings/export', builder: (_, _) => const Scaffold(body: Text('ROUTE:export'))),
    GoRoute(path: '/settings/plan', builder: (_, _) => const Scaffold(body: Text('ROUTE:plan'))),
    GoRoute(path: '/notes/sync', builder: (_, _) => const Scaffold(body: Text('ROUTE:sync'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      if (signedIn) sessionProvider.overrideWith(_SignedIn.new),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(lang),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return router;
}

const keys = ['quick-large', 'quick-dark', 'quick-plan', 'quick-export'];
Finder k(String key) => find.byKey(Key(key));
ProviderContainer cont(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(SettingsPage)));

/// Q129: chip nhanh ở đầu `SCR-SET-HOME` đúng thứ tự prototype "Chữ lớn, Tối, Gói, Xuất dữ liệu", mỗi chip làm đúng việc.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('đủ bốn chip, đúng thứ tự trái → phải (Chữ lớn, Tối, Gói, Xuất dữ liệu)', (tester) async {
    await pump(tester);
    for (final key in keys) {
      expect(k(key), findsOneWidget, reason: key);
    }
    final xs = [for (final key in keys) tester.getTopLeft(k(key))];
    // Wrap có thể xuống dòng: so theo (hàng, cột).
    final order = [...xs]..sort((a, b) => a.dy != b.dy ? a.dy.compareTo(b.dy) : a.dx.compareTo(b.dx));
    expect(order, xs, reason: 'thứ tự hiển thị phải theo thứ tự prototype');
  });

  testWidgets('"Chữ lớn" bật/tắt cỡ chữ 130% và nhãn Semantics có trạng thái bật', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    expect(cont(tester).read(textScaleProvider), isNull);
    expect(tester.getSemantics(k('quick-large')).flagsCollection.isToggled, Tristate.isFalse);
    await tester.tap(k('quick-large'));
    await tester.pump();
    expect(cont(tester).read(textScaleProvider), 130);
    expect(tester.getSemantics(k('quick-large')).flagsCollection.isToggled, Tristate.isTrue);
    await tester.tap(k('quick-large'));
    await tester.pump();
    expect(cont(tester).read(textScaleProvider), isNull);
    sem.dispose();
  });

  testWidgets('"Tối" đổi giao diện sáng ↔ tối và Semantics có trạng thái bật', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(k('quick-dark')).flagsCollection.isToggled, Tristate.isFalse);
    await tester.tap(k('quick-dark'));
    await tester.pump();
    expect(cont(tester).read(themeModeProvider), ThemeMode.dark);
    expect(tester.getSemantics(k('quick-dark')).flagsCollection.isToggled, Tristate.isTrue);
    await tester.tap(k('quick-dark'));
    await tester.pump();
    expect(cont(tester).read(themeModeProvider), ThemeMode.light);
    sem.dispose();
  });

  testWidgets('"Gói" mở màn Gói', (tester) async {
    await pump(tester);
    await tester.tap(k('quick-plan'));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE:plan'), findsOneWidget);
  });

  testWidgets('"Xuất dữ liệu" mở màn xuất dữ liệu', (tester) async {
    await pump(tester);
    await tester.tap(k('quick-export'));
    await tester.pumpAndSettle();
    expect(find.text('ROUTE:export'), findsOneWidget);
  });

  testWidgets('chip "Xuất dữ liệu" chỉ dành cho chủ sở hữu; chưa đăng nhập chỉ còn "Tối"', (tester) async {
    await pump(tester, role: WorkspaceRole.editor);
    expect(k('quick-export'), findsNothing);
    expect(k('quick-plan'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, signedIn: false);
    expect(k('quick-dark'), findsOneWidget);
    expect(k('quick-large'), findsNothing);
    expect(k('quick-plan'), findsNothing);
    expect(k('quick-export'), findsNothing);
  });

  for (final (lang, texts) in [('vi', ['Chữ lớn', 'Tối', 'Gói', 'Xuất dữ liệu']), ('en', ['Large text', 'Dark', 'Plan', 'Export data']), ('ja', ['大きい文字', 'ダーク', 'プラン', 'データをエクスポート'])]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, lang: lang);
      for (var i = 0; i < 4; i++) {
        expect(find.descendant(of: k(keys[i]), matching: find.text(texts[i])), findsOneWidget, reason: keys[i]);
      }
    });
  }

  testWidgets('vùng chạm ≥ 44; tối và chữ 200% không tràn', (tester) async {
    await pump(tester, dark: true, scale: 2);
    for (final key in keys) {
      expect(tester.getSize(k(key)).height, greaterThanOrEqualTo(44), reason: key);
    }
    expect(tester.takeException(), isNull);
  });
}

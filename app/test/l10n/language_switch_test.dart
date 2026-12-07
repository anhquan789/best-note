import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/about_page.dart';
import 'package:best_note/features/settings/help_page.dart';
import 'package:best_note/features/settings/language_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _App extends ConsumerWidget {
  const _App(this.home, {this.scale = 1, this.dark = false});
  final Widget home;
  final double scale;
  final bool dark;
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: ref.watch(effectiveLocaleProvider),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
        home: Scaffold(body: home),
      );
}

Future<ProviderContainer> open(WidgetTester tester, Widget page, {Map<String, Object> prefs = const {}, double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = const Size(402, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: _App(page, scale: scale, dark: dark)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return c;
}

/// WP-18 lát 1: chọn ngôn ngữ có hiệu lực ngay, lưu lại, và các màn đã di chuyển đổi chữ.
void main() {
  setUpAll(() async {
    await loadTestFonts();
    await initFormats();
  });

  testWidgets('màn Trợ giúp đổi chữ ngay khi đổi ngôn ngữ (vi → ja → en)', (tester) async {
    final c = await open(tester, const HelpPage(), prefs: {'pref.language': 'vi'});
    expect(find.text('Câu hỏi thường gặp'), findsOneWidget);
    c.read(languageChoiceProvider.notifier).set(LanguageChoice.ja);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('よくある質問'), findsOneWidget);
    expect(find.text('ネットに接続していなくても使えますか？'), findsOneWidget);
    c.read(languageChoiceProvider.notifier).set(LanguageChoice.en);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Frequently asked questions'), findsOneWidget);
  });

  testWidgets('màn Ngôn ngữ: chạm 日本語 đổi tiêu đề sang tiếng Nhật và lưu lựa chọn', (tester) async {
    final c = await open(tester, const LanguagePage());
    await tester.tap(find.text('日本語'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('言語'), findsWidgets);
    expect(c.read(languageChoiceProvider), LanguageChoice.ja);
  });

  testWidgets('lựa chọn được lưu: mở lại app vẫn là tiếng Nhật', (tester) async {
    final c1 = await open(tester, const LanguagePage());
    c1.read(languageChoiceProvider.notifier).set(LanguageChoice.ja);
    await tester.pump();
    final sp = await SharedPreferences.getInstance();
    final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(c2.dispose);
    expect(c2.read(effectiveLocaleProvider).languageCode, 'ja');
  });

  testWidgets('màn Giới thiệu bằng tiếng Nhật', (tester) async {
    await open(tester, const AboutPage(), prefs: {'pref.language': 'ja'});
    expect(find.text('サポート'), findsWidgets);
    expect(find.textContaining('バージョン'), findsWidgets);
    expect(find.text('法的情報'), findsOneWidget);
  });

  testWidgets('màn Ngôn ngữ hiện ngày và số theo ngôn ngữ đang chọn', (tester) async {
    await open(tester, const LanguagePage(), prefs: {'pref.language': 'en'});
    expect(find.textContaining('1,234,567.5'), findsOneWidget);
    await open(tester, const LanguagePage(), prefs: {'pref.language': 'vi'});
    expect(find.textContaining('1.234.567,5'), findsOneWidget);
  });

  for (final lang in ['vi', 'en', 'ja']) {
    testWidgets('không tràn ở chữ 200% và giao diện tối — $lang', (tester) async {
      for (final page in [const HelpPage(), const AboutPage(), const LanguagePage()]) {
        await open(tester, page, prefs: {'pref.language': lang}, scale: 2, dark: true);
        expect(tester.takeException(), isNull, reason: '${page.runtimeType} $lang');
      }
    });
  }
}

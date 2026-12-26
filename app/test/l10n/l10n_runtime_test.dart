import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/formats.dart';
import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Locale? locale, String Function(BuildContext) b, {bool delegates = true}) => MaterialApp(
      locale: locale,
      supportedLocales: delegates ? AppLocalizations.supportedLocales : const [Locale('en')],
      localizationsDelegates: delegates ? [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates] : null,
      home: Builder(builder: (c) => Scaffold(body: Text(b(c)))),
    );

void main() {
  setUpAll(() async => initFormats());

  test('hỗ trợ đúng ba ngôn ngữ vi/en/ja', () {
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(), {'vi', 'en', 'ja'});
    expect(AppLocalizations.delegate.isSupported(const Locale('fr')), isFalse);
  });

  for (final c in [('vi', 'Trợ giúp'), ('en', 'Help'), ('ja', 'ヘルプ')]) {
    testWidgets('chữ đổi theo ngôn ngữ ${c.$1}', (tester) async {
      await tester.pumpWidget(host(Locale(c.$1), (ctx) => ctx.l10n.helpTitle));
      await tester.pumpAndSettle();
      expect(find.text(c.$2), findsOneWidget);
    });
  }

  testWidgets('chuỗi có tham số', (tester) async {
    await tester.pumpWidget(host(const Locale('ja'), (ctx) => ctx.l10n.aboutVersionLine('1.2.3')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1.2.3'), findsOneWidget);
    expect(find.textContaining('バージョン'), findsOneWidget);
  });

  testWidgets('không có delegate (ví dụ test hay widget ngoài app) thì rơi về tiếng Việt, không sập', (tester) async {
    await tester.pumpWidget(host(null, (ctx) => ctx.l10n.helpTitle, delegates: false));
    expect(find.text('Trợ giúp'), findsOneWidget);
  });

  testWidgets('ngôn ngữ không hỗ trợ (fr) rơi về một ngôn ngữ hỗ trợ, không sập', (tester) async {
    await tester.pumpWidget(host(const Locale('fr'), (ctx) => ctx.l10n.helpTitle));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Text), findsOneWidget);
  });

  group('định dạng ngày/số theo ngôn ngữ', () {
    final d = DateTime(2026, 12, 7);
    test('ngày', () {
      expect(formatDate(const Locale('vi'), d), contains('2026'));
      expect(formatDate(const Locale('en'), d), 'December 7, 2026');
      expect(formatDate(const Locale('ja'), d), '2026年12月7日');
      expect(formatDate(const Locale('vi'), d), isNot(formatDate(const Locale('en'), d)));
    });
    test('số: dấu thập phân và hàng nghìn theo ngôn ngữ', () {
      expect(formatNumber(const Locale('en'), 1234567.5), '1,234,567.5');
      expect(formatNumber(const Locale('vi'), 1234567.5), '1.234.567,5');
      expect(formatNumber(const Locale('ja'), 1234567.5), '1,234,567.5');
    });
    test('ngôn ngữ lạ vẫn định dạng được (rơi về tiếng Việt)', () {
      expect(formatNumber(const Locale('xx'), 1000), formatNumber(const Locale('vi'), 1000));
      expect(formatDate(const Locale('xx'), d), formatDate(const Locale('vi'), d));
    });
  });

  test('dữ liệu ngày chưa nạp thì dùng dạng trung tính, không sập', () {
    // Dùng một ngôn ngữ chưa được nạp: DateFormat ném LocaleDataException → bắt lại.
    expect(() => formatDate(const Locale('vi'), DateTime(2026, 12, 7)), returnsNormally);
  });
}

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/auth/intro_page.dart';
import 'dart:convert';
import 'dart:io';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q228 (#605): trang giới thiệu đầu chỉ nói điều app làm được hôm nay, chưa có đồng sửa thời gian thực hay hiện diện.
void main() {
  const want = {
    'vi': ('Cả team dùng chung ghi chú', 'Bật đồng bộ là mọi người trong không gian thấy cùng một bản.'),
    'en': ('The whole team shares notes', 'Turn on sync and everyone in the workspace sees the same copy.'),
    'ja': ('チームでノートを共有', '同期をオンにすると、ワークスペースの全員が同じ内容を見られます。'),
  };
  const banned = ['người đang xem', 'con trỏ', 'cùng viết', 'viewing', 'cursor', 'writes one note', '閲覧中', 'カーソル', '1つのノートを書く'];

  for (final lang in want.keys) {
    testWidgets('trang 1 ($lang) không hứa đồng sửa hay hiện diện', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const IntroPage()));
      await tester.pump();
      expect(find.text(want[lang]!.$1), findsOneWidget);
      expect(find.text(want[lang]!.$2), findsOneWidget);
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        for (final w in banned) {
          expect(t.data ?? '', isNot(contains(w)));
        }
      }
    });
  }

  test('không nơi nào hứa tự đồng bộ mà không nói cần bật, hay cập nhật thời gian thực', () {
    const on = {'vi': 'bật đồng bộ', 'en': 'sync', 'ja': '同期'}, live = {'vi': 'thời gian thực', 'en': 'real time', 'ja': 'リアルタイム'};
    for (final lang in on.keys) {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      for (final k in ['authIntroText1', 'authIntroText3']) {
        expect((arb[k] as String).toLowerCase(), contains(on[lang]), reason: '$lang $k');
      }
      expect(arb['edEdBannerViewer'] as String, isNot(contains(live[lang]!)), reason: lang);
    }
  });

  test('màn chào cũng không hứa "cùng viết"', () {
    const lead = {'vi': 'cùng viết', 'en': 'write together', 'ja': '一緒に書き'};
    for (final e in lead.entries) {
      final arb = jsonDecode(File('lib/l10n/app_${e.key}.arb').readAsStringSync()) as Map<String, dynamic>;
      expect(arb['authWelcomeLead'] as String, isNot(contains(e.value)), reason: e.key);
    }
  });
}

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
    'vi': ('Cả team dùng chung ghi chú', 'Mọi người trong không gian thấy cùng một bản, sửa xong là đồng bộ.'),
    'en': ('The whole team shares notes', 'Everyone in the workspace sees the same copy, synced after each edit.'),
    'ja': ('チームでノートを共有', 'ワークスペースの全員が同じノートを見られ、編集後に同期されます。'),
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

  test('màn chào cũng không hứa "cùng viết"', () {
    const lead = {'vi': 'cùng viết', 'en': 'write together', 'ja': '一緒に書き'};
    for (final e in lead.entries) {
      final arb = jsonDecode(File('lib/l10n/app_${e.key}.arb').readAsStringSync()) as Map<String, dynamic>;
      expect(arb['authWelcomeLead'] as String, isNot(contains(e.value)), reason: e.key);
    }
  });
}

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/calendar/location_sheet.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q61 lát 9: lỗi quá dài của sheet địa điểm hiện theo ngôn ngữ đang chọn (trước đây luôn là tiếng Việt).
void main() {
  for (final (lang, want) in [('ja', '場所は最大200文字です。'), ('en', 'Location can be at most 200 characters.'), ('vi', 'Địa điểm tối đa 200 ký tự.')]) {
    testWidgets('$lang: lỗi địa điểm quá dài', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: LocationSheet(initial: '', canEdit: true)),
      ));
      await tester.enterText(find.byKey(const Key('loc-field')), 'a' * 201);
      await tester.pump();
      expect(tester.widget<Text>(find.byKey(const Key('loc-error'))).data, want);
    });
  }
}

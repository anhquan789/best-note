import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/setup_flow.dart' show setupDone;
import 'package:best_note/features/settings/setup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-SET-SETUP
void main() {
  setUpAll(loadTestFonts);

  testWidgets('đi qua ba bước, áp dụng lựa chọn, rồi tóm tắt và đánh dấu xong', (tester) async {
    final c = await openPage(tester, const SetupPage());
    expect(find.text('Bước 1/3'), findsOneWidget);
    await tapKey(tester, 'setup-lang-en');
    expect(c.read(languageChoiceProvider), LanguageChoice.en);
    await tapKey(tester, 'setup-next');
    expect(find.text('Bước 2/3'), findsOneWidget);
    await tapKey(tester, 'setup-theme-dark');
    expect(c.read(themeModeProvider), ThemeMode.dark);
    await tapKey(tester, 'setup-next');
    expect(find.text('Bước 3/3'), findsOneWidget);
    await tapKey(tester, 'setup-text-130');
    expect(c.read(textScaleProvider), 130);
    expect(setupDone(c.read(scopedSettingsProvider)), isFalse);
    await tapKey(tester, 'setup-next');
    expect(find.byKey(const Key('setup-summary')), findsOneWidget);
    expect(setupDone(c.read(scopedSettingsProvider)), isTrue);
    expect(find.text('130%'), findsOneWidget);
  });

  testWidgets('quay lại giữ lựa chọn; bước đầu không có nút Quay lại', (tester) async {
    final c = await openPage(tester, const SetupPage());
    expect(find.byKey(const Key('setup-back')), findsNothing);
    await tapKey(tester, 'setup-lang-ja');
    await tapKey(tester, 'setup-next');
    await tapKey(tester, 'setup-back');
    expect(find.text('Bước 1/3'), findsOneWidget);
    expect(c.read(languageChoiceProvider), LanguageChoice.ja);
  });

  testWidgets('bỏ qua một bước không đổi gì; bỏ qua tất cả thì xong ngay', (tester) async {
    final c = await openPage(tester, const SetupPage());
    await tapKey(tester, 'setup-skip-step');
    expect(find.text('Bước 2/3'), findsOneWidget);
    expect(c.read(languageChoiceProvider), LanguageChoice.system);
    await tapKey(tester, 'setup-skip-all');
    expect(find.byKey(const Key('setup-summary')), findsOneWidget);
    expect(setupDone(c.read(scopedSettingsProvider)), isTrue);
    expect(c.read(themeModeProvider), ThemeMode.system);
  });

  testWidgets('làm lại từ đầu đặt lại cờ "xong" và về bước 1', (tester) async {
    final c = await openPage(tester, const SetupPage());
    await tapKey(tester, 'setup-skip-all');
    await tapKey(tester, 'setup-restart');
    expect(find.text('Bước 1/3'), findsOneWidget);
    expect(setupDone(c.read(scopedSettingsProvider)), isFalse);
  });

  testWidgets('ngoại tuyến vẫn dùng được; không tràn ở 200% tối', (tester) async {
    await openPage(tester, const SetupPage(), offline: true, scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}

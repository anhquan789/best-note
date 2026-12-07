import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/providers/sync_settings_providers.dart';
import 'package:best_note/features/settings/quick_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-SET-QUICK
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: không ô nào có chấm "khác mặc định" và nút đặt lại tắt', (tester) async {
    await openPage(tester, const QuickSettingsPage());
    for (final k in ['theme', 'lowdata', 'bigtext', 'haptics']) {
      expect(find.byKey(Key('quick-changed-$k')), findsNothing, reason: k);
    }
    expect(tester.widget<PillButton>(find.byKey(const Key('quick-reset'))).onTap, isNull);
  });

  testWidgets('chạm bật/tắt từng ô và áp dụng thật', (tester) async {
    final c = await openPage(tester, const QuickSettingsPage());
    await tapKey(tester, 'quick-theme');
    expect(c.read(themeModeProvider), ThemeMode.dark);
    await tapKey(tester, 'quick-lowdata');
    expect(c.read(syncSettingsProvider).lowData, isTrue);
    await tapKey(tester, 'quick-bigtext');
    expect(c.read(textScaleProvider), 130);
    await tapKey(tester, 'quick-haptics');
    expect(c.read(gesturePrefsProvider).haptics, isFalse);
    for (final k in ['theme', 'lowdata', 'bigtext', 'haptics']) {
      expect(find.byKey(Key('quick-changed-$k')), findsOneWidget, reason: k);
    }
    await tapKey(tester, 'quick-theme');
    expect(c.read(themeModeProvider), ThemeMode.light);
  });

  testWidgets('đặt lại về mặc định đưa cả bốn ô về ban đầu', (tester) async {
    final c = await openPage(tester, const QuickSettingsPage());
    await tapKey(tester, 'quick-theme');
    await tapKey(tester, 'quick-lowdata');
    await tapKey(tester, 'quick-bigtext');
    await tapKey(tester, 'quick-haptics');
    await tapKey(tester, 'quick-reset');
    expect(c.read(themeModeProvider), ThemeMode.system);
    expect(c.read(syncSettingsProvider).lowData, isFalse);
    expect(c.read(textScaleProvider), isNull);
    expect(c.read(gesturePrefsProvider).haptics, isTrue);
  });

  testWidgets('có nhãn trợ năng nêu trạng thái và vùng chạm ≥ 44; không tràn ở 200% tối', (tester) async {
    await openPage(tester, const QuickSettingsPage(), scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const Key('quick-theme'))).height, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel(RegExp('Giao diện tối, Tắt')), findsOneWidget);
  });
}

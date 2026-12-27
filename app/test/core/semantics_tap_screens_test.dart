import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/features/settings/calendar_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../calendar/calendar_page_test.dart' show pump, settle;
import '../support/test_fonts.dart';

/// Q304: bấm qua cây trợ năng ở hai màn chính làm đúng việc như chạm.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('lịch tháng: nút tháng trước và tháng sau bấm được', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    for (final label in ['Tháng trước', 'Tháng sau']) {
      expect(tester.getSemantics(find.bySemanticsLabel(label).first), isSemantics(isButton: true, hasTapAction: true), reason: label);
    }
    expect(find.text('Tháng 10, 2026'), findsOneWidget);
    tester.semantics.tap(find.semantics.byLabel('Tháng sau').first);
    await settle(tester);
    expect(find.text('Tháng 11, 2026'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('cài đặt lịch: chọn thời lượng mặc định qua cây trợ năng', (tester) async {
    final handle = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance())]);
    addTearDown(c.dispose);
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: CalendarSettingsPage()))));
    await tester.pumpAndSettle();
    final chip = find.semantics.byLabel(RegExp(r'30 phút')).first;
    expect(chip, isSemantics(hasTapAction: true));
    tester.semantics.tap(chip);
    await tester.pumpAndSettle();
    expect(c.read(defaultEventDurationProvider), 30);
    handle.dispose();
  });
}

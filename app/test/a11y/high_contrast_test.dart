import 'dart:io';
import 'dart:math' as math;

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/features/settings/text_size_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

String _hex(Color c) => '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

/// Q272: tăng tương phản (công tắc trong app, cộng với thiết lập của hệ điều hành).
void main() {
  setUpAll(loadTestFonts);

  for (final m in [('sáng', AppTokens.light, AppTokens.lightHighContrast), ('tối', AppTokens.dark, AppTokens.darkHighContrast)]) {
    final (name, base, hc) = m;
    test('$name: chữ phụ đạt 7:1 và viền đạt 3:1 trên mọi nền', () {
      for (final bg in [hc.bg, hc.surface, hc.surface2, hc.surface3]) {
        expect(_contrast(hc.ink, bg), greaterThanOrEqualTo(7), reason: 'ink/${_hex(bg)}');
        expect(_contrast(hc.ink2, bg), greaterThanOrEqualTo(7), reason: 'ink2/${_hex(bg)}');
        expect(_contrast(hc.ink3, bg), greaterThanOrEqualTo(7), reason: 'ink3/${_hex(bg)}');
        expect(_contrast(hc.line, bg), greaterThanOrEqualTo(3), reason: 'line/${_hex(bg)}');
      }
      expect((hc.bg, hc.surface, hc.primary, hc.danger), (base.bg, base.surface, base.primary, base.danger), reason: 'chỉ đổi chữ phụ và viền');
    });

    test('$name: buildTheme dùng bộ token tương phản cao', () {
      final b = name == 'sáng' ? Brightness.light : Brightness.dark;
      final theme = buildTheme(b, highContrast: true);
      expect(theme.extension<AppTokens>(), same(hc));
      expect((theme.colorScheme.outline, theme.colorScheme.outlineVariant, theme.colorScheme.onSurfaceVariant), (hc.ink3, hc.line, hc.ink2));
      expect(buildTheme(b).extension<AppTokens>(), same(base));
    });
  }

  test('tokens.css có đúng các giá trị tương phản cao và bật theo data-contrast lẫn thiết lập hệ điều hành', () {
    final css = File('../design/prototype/assets/css/tokens.css').readAsStringSync();
    for (final v in <(String, Color, Color)>[
      ('hc-ink-2', AppTokens.lightHighContrast.ink2, AppTokens.darkHighContrast.ink2),
      ('hc-ink-3', AppTokens.lightHighContrast.ink3, AppTokens.darkHighContrast.ink3),
      ('hc-line', AppTokens.lightHighContrast.line, AppTokens.darkHighContrast.line),
    ]) {
      final found = [for (final x in RegExp('--${v.$1}:\\s*(#[0-9A-Fa-f]{6})').allMatches(css)) x.group(1)!.toUpperCase()];
      expect(found, [_hex(v.$2), _hex(v.$3)], reason: v.$1);
    }
    expect(css, contains('[data-contrast="high"]'));
    expect(css, contains('prefers-contrast: more'));
  });

  Future<(ProviderContainer, AppTokens Function())> pumpApp(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(key: UniqueKey(), overrides: [sharedPreferencesProvider.overrideWithValue(sp)], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    return (c, () => tester.element(find.byType(Navigator).first).tokens);
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('bật/tắt áp dụng ngay và lưu bền (${mode.name})', (tester) async {
      final base = mode == ThemeMode.light ? AppTokens.light : AppTokens.dark;
      final hc = mode == ThemeMode.light ? AppTokens.lightHighContrast : AppTokens.darkHighContrast;
      final (c, tokens) = await pumpApp(tester);
      c.read(themeModeProvider.notifier).set(mode);
      await tester.pump(); // MaterialApp chuyển theme có hoạt ảnh: khung đầu bắt đầu, khung sau mới tới đích
      await tester.pump(const Duration(seconds: 1));
      expect(tokens().ink3, base.ink3);
      c.read(highContrastProvider.notifier).set(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tokens().ink3, hc.ink3);
      expect((await SharedPreferences.getInstance()).getBool('pref.highContrast'), isTrue);
      c.read(highContrastProvider.notifier).set(false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tokens().ink3, base.ink3);
    });
  }

  testWidgets('hệ điều hành bật tăng tương phản thì theo, dù công tắc trong app tắt', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final (_, tokens) = await pumpApp(tester);
    expect(tokens().line, anyOf(AppTokens.lightHighContrast.line, AppTokens.darkHighContrast.line));
  });

  testWidgets('màn Cỡ chữ có công tắc tăng tương phản và lưu được', (tester) async {
    tester.view.physicalSize = const Size(402, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: TextSizePage()))));
    await tester.pump();
    final sw = find.byKey(const Key('a11y-contrast-switch'));
    await tester.ensureVisible(sw);
    await tester.tap(sw);
    await tester.pump();
    expect(c.read(highContrastProvider), isTrue);
  });
}

import 'dart:math' as math;

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/brand_colors.dart';
import 'package:best_note/features/auth/widgets/auth_widgets.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// Q211: dòng lý do trên nút Google/Apple bị khóa không được mờ theo nút (Opacity .55): chữ đạt 4,5:1 ở sáng/tối và đọc cùng nhãn.
void main() {
  setUpAll(loadTestFonts);
  const reason = 'Chưa cấu hình đăng nhập Google';

  for (final dark in [false, true]) {
    for (final google in [true, false]) {
      testWidgets('${google ? 'Google' : 'Apple'} bị khóa, ${dark ? 'tối' : 'sáng'}: chữ lý do đạt 4,5:1 sau mọi lớp mờ', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(MaterialApp(
          theme: buildTheme(dark ? Brightness.dark : Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ProviderButton(google: google, onTap: null, reason: reason, reasonKey: const Key('why'))),
        ));
        final text = tester.widget<Text>(find.byKey(const Key('why')));
        var alpha = text.style!.color!.a;
        for (final o in tester.widgetList<Opacity>(find.ancestor(of: find.byKey(const Key('why')), matching: find.byType(Opacity)))) {
          alpha *= o.opacity;
        }
        final bg = google ? BrandPalette.googleBg(dark) : BrandPalette.appleBg(dark);
        final fg = Color.lerp(bg, text.style!.color!.withValues(alpha: 1), alpha)!;
        expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5));
        expect(tester.getSemantics(find.byType(ProviderButton)).label, contains(reason), reason: 'trình đọc màn hình đọc cả lý do');
        handle.dispose();
      });
    }
  }
}

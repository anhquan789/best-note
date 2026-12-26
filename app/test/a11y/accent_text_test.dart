import 'dart:io';
import 'dart:math' as math;

import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _contrast(Color a, Color b) => (math.max(_lum(a), _lum(b)) + 0.05) / (math.min(_lum(a), _lum(b)) + 0.05);

/// Q278: hổ phách (`accent`) là màu nền/biểu tượng, không đủ tương phản cho chữ nhỏ trên nền sáng; chữ dùng `warn`.
void main() {
  test('không chỗ nào trong app/lib dùng accent làm màu chữ', () {
    final textColor = RegExp(r'(\bts\([^,]*\b(t|tokens)\.accent\b)|(TextStyle\([^)]*\bcolor:[^,)]*\b(t|tokens)\.accent\b(?!\s*:))');
    final bad = <String>[
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
        for (final (i, line) in f.readAsLinesSync().indexed)
          // `backgroundColor: cur ? t.accent` là nền, không phải chữ.
          if (textColor.hasMatch(line.replaceAll(RegExp(r'backgroundColor:[^,)]*'), ''))) '${f.path}:${i + 1}',
    ];
    expect(bad, isEmpty);
  });

  test('warn đạt 4,5:1 trên mọi nền mà sáu chỗ chữ này đứng (sáng và tối)', () {
    for (final t in [AppTokens.light, AppTokens.dark]) {
      for (final bg in [t.bg, t.surface, t.surface2]) {
        expect(_contrast(t.warn, bg), greaterThanOrEqualTo(4.5));
      }
    }
    expect(_contrast(AppTokens.light.accent, AppTokens.light.surface), lessThan(4.5), reason: 'lý do có luật này');
  });
}

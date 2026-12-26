import 'dart:math' as math;

import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Độ sáng tương đối theo WCAG 2.x.
double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

/// Tỉ lệ tương phản WCAG (1..21).
double contrast(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  final hi = math.max(la, lb), lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

typedef Pair = (String, Color Function(AppTokens), Color Function(AppTokens));

/// Mọi cặp (chữ, nền) mà app thực sự dùng cho CHỮ THƯỜNG (< 18pt đậm): chữ chính/phụ/mờ trên các nền, chữ nhấn trên nền nhạt,
/// chữ trên nút đặc. Chữ lớn đậm được phép 3:1 nhưng ta giữ chuẩn cao hơn cho đơn giản.
final pairs = <Pair>[
  for (final bg in <(String, Color Function(AppTokens))>[('bg', (t) => t.bg), ('surface', (t) => t.surface), ('surface2', (t) => t.surface2), ('surface3', (t) => t.surface3)]) ...[
    ('ink / ${bg.$1}', (t) => t.ink, bg.$2),
    ('ink2 / ${bg.$1}', (t) => t.ink2, bg.$2),
    ('ink3 / ${bg.$1}', (t) => t.ink3, bg.$2),
  ],
  ('primary / bg', (t) => t.primary, (t) => t.bg),
  ('primary / surface', (t) => t.primary, (t) => t.surface),
  ('primary / surface2', (t) => t.primary, (t) => t.surface2),
  ('primary / primarySoft', (t) => t.primary, (t) => t.primarySoft),
  ('primaryInk / primary', (t) => t.primaryInk, (t) => t.primary),
  ('onAccent / accent', (t) => t.onAccent, (t) => t.accent),
  ('ink / accentSoft', (t) => t.ink, (t) => t.accentSoft),
  ('danger / surface', (t) => t.danger, (t) => t.surface),
  ('danger / bg', (t) => t.danger, (t) => t.bg),
  ('danger / dangerSoft', (t) => t.danger, (t) => t.dangerSoft),
  ('onColor / danger', (t) => t.onColor, (t) => t.danger),
  ('success / surface', (t) => t.success, (t) => t.surface),
  ('success / bg', (t) => t.success, (t) => t.bg),
  ('success / successSoft', (t) => t.success, (t) => t.successSoft),
  ('onColor / success', (t) => t.onColor, (t) => t.success),
  ('warn / surface', (t) => t.warn, (t) => t.surface),
  ('warn / bg', (t) => t.warn, (t) => t.bg),
  ('warn / warnSoft', (t) => t.warn, (t) => t.warnSoft),
  ('info / surface', (t) => t.info, (t) => t.surface),
  ('info / bg', (t) => t.info, (t) => t.bg),
  ('info / infoSoft', (t) => t.info, (t) => t.infoSoft),
];

void main() {
  test('hàm đo đúng theo giá trị chuẩn: đen/trắng = 21, cùng màu = 1, đối xứng', () {
    expect(contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)), closeTo(21, 0.01));
    expect(contrast(const Color(0xFF777777), const Color(0xFF777777)), closeTo(1, 0.001));
    expect(contrast(const Color(0xFF767676), const Color(0xFFFFFFFF)), closeTo(4.54, 0.02), reason: 'xám #767676 trên trắng là mốc 4.5 kinh điển');
    expect(contrast(const Color(0xFF1B2024), const Color(0xFFFAF8F4)), closeTo(contrast(const Color(0xFFFAF8F4), const Color(0xFF1B2024)), 1e-9));
  });

  for (final mode in [('sáng', AppTokens.light), ('tối', AppTokens.dark)]) {
    group('tương phản chữ thường ≥ 4.5:1 — chế độ ${mode.$1}', () {
      for (final p in pairs) {
        test(p.$1, () {
          final r = contrast(p.$2(mode.$2), p.$3(mode.$2));
          expect(r, greaterThanOrEqualTo(4.5), reason: '${p.$1} chỉ đạt ${r.toStringAsFixed(2)}:1');
        });
      }
    });
  }
}

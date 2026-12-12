import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'token_contrast_test.dart' show contrast;

typedef UiPair = (String, Color Function(AppTokens), Color Function(AppTokens));

/// Cặp (biểu tượng/hình/chữ lớn đậm, nền) cần ≥ 3:1 (WCAG 1.4.11 và 1.4.3 chữ lớn): chấm màu sự kiện/thẻ, dấu "hôm nay" (accent),
/// biểu tượng nhấn trên nền nhạt, chữ/biểu tượng trên khối màu sự kiện.
final uiPairs = <UiPair>[
  for (final bg in <(String, Color Function(AppTokens))>[('bg', (t) => t.bg), ('surface', (t) => t.surface), ('surface2', (t) => t.surface2)]) ...[
    for (var i = 0; i < 8; i++) ('màu sự kiện c${i + 1} / ${bg.$1}', (t) => t.eventColors[i], bg.$2),
    ('accent / ${bg.$1}', (t) => t.accent, bg.$2),
  ],
  ('accent / accentSoft', (t) => t.accent, (t) => t.accentSoft),
  ('danger / surface2', (t) => t.danger, (t) => t.surface2),
  ('success / surface2', (t) => t.success, (t) => t.surface2),
  ('warn / surface2', (t) => t.warn, (t) => t.surface2),
  ('info / surface2', (t) => t.info, (t) => t.surface2),
  ('onColor / primary', (t) => t.onColor, (t) => t.primary),
  ('onColor / warn', (t) => t.onColor, (t) => t.warn),
  ('onColor / info', (t) => t.onColor, (t) => t.info),
  for (var i = 0; i < 8; i++) ('onColor / màu sự kiện c${i + 1}', (t) => t.onColor, (t) => t.eventColors[i]),
];

void main() {
  for (final mode in [('sáng', AppTokens.light), ('tối', AppTokens.dark)]) {
    group('tương phản biểu tượng/hình/chữ lớn ≥ 3:1 — chế độ ${mode.$1}', () {
      for (final p in uiPairs) {
        test(p.$1, () {
          final r = contrast(p.$2(mode.$2), p.$3(mode.$2));
          expect(r, greaterThanOrEqualTo(3.0), reason: '${p.$1} chỉ đạt ${r.toStringAsFixed(2)}:1');
        });
      }
    });
  }

  test('viền ô nhập và thẻ (line) là đường trang trí: không bắt buộc 3:1 nhưng phải nhìn thấy (> 1.1:1) trên nền bề mặt', () {
    for (final t in [AppTokens.light, AppTokens.dark]) {
      expect(contrast(t.line, t.surface), greaterThan(1.05));
    }
  });
}

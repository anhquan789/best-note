import 'dart:io';

import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// `tokens.css` (gốc) phải khớp `tokens.dart` ở mọi màu đặc: nếu chỉnh một bên mà quên bên kia, test này đỏ.
Map<String, String> _block(String css, String selector) {
  final start = css.indexOf(selector);
  expect(start, greaterThanOrEqualTo(0), reason: 'không thấy khối $selector');
  final end = css.indexOf('}', start);
  final body = css.substring(css.indexOf('{', start) + 1, end);
  return {for (final m in RegExp(r'--([a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{6})\b').allMatches(body)) m.group(1)!: m.group(2)!.toUpperCase()};
}

String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Map<String, Color> expected(AppTokens t) => {
      'bg': t.bg, 'surface': t.surface, 'surface-2': t.surface2, 'surface-3': t.surface3,
      'ink': t.ink, 'ink-2': t.ink2, 'ink-3': t.ink3, 'line': t.line,
      'primary': t.primary, 'primary-ink': t.primaryInk, 'primary-soft': t.primarySoft,
      'accent': t.accent, 'accent-soft': t.accentSoft,
      'danger': t.danger, 'danger-soft': t.dangerSoft, 'success': t.success, 'success-soft': t.successSoft,
      'warn': t.warn, 'warn-soft': t.warnSoft, 'info': t.info, 'info-soft': t.infoSoft, 'on-color': t.onColor,
      for (var i = 0; i < 8; i++) 'c${i + 1}': t.eventColors[i],
    };

void main() {
  final css = File('../design/prototype/assets/css/tokens.css').readAsStringSync();
  for (final m in [('sáng', ':root{', AppTokens.light), ('tối', ':root[data-theme="dark"]{', AppTokens.dark)]) {
    test('tokens.css khớp tokens.dart — chế độ ${m.$1}', () {
      final vars = _block(css, m.$2);
      expected(m.$3).forEach((name, color) {
        expect(vars[name], hex(color), reason: '--$name trong CSS khác Flutter');
      });
    });
  }
}

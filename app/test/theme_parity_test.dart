import 'dart:io';

import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Màu dạng `#RRGGBB` của biến CSS [name] trong [css]: mọi lần xuất hiện theo thứ tự (sáng trước, các khối tối sau).
List<String> cssValues(String css, String name) => [for (final m in RegExp('--$name:\\s*(#[0-9A-Fa-f]{6})').allMatches(css)) m.group(1)!.toUpperCase()];

String hex(Color c) => '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

void main() {
  // `tokens.css` là gốc của bộ token (CLAUDE.md); AppTokens phải khớp từng màu, cả sáng lẫn tối.
  final css = File('../design/prototype/assets/css/tokens.css').readAsStringSync();
  final fields = <String, (Color Function(AppTokens), Color Function(AppTokens))>{
    'bg': ((t) => t.bg, (t) => t.bg),
    'surface': ((t) => t.surface, (t) => t.surface),
    'surface-2': ((t) => t.surface2, (t) => t.surface2),
    'surface-3': ((t) => t.surface3, (t) => t.surface3),
    'ink': ((t) => t.ink, (t) => t.ink),
    'ink-2': ((t) => t.ink2, (t) => t.ink2),
    'ink-3': ((t) => t.ink3, (t) => t.ink3),
    'line': ((t) => t.line, (t) => t.line),
    'primary': ((t) => t.primary, (t) => t.primary),
    'primary-ink': ((t) => t.primaryInk, (t) => t.primaryInk),
    'primary-soft': ((t) => t.primarySoft, (t) => t.primarySoft),
    'danger': ((t) => t.danger, (t) => t.danger),
    'danger-soft': ((t) => t.dangerSoft, (t) => t.dangerSoft),
    'success': ((t) => t.success, (t) => t.success),
    'success-soft': ((t) => t.successSoft, (t) => t.successSoft),
    'warn': ((t) => t.warn, (t) => t.warn),
    'warn-soft': ((t) => t.warnSoft, (t) => t.warnSoft),
    'info': ((t) => t.info, (t) => t.info),
    'info-soft': ((t) => t.infoSoft, (t) => t.infoSoft),
  };

  test('tokens.css đọc được và có đủ các biến cần so', () {
    for (final name in fields.keys) {
      expect(cssValues(css, name), isNotEmpty, reason: '--$name');
    }
  });

  for (final e in fields.entries) {
    test('màu --${e.key}: giá trị SÁNG đầu tiên trong CSS khớp AppTokens.light', () {
      expect(cssValues(css, e.key).first, hex(e.value.$1(AppTokens.light)));
    });
    test('màu --${e.key}: mọi giá trị TỐI trong CSS (các khối sau) khớp AppTokens.dark', () {
      final v = cssValues(css, e.key);
      expect(v.length, greaterThan(1), reason: 'phải có khối tối');
      for (final dark in v.skip(1)) {
        expect(dark, hex(e.value.$2(AppTokens.dark)));
      }
    });
  }
}

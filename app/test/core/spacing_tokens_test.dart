import 'dart:io';

import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

/// Giá trị px của biến CSS [name] (`--s1:4px` hoặc `--t-sm: calc(14px * ...)`), null nếu không có.
double? cssPx(String css, String name) {
  final m = RegExp('--${RegExp.escape(name)}:\\s*(?:calc\\()?(\\d+(?:\\.\\d+)?)px').firstMatch(css);
  return m == null ? null : double.parse(m.group(1)!);
}

void main() {
  // `tokens.css` là gốc (CLAUDE.md): khoảng cách, cỡ chữ và vùng chạm của AppTokens phải khớp từng giá trị.
  final css = File('../design/prototype/assets/css/tokens.css').readAsStringSync();
  final expected = <String, double>{
    's-half': AppTokens.sHalf,
    's1': AppTokens.s1,
    's1h': AppTokens.s1h,
    's2': AppTokens.s2,
    's2h': AppTokens.s2h,
    's3': AppTokens.s3,
    's4': AppTokens.s4,
    's5': AppTokens.s5,
    's6': AppTokens.s6,
    's8': AppTokens.s8,
    's10': AppTokens.s10,
    'touch-min': AppTokens.touchMin,
    'touch': AppTokens.touch,
    'touch-lg': AppTokens.touchLg,
    't-xs': AppTokens.tXs,
    't-sm': AppTokens.tSm,
    't-body': AppTokens.tBody,
    't-h': AppTokens.tH,
    't-lg': AppTokens.tLg,
    't-xl': AppTokens.tXl,
    't-title': AppTokens.tTitle,
    't-display': AppTokens.tDisplay,
  };

  for (final e in expected.entries) {
    test('--${e.key} trong tokens.css = ${e.value} (khớp AppTokens)', () {
      expect(cssPx(css, e.key), e.value);
    });
  }

  test('thang khoảng cách tăng dần, không trùng giá trị', () {
    final v = [AppTokens.sHalf, AppTokens.s1, AppTokens.s1h, AppTokens.s2, AppTokens.s2h, AppTokens.s3, AppTokens.s4, AppTokens.s5, AppTokens.s6, AppTokens.s8, AppTokens.s10];
    expect([...v]..sort(), v);
    expect(v.toSet().length, v.length);
  });

  test('thang cỡ chữ tăng dần, không trùng giá trị', () {
    final v = [AppTokens.tXs, AppTokens.tSm, AppTokens.tBody, AppTokens.tH, AppTokens.tLg, AppTokens.tXl, AppTokens.tTitle, AppTokens.tDisplay];
    expect([...v]..sort(), v);
    expect(v.toSet().length, v.length);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../settings/settings_no_magic_numbers_test.dart' show magicNumbers;

/// Số cứng ở độ dày viền: `width:` trong `Border.all(...)`/`BorderSide(...)` (dùng `AppTokens.stroke`/`strokeStrong`).
List<String> magicStrokes(String src) {
  final hits = <String>[];
  for (final m in RegExp(r'(Border\.all|BorderSide)\(([^()]*(\([^()]*\)[^()]*)*)\)').allMatches(src)) {
    final w = RegExp(r'width:\s*(-?\d+(\.\d+)?)\s*[,)]?').firstMatch('${m.group(2)})');
    if (w != null && double.parse(w.group(1)!) != 0) hits.add(m.group(0)!.replaceAll('\n', ' '));
  }
  return hits;
}

void main() {
  test('bộ dò độ dày viền: bắt số cứng, bỏ qua token và số 0', () {
    expect(magicStrokes("Border.all(color: t.primary, width: 2)").length, 1);
    expect(magicStrokes("BorderSide(color: t.line, width: 1.5)").length, 1);
    expect(magicStrokes("Border.all(color: t.primary, width: AppTokens.strokeStrong)"), isEmpty);
    expect(magicStrokes("Border.all(color: t.line)"), isEmpty);
    expect(magicStrokes("BorderSide(color: t.line, width: 0)"), isEmpty);
  });

  // Q22: thư mục editor không còn số cứng cho khoảng cách, cỡ chữ và độ dày viền (CLAUDE.md: dùng token).
  final files = [for (final f in Directory('lib/features/editor').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
  test('có tệp để kiểm', () => expect(files, isNotEmpty));
  for (final f in files) {
    test('${f.path} không còn số cứng cho SizedBox/EdgeInsets/cỡ chữ', () => expect(magicNumbers(f.readAsStringSync()), isEmpty));
    test('${f.path} không còn số cứng cho độ dày viền', () => expect(magicStrokes(f.readAsStringSync()), isEmpty));
  }

  test('token độ dày viền có ở Flutter và CSS với cùng giá trị', () {
    final dart = File('lib/core/theme/tokens.dart').readAsStringSync();
    final css = File('../design/prototype/assets/css/tokens.css').readAsStringSync();
    expect(RegExp(r'stroke\s*=\s*1\b').hasMatch(dart), isTrue);
    expect(RegExp(r'strokeStrong\s*=\s*2\b').hasMatch(dart), isTrue);
    expect(RegExp(r'--stroke:\s*1px').hasMatch(css), isTrue);
    expect(RegExp(r'--stroke-strong:\s*2px').hasMatch(css), isTrue);
  });
}

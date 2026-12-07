import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Số cứng cho cỡ chữ trong [src]: `fontSize: <số ≠ 0>`, kể cả số thập phân và số đứng riêng trong biểu thức
/// (`fontSize: cond ? 12 : 14`). Hợp lệ: token (`AppTokens.tBody`), biểu thức có token và hệ số nhân/chia (`AppTokens.tSm * 1.1`),
/// biến (`fontSize: size`). Chỉ xét giá trị của tham số `fontSize:` ở độ sâu ngoặc cấp 1.
List<String> magicFontSizes(String src) {
  final hits = <String>[];
  final loose = RegExp(r'(?<![\w.*/]\s{0,3})(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])');
  for (final m in RegExp(r'\bfontSize:\s*').allMatches(src)) {
    var depth = 0, i = m.end;
    for (; i < src.length; i++) {
      final c = src[i];
      if (c == '(' || c == '[' || c == '{') {
        depth++;
      } else if (c == ')' || c == ']' || c == '}') {
        if (depth == 0) break;
        depth--;
      } else if (c == ',' && depth == 0) {
        break;
      }
    }
    final value = src.substring(m.end, i).trim();
    if (loose.allMatches(value).any((x) => double.parse(x.group(1)!) != 0)) hits.add('fontSize: $value');
  }
  return hits;
}

void main() {
  test('bộ dò: bắt cỡ chữ cứng (kể cả thập phân và trong biểu thức), bỏ qua token, biến và hệ số', () {
    const bad = '''
      TextStyle(fontSize: 16);
      TextStyle(color: c, fontSize: 12.5, height: 1.7);
      TextStyle(fontSize: big ? 28 : AppTokens.tSm);
      TextStyle(fontSize: 9, fontWeight: FontWeight.w800);
    ''';
    expect(magicFontSizes(bad).length, 4);
    const good = '''
      TextStyle(fontSize: AppTokens.tBody);
      TextStyle(fontSize: AppTokens.tSm * 1.1, height: 1.4);
      TextStyle(fontSize: size, letterSpacing: .5);
      TextStyle(fontSize: 0);
      ts(ink, AppTokens.tXs, h: 1.3);
    ''';
    expect(magicFontSizes(good), isEmpty);
  });

  final files = [for (final f in Directory('lib/features').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
  test('có tệp để kiểm', () => expect(files, isNotEmpty));
  for (final f in files) {
    test('${f.path} không còn fontSize cứng', () {
      expect(magicFontSizes(f.readAsStringSync()), isEmpty);
    });
  }
}

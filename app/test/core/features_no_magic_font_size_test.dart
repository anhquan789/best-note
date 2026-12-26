import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Số cứng cho cỡ chữ trong [src]: `fontSize: <số ≠ 0>`, kể cả số thập phân và số đứng riêng trong biểu thức
/// (`fontSize: cond ? 12 : 14`). Hợp lệ: token (`AppTokens.tBody`), biểu thức có token và hệ số nhân/chia (`AppTokens.tSm * 1.1`),
/// biến (`fontSize: size`). Chỉ xét giá trị của tham số `fontSize:` ở độ sâu ngoặc cấp 1.
List<String> magicFontSizes(String src) {
  final hits = <String>[];
  final loose = RegExp(
    r'(?<![\w.*/]\s{0,3})(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])',
  );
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
    if (loose.allMatches(value).any((x) => double.parse(x.group(1)!) != 0)) {
      hits.add('fontSize: $value');
    }
  }
  return hits;
}

/// Số cứng ở tham số thứ hai (cỡ chữ) của `ts(màu, cỡ, ...)`: số đứng riêng trong biểu thức (`ts(c, big ? 28 : 14)`) cũng bị bắt.
/// Hợp lệ: token (`AppTokens.tSm`), biến, và hệ số nhân/chia (`AppTokens.tSm * 1.1`). Tham số có tên (`h: 1.4`) không phải cỡ chữ.
List<String> magicTsSizes(String src) {
  final hits = <String>[];
  final loose = RegExp(
    r'(?<![\w.*/]\s{0,3})(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])',
  );
  for (final m in RegExp(r'(?<![\w.])ts\(').allMatches(src)) {
    var depth = 0, i = m.end, start = m.end;
    String? str;
    final args = <String>[];
    for (; i < src.length; i++) {
      final c = src[i];
      if (str != null) {
        if (c == '\\') {
          i++;
        } else if (c == str) {
          str = null;
        }
      } else if (c == "'" || c == '"') {
        str = c;
      } else if (c == '(' || c == '[' || c == '{') {
        depth++;
      } else if (c == ')' || c == ']' || c == '}') {
        if (depth == 0) break;
        depth--;
      } else if (c == ',' && depth == 0) {
        args.add(src.substring(start, i));
        start = i + 1;
      }
    }
    args.add(src.substring(start, i));
    if (args.length < 2) continue;
    final size = args[1].trim();
    if (RegExp(r'^\w+\s*:').hasMatch(size)) {
      continue; // tham số có tên: ts(c, h: 1.2) không có cỡ chữ ở vị trí 2
    }
    if (loose.allMatches(size).any((x) => double.parse(x.group(1)!) != 0)) {
      hits.add('ts(${args[0].trim()}, $size ...)');
    }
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

  test('bộ dò ts(): bắt cỡ chữ cứng ở tham số thứ hai, kể cả trong biểu thức và khi màu là lời gọi hàm', () {
    const bad = '''
      Text('a', style: ts(t.ink, 14));
      Text('a', style: ts(t.ink2, 12.5, w: FontWeight.w700));
      Text('a', style: ts(on ? t.primary : t.ink, big ? 28 : AppTokens.tSm, h: 1.2));
      Text('a', style: ts(Color.lerp(a, b, .5)!, 16, ls: .4));
    ''';
    expect(magicTsSizes(bad).length, 4);
    const good = '''
      Text('a', style: ts(t.ink, AppTokens.tSm));
      Text('a', style: ts(t.ink, AppTokens.tBody * 1.1, h: 1.4));
      Text('a', style: ts(t.ink, size, w: FontWeight.w800));
      Text('a', style: ts(t.ink, fontSizeFor(context), h: 1.45));
      Text('a', style: ts(Color.lerp(a, b, .5)!, AppTokens.tXs));
      final x = tsx(t.ink, 14); // hàm khác tên
    ''';
    expect(magicTsSizes(good), isEmpty);
  });

  final files = [
    for (final f in Directory('lib/features').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart')) f,
  ];
  test('có tệp để kiểm', () => expect(files, isNotEmpty));
  for (final f in files) {
    test('${f.path} không còn fontSize cứng', () {
      expect(magicFontSizes(f.readAsStringSync()), isEmpty);
    });
  }

  // Q59: cỡ chữ truyền cho ts(màu, cỡ) cũng phải là token, ở features/** và core/widgets/**.
  final tsFiles = [
    for (final d in ['lib/features', 'lib/core/widgets'])
      for (final f in Directory(d).listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart')) f,
  ];
  test('có tệp để kiểm ts()', () => expect(tsFiles.length, greaterThan(100)));
  for (final f in tsFiles) {
    test('${f.path} không còn cỡ chữ cứng trong ts()', () {
      expect(magicTsSizes(f.readAsStringSync()), isEmpty);
    });
  }
}

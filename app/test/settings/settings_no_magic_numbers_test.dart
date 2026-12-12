import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Mọi vị trí số cứng trong [src]: tham số width/height của `SizedBox`, mọi số khác 0 trong `EdgeInsets.*(...)`,
/// và cỡ chữ (đối số thứ hai) của `ts(...)`. Chỉ xét ở độ sâu ngoặc cấp 1 của lời gọi.
List<String> magicNumbers(String src) {
  final hits = <String>[];
  final num = RegExp(r'^-?\d+(\.\d+)?$');

  /// Tách các đối số ở cấp 1 của lời gọi bắt đầu ngay sau dấu '(' tại [open].
  List<String> args(int open) {
    var depth = 0, start = open + 1;
    final out = <String>[];
    for (var i = open; i < src.length; i++) {
      final c = src[i];
      if (c == '(' || c == '[' || c == '{') {
        depth++;
      } else if (c == ')' || c == ']' || c == '}') {
        depth--;
        if (depth == 0) {
          out.add(src.substring(start, i).trim());
          return out;
        }
      } else if (c == ',' && depth == 1) {
        out.add(src.substring(start, i).trim());
        start = i + 1;
      }
    }
    return out;
  }

  String around(int i) => src.substring(i, (i + 60).clamp(0, src.length)).replaceAll('\n', ' ');

  for (final m in RegExp(r'SizedBox\(').allMatches(src)) {
    for (final a in args(m.end - 1)) {
      final kv = RegExp(r'^(width|height):\s*(.+)$', dotAll: true).firstMatch(a);
      if (kv != null && num.hasMatch(kv.group(2)!) && double.parse(kv.group(2)!) != 0) hits.add('SizedBox ${around(m.start)}');
    }
  }
  for (final m in RegExp(r'EdgeInsets\.(all|symmetric|only|fromLTRB)\(').allMatches(src)) {
    for (final a in args(m.end - 1)) {
      final v = a.contains(':') ? a.split(':').last.trim() : a;
      if (num.hasMatch(v) && double.parse(v) != 0) hits.add('EdgeInsets ${around(m.start)}');
    }
  }
  for (final m in RegExp(r'(?<![A-Za-z0-9_.])ts\(').allMatches(src)) {
    final a = args(m.end - 1);
    if (a.length > 1 && num.hasMatch(a[1])) hits.add('ts ${around(m.start)}');
  }
  return hits;
}

void main() {
  test('bộ dò: bắt đúng ba kiểu số cứng và bỏ qua token, số 0, tham số khác', () {
    const bad = '''
      const SizedBox(height: 12);
      const EdgeInsets.symmetric(horizontal: 16, vertical: AppTokens.s2);
      Text('x', style: ts(t.ink, 14, w: FontWeight.w600));
      ts(on ? t.primary : t.ink, 16)
    ''';
    expect(magicNumbers(bad).length, 4);
    const good = '''
      const SizedBox(height: AppTokens.s3);
      const SizedBox(width: 0);
      const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2);
      ts(t.ink, AppTokens.tSm, w: FontWeight.w600);
      Container(width: 72, height: 1);
      SizedBox(child: Text('a'), width: AppTokens.s4);
    ''';
    expect(magicNumbers(good), isEmpty);
  });

  // Q10: thư mục settings không còn số cứng cho khoảng cách và cỡ chữ (CLAUDE.md: dùng token).
  final files = [for (final f in Directory('lib/features/settings').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
  test('có tệp để kiểm', () => expect(files, isNotEmpty));
  for (final f in files) {
    test('${f.path} không còn số cứng cho SizedBox/EdgeInsets/cỡ chữ', () {
      expect(magicNumbers(f.readAsStringSync()), isEmpty);
    });
  }
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Số cứng cho khoảng cách và bo góc trong [src]: `SizedBox(width|height: <số ≠ 0>)`, mọi số ≠ 0 trong `EdgeInsets*.(all|symmetric|only|fromLTRB|fromSTEB)(...)`,
/// và `Radius.circular(<số ≠ 0>)` (gồm `BorderRadius.circular`). Số thập phân cũng bị bắt. Chỉ xét ở độ sâu ngoặc cấp 1 của lời gọi.
/// Hợp lệ: token (`AppTokens.*`), số 0, biểu thức có token (`AppTokens.s2 * 1.5`).
List<String> magicSpacing(String src) {
  final hits = <String>[];
  final number = RegExp(r'^-?\d+(\.\d+)?$');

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
  bool bad(String v) => number.hasMatch(v) && double.parse(v) != 0;

  for (final m in RegExp(r'SizedBox\(').allMatches(src)) {
    for (final a in args(m.end - 1)) {
      final kv = RegExp(r'^(width|height):\s*(.+)$', dotAll: true).firstMatch(a);
      if (kv != null && bad(kv.group(2)!)) hits.add('SizedBox ${around(m.start)}');
    }
  }
  for (final m in RegExp(r'EdgeInsets(?:Directional)?\.(all|symmetric|only|fromLTRB|fromSTEB)\(').allMatches(src)) {
    for (final a in args(m.end - 1)) {
      final v = a.contains(':') ? a.split(':').last.trim() : a;
      if (bad(v)) hits.add('EdgeInsets ${around(m.start)}');
    }
  }
  for (final m in RegExp(r'Radius\.circular\(').allMatches(src)) {
    for (final a in args(m.end - 1)) {
      if (bad(a)) hits.add('Radius ${around(m.start)}');
    }
  }
  return hits;
}

void main() {
  test('bộ dò: bắt số cứng (kể cả thập phân) và bỏ qua token, số 0, tham số khác', () {
    const bad = '''
      const SizedBox(height: 12);
      const SizedBox(width: 2.5);
      const EdgeInsets.symmetric(horizontal: 16, vertical: AppTokens.s2);
      const EdgeInsets.all(1.5);
      BorderRadius.circular(14);
      Radius.circular(0.5);
    ''';
    expect(magicSpacing(bad).length, 6);
    const good = '''
      const SizedBox(height: AppTokens.s3);
      const SizedBox(width: 0);
      const SizedBox.shrink();
      const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2);
      BorderRadius.circular(AppTokens.rMd);
      BorderRadius.circular(AppTokens.rLg * rf);
      Container(width: 72, height: 1);
      SizedBox(child: Text('a'), width: AppTokens.s4);
    ''';
    expect(magicSpacing(good), isEmpty);
  });

  final files = [for (final f in Directory('lib/features').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
  test('có tệp để kiểm', () => expect(files, isNotEmpty));
  for (final f in files) {
    test('${f.path} không còn số cứng cho SizedBox/EdgeInsets/bo góc', () {
      expect(magicSpacing(f.readAsStringSync()), isEmpty);
    });
  }
}

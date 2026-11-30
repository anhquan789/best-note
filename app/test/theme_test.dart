import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Quy tắc theme (CLAUDE.md): cấm hardcode màu ngoài tokens.dart và brand_colors.dart.
/// Bắt: Color(0x…), Color.fromARGB/fromRGBO/from(…), Colors.* (trừ Colors.transparent).
final _bad = RegExp(
  r'(?<![A-Za-z0-9_])Color\s*\(\s*0x'
  r'|(?<![A-Za-z0-9_])Color\s*\.\s*(fromARGB|fromRGBO|from)\s*\('
  r'|(?<![A-Za-z0-9_])Colors\s*\.\s*(?!transparent\b)',
);

/// Bỏ phần chú thích `//` ở cuối dòng (không đụng tới `//` trong chuỗi như URL).
String _code(String line) {
  var inStr = '';
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (inStr.isNotEmpty) {
      if (c == r'\') {
        i++;
      } else if (c == inStr) {
        inStr = '';
      }
    } else if (c == "'" || c == '"') {
      inStr = c;
    } else if (c == '/' && i + 1 < line.length && line[i + 1] == '/') {
      return line.substring(0, i);
    }
  }
  return line;
}

bool hasHardcodedColor(String line) => _bad.hasMatch(_code(line));

void main() {
  test('bộ lọc bắt đủ các dạng hardcode và bỏ qua chú thích', () {
    for (final s in [
      'final a = Color(0xFF112233);',
      'final a = Color.fromARGB(255, 1, 2, 3);',
      'final a = Color.fromRGBO(1, 2, 3, .5);',
      'final a = Color.from(alpha: 1, red: 0, green: 0, blue: 0);',
      'final a = Colors.red;',
      'final a = Colors .white; // x',
      'final a = Colors.red.shade100;',
    ]) {
      expect(hasHardcodedColor(s), isTrue, reason: s);
    }
    for (final s in [
      'final a = Colors.transparent;',
      '// dùng Colors.white ở đây là sai',
      '/// Ví dụ Color(0xFF000000)',
      'final a = t.primary; // không phải Colors.red',
      'final a = BrandColors.google;',
    ]) {
      expect(hasHardcodedColor(s), isFalse, reason: s);
    }
  });

  test('app/lib không hardcode màu ngoài tokens.dart và brand_colors.dart', () {
    final allowed = ['core/theme/tokens.dart', 'core/theme/brand_colors.dart'];
    final violations = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || allowed.any(path.endsWith)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (hasHardcodedColor(lines[i])) violations.add('$path:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(violations, isEmpty, reason: 'Hardcode màu, hãy dùng token:\n${violations.join('\n')}');
  });

  test('app/lib không tự đặt thời lượng/đường cong hiệu ứng ngoài app_motion.dart', () {
    final rules = {
      'Curves.': RegExp(r'\bCurves\.'),
      'duration: Duration(...)': RegExp(r'duration:\s*(const\s+)?Duration\('),
      'AnimationController(... Duration(...))': RegExp(r'AnimationController\([^)]*Duration\('),
      'Cubic(...)': RegExp(r'\bCubic\('),
    };
    final violations = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || path.endsWith('core/theme/app_motion.dart') || path.contains('lib/data/')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        for (final r in rules.entries) {
          if (r.value.hasMatch(code)) violations.add('$path:${i + 1} [${r.key}]: ${lines[i].trim()}');
        }
      }
    }
    expect(violations, isEmpty, reason: 'Dùng context.motion / AppMotion thay vì tự đặt:\n${violations.join('\n')}');
  });
}

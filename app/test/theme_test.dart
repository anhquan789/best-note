import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Quy tắc theme (CLAUDE.md): cấm Color(0x…) và Colors.* (trừ transparent) ngoài hai file nguồn token.
void main() {
  test('app/lib không hardcode màu ngoài tokens.dart và brand_colors.dart', () {
    final allowed = ['core/theme/tokens.dart', 'core/theme/brand_colors.dart'];
    final bad = RegExp(r'Color\(\s*0x|(?<![A-Za-z0-9_])Colors\.(?!transparent\b)');
    final violations = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || allowed.any(path.endsWith)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (bad.hasMatch(lines[i])) violations.add('$path:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(violations, isEmpty, reason: 'Hardcode màu, hãy dùng token:\n${violations.join('\n')}');
  });
}

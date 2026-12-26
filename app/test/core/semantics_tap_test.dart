import 'dart:io';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/subpage_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q304: `Semantics(excludeSemantics: true)` bỏ luôn thao tác bấm của con, nên nút phải tự truyền `onTap`, nếu không trình đọc màn hình,
/// công tắc và điều khiển giọng nói không bấm được.
void main() {
  test('nút có excludeSemantics phải truyền onTap; thao tác có thể tắt (null) thì phải khai enabled', () {
    final noTap = <String>[], noEnabled = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final src = f.readAsStringSync();
      for (final m in RegExp(r'(?<![\w.])Semantics\(').allMatches(src)) {
        final args = _args(src, m.end - 1);
        if (args['excludeSemantics'] != 'true') continue;
        final at = '${f.path}:${'\n'.allMatches(src.substring(0, m.start)).length + 1}';
        final pressable = args.containsKey('button') || RegExp(r'\b(onTap|onPressed|onLongPress)\s*:').hasMatch(args['child'] ?? '');
        if (!pressable) continue;
        final tap = args['onTap'];
        if (tap == null) {
          noTap.add(at);
        } else if (!tap.startsWith('()') && RegExp(r'\bnull\b').hasMatch(tap) && !args.containsKey('enabled')) {
          // Closure `() => ...` luôn bấm được, dù bên trong có `null`; chỉ xét biểu thức mà bản thân onTap có thể là null.
          noEnabled.add(at);
        }
      }
    }
    expect(noTap, isEmpty, reason: 'thiếu onTap');
    expect(noEnabled, isEmpty, reason: 'onTap có thể null mà thiếu enabled');
  });

  testWidgets('nút quay lại của màn con bấm được qua cây trợ năng', (tester) async {
    final handle = tester.ensureSemantics();
    var backs = 0;
    await tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: SubpageBar(title: 'T', backLabel: 'Quay lại', onBack: () => backs++))));
    expect(tester.getSemantics(find.bySemanticsLabel('Quay lại')), isSemantics(isButton: true, hasTapAction: true));
    tester.semantics.tap(find.semantics.byLabel('Quay lại'));
    expect(backs, 1);
    handle.dispose();
  });
}

/// Tham số có tên của lời gọi mở ngoặc tại [open]: tên → mã nguồn giá trị.
Map<String, String> _args(String s, int open) {
  final out = <String, String>{};
  var start = open + 1, i = open + 1, depth = 0;
  void take(int end) {
    final part = s.substring(start, end).replaceFirst(RegExp(r'^(\s|//[^\n]*\n)*'), '');
    final m = RegExp(r'^(\w+)\s*:\s*').firstMatch(part);
    if (m != null) out[m[1]!] = part.substring(m.end).trim();
  }

  while (i < s.length) {
    final c = s[i];
    if (c == "'" || c == '"') {
      i = _skipString(s, i);
      continue;
    }
    if (s.startsWith('//', i)) {
      i = s.indexOf('\n', i);
      continue;
    }
    if ('([{'.contains(c)) depth++;
    if (')]}'.contains(c)) {
      if (depth == 0) {
        take(i);
        return out;
      }
      depth--;
    }
    if (c == ',' && depth == 0) {
      take(i);
      start = i + 1;
    }
    i++;
  }
  throw FormatException('ngoặc không khép', s.substring(open, open + 80));
}

/// Vị trí ngay sau chuỗi bắt đầu tại [i] (kể cả `${...}` có chuỗi lồng).
int _skipString(String s, int i) {
  final q = s[i];
  final triple = s.startsWith(q * 3, i), raw = i > 0 && s[i - 1] == 'r';
  i += triple ? 3 : 1;
  while (i < s.length) {
    if (!raw && s[i] == r'\') {
      i += 2;
      continue;
    }
    if (!raw && s.startsWith(r'${', i)) {
      var depth = 1;
      i += 2;
      while (depth > 0) {
        if (s[i] == "'" || s[i] == '"') {
          i = _skipString(s, i);
          continue;
        }
        if (s[i] == '{') depth++;
        if (s[i] == '}') depth--;
        i++;
      }
      continue;
    }
    if (triple ? s.startsWith(q * 3, i) : s[i] == q) return i + (triple ? 3 : 1);
    i++;
  }
  return i;
}

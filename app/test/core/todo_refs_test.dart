import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q263: ghi chú TODO phải nói được ai/khi nào làm, không để trôi: `TODO(Qnnn)`, `TODO(SCR-…)` hoặc `TODO(chờ chủ dự án…)`.
void main() {
  test('mọi TODO trong lib/ ghi mã việc, mã màn hoặc đang chờ chủ dự án', () {
    // Bỏ qua mã màn như SCR-MEET-TODO.
    final todo = RegExp(r'(?<![-\w])TODO(?![-\w])');
    final ok = RegExp(r'(?<![-\w])TODO\((Q\d+|SCR-[A-Z0-9-]+|chờ chủ dự án)');
    final bad = <String>[
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart'))
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (todo.allMatches(line).length != ok.allMatches(line).length) '${f.path}:${i + 1}',
    ];
    expect(bad, isEmpty);
  });
}

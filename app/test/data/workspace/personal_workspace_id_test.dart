import 'dart:io';

import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q250: một luật duy nhất để nhận biết không gian cá nhân. Lệch một nơi là có thể gửi dữ liệu cá nhân sang không gian chung.
void main() {
  test('bảng giá trị', () {
    for (final (id, personal, cloudPersonal) in [
      ('', false, false),
      ('local-ws', true, false),
      ('p_u1', true, true),
      (personalWorkspaceId('abc'), true, true),
      ('p_', true, true),
      ('w1', false, false),
      ('team-p_1', false, false),
      ('P_u1', false, false),
    ]) {
      expect(isPersonalWorkspaceId(id), personal, reason: 'isPersonalWorkspaceId("$id")');
      expect(isPersonalCloudId(id), cloudPersonal, reason: 'isPersonalCloudId("$id")');
    }
  });

  test('không nơi nào khác chép lại tiền tố p_', () {
    const home = 'lib/data/firebase/firestore_remote_gateway.dart';
    final copied = RegExp(r'''['"]p_(\$|['"])''');
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || path == home) continue;
      for (final (i, line) in f.readAsLinesSync().indexed) {
        if (copied.hasMatch(line)) bad.add('$path:${i + 1}');
      }
    }
    expect(bad, isEmpty);
  });
}

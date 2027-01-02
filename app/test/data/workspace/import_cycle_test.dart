import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Review #551: tầng `workspace` không được import ngược tầng `providers` (từng tạo vòng lặp với share_link_providers).
void main() {
  test('data/workspace không import data/providers', () {
    final offenders = [
      for (final f in Directory('lib/data/workspace').listSync().whereType<File>())
        if (f.readAsStringSync().contains("import '../providers/")) f.path,
    ];
    expect(offenders, isEmpty);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'golden_comparator.dart';

/// Danh sách golden cũ phải gọn và đúng: mỗi khóa là một ảnh có thật, ngưỡng nằm trong (0,5%, 100%].
/// Cấm thêm ảnh mới / nới ngưỡng so với nhánh gốc do `tool/golden_legacy_guard.py` kiểm trong CI.
void main() {
  final legacy = loadGoldenLegacy();

  test('mỗi ảnh trong danh sách cũ tồn tại (ảnh đã xóa thì xóa khỏi danh sách)', () {
    final missing = legacy.keys.where((k) => !File('test/$k').existsSync()).toList();
    expect(missing, isEmpty);
  });

  test('ngưỡng riêng lớn hơn ngưỡng chặt và không quá 100%', () {
    for (final e in legacy.entries) {
      expect(e.value, greaterThan(goldenTolerance * 100), reason: '${e.key}: ngưỡng ≤ chặt thì xóa khỏi danh sách');
      expect(e.value, lessThanOrEqualTo(100), reason: e.key);
    }
  });
}

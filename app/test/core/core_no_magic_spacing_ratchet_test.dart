import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'features_no_magic_spacing_test.dart' show magicSpacing;

/// Q107 (WP-19): bộ quét khoảng cách/bo góc cứng (`SizedBox`, `EdgeInsets*`, `Radius.circular`) của `features_no_magic_spacing_test.dart`
/// chỉ chạy trên `lib/features`. Phần còn lại của `lib/` (chủ yếu `core/widgets`) có vi phạm có sẵn nên chưa quét được thẳng.
/// Test này quét mọi tệp ngoài `lib/features` theo kiểu **bánh cóc** như Q101/Q104 ở prototype: mỗi tệp có TRẦN số vi phạm ghi ở [_existing];
/// vượt trần thì đỏ (thêm token thay vì thêm số cứng), ít hơn trần cũng đỏ (hạ trần), tệp không có trong danh sách phải sạch. Trần chỉ được giảm.
/// Danh sách này là việc dọn dần ở các PR riêng, không sửa hàng loạt ở đây. Màu và cỡ chữ đã được quét sạch cả `lib/` bởi `theme_test.dart`
/// và `features_no_magic_font_size_test.dart` (cỡ chữ `fontSize:` ở `core/widgets` đo được 0, `ts()` đã quét cả `core/widgets`).
const _reason = 'vi phạm có sẵn khi thêm bộ quét (Q107); chuyển sang AppTokens.* ở PR riêng rồi hạ trần';
const _existing = <String, int>{
  'core/router/app_shell.dart': 4,
  'core/widgets/app_error_block.dart': 1,
  'core/widgets/app_lock_gate.dart': 5,
  'core/widgets/app_widgets.dart': 13,
  'core/widgets/assign_task_sheet.dart': 18,
  'core/widgets/load_phase.dart': 2,
  'core/widgets/logout_sheet.dart': 29,
  'core/widgets/member_widgets.dart': 40,
  'core/widgets/role_sheet.dart': 21,
  'core/widgets/share_note_sheet.dart': 51,
  'core/widgets/sheet_parts.dart': 12,
  'core/widgets/skeleton.dart': 7,
  'core/widgets/state_block.dart': 5,
};

/// Tệp nguồn là nơi định nghĩa token nên được dùng số cứng.
const _tokenSources = ['core/theme/tokens.dart'];

Map<String, int> measure(Directory lib) {
  final out = <String, int>{};
  for (final f in lib.listSync(recursive: true).whereType<File>()) {
    final rel = f.path.substring(lib.path.length + 1);
    if (!rel.endsWith('.dart') || rel.startsWith('features/') || _tokenSources.contains(rel)) continue;
    final n = magicSpacing(f.readAsStringSync()).length;
    if (n > 0) out[rel] = n;
  }
  return out;
}

/// Các sai lệch giữa số đo và trần: (tệp, đo được, trần).
List<(String, int, int)> drift(Map<String, int> found, Map<String, int> ceiling) => [
      for (final k in {...found.keys, ...ceiling.keys})
        if ((found[k] ?? 0) != (ceiling[k] ?? 0)) (k, found[k] ?? 0, ceiling[k] ?? 0),
    ];

void main() {
  test('lý do ghi cho danh sách có sẵn và mọi trần là số dương', () {
    expect(_reason.length, greaterThanOrEqualTo(40));
    expect(_existing.values.every((v) => v > 0), isTrue);
  });

  test('bộ so: vượt trần, ít hơn trần và tệp mới đều bị báo', () {
    expect(drift({'a.dart': 2}, {'a.dart': 2}), isEmpty);
    expect(drift({'a.dart': 3}, {'a.dart': 2}), [('a.dart', 3, 2)], reason: 'vượt trần');
    expect(drift({'a.dart': 1}, {'a.dart': 2}), [('a.dart', 1, 2)], reason: 'ít hơn trần: phải hạ trần');
    expect(drift({'b.dart': 1}, const {}), [('b.dart', 1, 0)], reason: 'tệp mới ngoài danh sách phải sạch');
    expect(drift(const {}, {'c.dart': 4}), [('c.dart', 0, 4)], reason: 'ngoại lệ thừa: tệp đã sạch phải bị xóa khỏi danh sách');
  });

  test('ngoài lib/features: số vi phạm từng tệp đúng bằng trần (chỉ được giảm)', () {
    final d = drift(measure(Directory('lib')), _existing);
    expect(
      d,
      isEmpty,
      reason: 'khác trần (tệp, đo được, trần): $d. Vượt trần: dùng AppTokens.* thay số cứng. Ít hơn: hạ trần ở _existing (xóa tệp nếu về 0).',
    );
  });

  test('tổng trần hiện tại (không được tăng)', () {
    expect(_existing.values.fold<int>(0, (a, b) => a + b), 208);
  });
}

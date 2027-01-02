import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'features_no_hardcoded_strings_test.dart' show hardcodedStrings;

/// Q111 (WP-18): chỗ hở của bộ quét chuỗi cứng. Ba bộ quét có sẵn phủ `lib/features/**` + `lib/core/widgets/**`
/// (`features_no_hardcoded_strings_test.dart`) và `lib/data/**` + `lib/core/**` (`data_core_no_hardcoded_strings_test.dart`, Q61).
/// Còn hở: các tệp trực thuộc `lib/` (`bootstrap.dart`, `main*.dart`) và các tệp viết tay trong `lib/l10n/` (trình trợ giúp ghép chuỗi
/// từ ARB). Test này quét hai nhóm đó theo kiểu bánh cóc: tệp không có trong [_ceilings] phải sạch; tệp có trong danh sách có TRẦN số dòng
/// chứa chuỗi cứng kèm lý do, vượt trần thì đỏ, ít hơn trần cũng đỏ (hạ trần), nên trần chỉ giảm. Bỏ qua tệp sinh mã `app_localizations*.dart`
/// (nội dung chính là ARB đã biên dịch, nơi chữ Việt/Nhật được phép nằm).
const _ceilings = <String, (int, String)>{
  'l10n/error_l10n.dart': (3, 'biểu thức chính quy nhận ra thông báo lỗi cũ do tầng dữ liệu ném ra bằng tiếng Việt để dịch lại sang ngôn ngữ đang dùng; chuỗi nằm trong mẫu khớp, không hiện cho người dùng'),
};

bool isGenerated(String name) => RegExp(r'^l10n/app_localizations(_\w+)?\.dart$').hasMatch(name);

/// Tệp thuộc chỗ hở: trực thuộc `lib/` hoặc viết tay trong `lib/l10n/` (không đệ quy ra thư mục khác).
List<File> gapFiles(Directory lib) => [
      for (final f in lib.listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && _inGap(f.path.substring(lib.path.length + 1)) && !isGenerated(f.path.substring(lib.path.length + 1))) f,
    ];

bool _inGap(String rel) => !rel.contains('/') || (rel.startsWith('l10n/') && rel.indexOf('/') == rel.lastIndexOf('/'));

/// Sai lệch so với trần: (tệp, đo được, trần).
List<(String, int, int)> drift(Map<String, int> found, Map<String, int> ceiling) => [
      for (final k in {...found.keys, ...ceiling.keys})
        if ((found[k] ?? 0) != (ceiling[k] ?? 0)) (k, found[k] ?? 0, ceiling[k] ?? 0),
    ];

void main() {
  final lib = Directory('lib');

  test('chọn đúng tệp thuộc chỗ hở và bỏ tệp sinh mã', () {
    expect(_inGap('main.dart'), isTrue);
    expect(_inGap('bootstrap.dart'), isTrue);
    expect(_inGap('l10n/role_l10n.dart'), isTrue);
    expect(_inGap('core/widgets/a.dart'), isFalse, reason: 'đã có bộ quét riêng');
    expect(_inGap('features/x/y.dart'), isFalse);
    expect(isGenerated('l10n/app_localizations_vi.dart'), isTrue);
    expect(isGenerated('l10n/app_localizations.dart'), isTrue);
    expect(isGenerated('l10n/error_l10n.dart'), isFalse);
  });

  test('bộ so: vượt trần, ít hơn trần, tệp mới đều bị báo', () {
    expect(drift({'a': 1}, {'a': 1}), isEmpty);
    expect(drift({'a': 2}, {'a': 1}), [('a', 2, 1)]);
    expect(drift({'a': 0}, {'a': 1}), [('a', 0, 1)]);
    expect(drift({'b': 1}, const {}), [('b', 1, 0)]);
  });

  test('có tệp để kiểm (main*.dart, bootstrap.dart và trợ giúp l10n)', () {
    final names = [for (final f in gapFiles(lib)) f.path.substring('lib/'.length)];
    expect(names, containsAll(['main.dart', 'bootstrap.dart', 'l10n/role_l10n.dart', 'l10n/error_l10n.dart']));
    expect(names.any((n) => n.startsWith('l10n/app_localizations')), isFalse);
  });

  test('tệp trực thuộc lib/ và trợ giúp lib/l10n/: số dòng chuỗi cứng đúng bằng trần (chỉ được giảm)', () {
    final found = <String, int>{};
    for (final f in gapFiles(lib)) {
      final n = hardcodedStrings(f.readAsStringSync()).length;
      if (n > 0) found[f.path.substring('lib/'.length)] = n;
    }
    final d = drift(found, {for (final e in _ceilings.entries) e.key: e.value.$1});
    expect(d, isEmpty, reason: 'khác trần (tệp, đo được, trần): $d. Vượt trần: đưa chữ vào ARB. Ít hơn: hạ trần ở _ceilings (xóa tệp nếu về 0).');
  });

  test('mỗi ngoại lệ có lý do cụ thể và tệp còn tồn tại', () {
    for (final e in _ceilings.entries) {
      expect(e.value.$2.length, greaterThan(40), reason: '${e.key}: ghi lý do cụ thể');
      expect(File('lib/${e.key}').existsSync(), isTrue, reason: '${e.key} không còn: xóa khỏi danh sách');
    }
  });
}

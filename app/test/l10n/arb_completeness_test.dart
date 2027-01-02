import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> load(String lang) => jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, Object?>;

Iterable<String> keysOf(Map<String, Object?> m) => m.keys.where((k) => !k.startsWith('@'));

Set<String> params(String s) => {for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) m.group(1)!};

/// WP-18: mọi khóa phải có đủ vi/en/ja, không rỗng, cùng tham số.
void main() {
  final vi = load('vi'), en = load('en'), ja = load('ja');

  test('tiếng Việt là bản gốc và có khóa', () => expect(keysOf(vi), isNotEmpty));

  for (final lang in [('en', en), ('ja', ja)]) {
    test('${lang.$1}: đủ khóa so với tiếng Việt, không thừa', () {
      expect(keysOf(lang.$2).toSet(), keysOf(vi).toSet());
    });
  }

  for (final k in keysOf(vi)) {
    test('khóa $k: không rỗng ở cả ba ngôn ngữ và cùng tham số', () {
      for (final m in [vi, en, ja]) {
        expect((m[k] as String).trim(), isNotEmpty, reason: k);
      }
      expect(params(en[k] as String), params(vi[k] as String), reason: 'en lệch tham số ở $k');
      expect(params(ja[k] as String), params(vi[k] as String), reason: 'ja lệch tham số ở $k');
    });
  }

  test('khóa có tham số được khai báo trong @khóa của bản gốc', () {
    for (final k in keysOf(vi)) {
      final ps = params(vi[k] as String);
      if (ps.isEmpty) continue;
      final meta = vi['@$k'] as Map<String, Object?>?;
      final declared = ((meta?['placeholders'] as Map<String, Object?>?) ?? {}).keys.toSet();
      expect(declared, ps, reason: 'thiếu khai báo placeholders cho $k');
    }
  });

  test('bản en/ja thật sự được dịch: phần lớn khóa khác tiếng Việt', () {
    for (final m in [en, ja]) {
      final same = keysOf(vi).where((k) => m[k] == vi[k]).length;
      expect(same, lessThan(keysOf(vi).length ~/ 4), reason: 'quá nhiều khóa giữ nguyên tiếng Việt');
    }
  });
}

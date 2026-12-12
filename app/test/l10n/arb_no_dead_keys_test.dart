import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q69: mọi khóa ARB phải còn được dùng trong mã (ngoài mã sinh); khóa chỉ test dùng phải có trong tool/dead_code_allow.txt kèm lý do.
/// Bản đầy đủ (hàm, lớp, hằng) là `python3 tool/dead_code_scan.py --check`; test này giữ riêng phần ARB ngay trong bộ test Flutter.
void main() {
  test('không còn khóa ARB mồ côi', () {
    final keys = [for (final k in (jsonDecode(File('lib/l10n/app_vi.arb').readAsStringSync()) as Map<String, dynamic>).keys) if (!k.startsWith('@')) k];
    final allow = {
      for (final l in File('../tool/dead_code_allow.txt').readAsLinesSync())
        if (l.trim().isNotEmpty && !l.trim().startsWith('#')) l.split('#').first.trim(),
    };
    final src = StringBuffer();
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is File && f.path.endsWith('.dart') && !RegExp(r'app_localizations\w*\.dart$').hasMatch(f.path)) src.write(f.readAsStringSync());
    }
    final text = src.toString();
    final orphans = [
      for (final k in keys)
        if (!allow.contains(k) && !RegExp('\\b$k\\b').hasMatch(text)) k,
    ];
    expect(orphans, isEmpty, reason: 'khóa ARB không còn nơi dùng (xóa ở cả vi/en/ja hoặc ghi lý do vào tool/dead_code_allow.txt): $orphans');
  });

  test('ba ARB có cùng tập khóa (không khóa mồ côi riêng một ngôn ngữ)', () {
    Set<String> keys(String l) => (jsonDecode(File('lib/l10n/app_$l.arb').readAsStringSync()) as Map<String, dynamic>).keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys('en').difference(keys('vi')), isEmpty);
    expect(keys('ja').difference(keys('vi')), isEmpty);
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q176 câu hỏi 6: đăng xuất KHÔNG xóa DB của tài khoản trên máy (DB tách theo uid, không có mã xóa), nên chuỗi ở màn đăng xuất không được nói là xóa/mất.
void main() {
  const keys = ['logoutDoneText', 'logoutCleanText', 'logoutAck'];
  const banned = {
    'vi': ['xóa', 'mất'],
    'en': ['removed', 'erased', 'deleted', 'lost'],
    'ja': ['削除', '失われ'],
  };
  for (final lang in banned.keys) {
    test('app_$lang.arb: chuỗi đăng xuất không nói dữ liệu bị xóa hoặc mất', () {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      for (final k in keys) {
        final text = arb[k] as String;
        for (final w in banned[lang]!) {
          expect(text.toLowerCase().contains(w), isFalse, reason: '$k ($lang) chứa "$w": $text');
        }
      }
    });
  }

  test('không có mã nào xóa tệp DB khi đăng xuất (chuỗi phải khớp thực tế)', () {
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'))) {
      final s = f.readAsStringSync();
      if (s.contains('databaseFileNameFor') && (s.contains('.delete(') || s.contains('deleteSync('))) hits.add(f.path);
    }
    expect(hits, isEmpty);
  });
}

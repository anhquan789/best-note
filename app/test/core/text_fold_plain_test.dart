import 'package:best_note/core/utils/text_fold.dart';
import 'package:flutter_test/flutter_test.dart';

/// `foldPlain` là bản nhanh của `foldText`: chữ ra phải giống hệt.
void main() {
  test('foldPlain giống foldText với mọi ký tự BMP, từng ký tự và cả chuỗi dài', () {
    final all = StringBuffer();
    for (var u = 0; u <= 0xFFFF; u++) {
      final c = String.fromCharCode(u);
      if (foldPlain(c) != foldText(c).text) fail('khác nhau ở U+${u.toRadixString(16)}');
      if (u < 0xD800 || u > 0xDFFF) all.write(c);
    }
    expect(foldPlain('$all') == foldText('$all').text, isTrue);
  });

  test('chữ Việt dựng sẵn và dấu rời, toàn chiều, emoji, chữ Hán hiếm, nửa cặp thay thế', () {
    for (final s in ['', 'Đồng bộ', 'Đo\u0302\u0300ng bo\u0323\u0302', 'ＡＢＣ　１２３', '𠮷野家 😀 予算', 'a\uD842', '\uDFB7b', 'İstanbul']) {
      expect(foldPlain(s), foldText(s).text, reason: s);
    }
    expect(foldPlain('Đồng BỘ ＡＢ'), 'dong bo ab');
  });
}

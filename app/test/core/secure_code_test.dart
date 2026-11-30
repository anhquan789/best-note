import 'dart:math';

import 'package:best_note/core/utils/secure_code.dart';
import 'package:best_note/data/models/share_link.dart';
import 'package:flutter_test/flutter_test.dart';

final _base62 = RegExp(r'^[A-Za-z0-9]+$');

void main() {
  test('mã sinh ra dài đúng ${22} ký tự base62 (>= 128 bit: 22 ký tự x log2(62) ~ 131 bit)', () {
    expect(secureCodeLength, 22);
    final c = newSecureCode();
    expect(c.length, secureCodeLength);
    expect(_base62.hasMatch(c), isTrue);
    expect(secureCodeLength * (log(62) / ln2), greaterThanOrEqualTo(128));
  });

  test('10 000 mã không trùng nhau', () {
    final codes = {for (var i = 0; i < 10000; i++) newSecureCode()};
    expect(codes.length, 10000);
  });

  test('có seed thì tất định, khác seed thì khác nhau', () {
    expect(newSecureCode(random: Random(1)), newSecureCode(random: Random(1)));
    expect(newSecureCode(random: Random(1)), isNot(newSecureCode(random: Random(2))));
  });

  test('phân bố ký tự gần đều: đủ 62 ký tự xuất hiện và không ký tự nào lệch quá 25% so với kỳ vọng', () {
    final rnd = Random(42);
    final counts = <String, int>{};
    const n = 20000;
    for (var i = 0; i < n; i++) {
      for (final ch in newSecureCode(random: rnd).split('')) {
        counts[ch] = (counts[ch] ?? 0) + 1;
      }
    }
    expect(counts.length, 62);
    final expected = n * secureCodeLength / 62;
    for (final e in counts.entries) {
      expect(e.value, inInclusiveRange(expected * 0.75, expected * 1.25), reason: 'ký tự ${e.key}');
    }
  });

  group('ShareLink từ chối mã yếu', () {
    test('mã ngắn hơn 22 ký tự (như mẫu prototype 6 ký tự) bị từ chối', () {
      expect(() => ShareLink(code: 'k7Qx9a', isPublic: true), throwsA(isA<ArgumentError>()));
      expect(() => ShareLink(code: 'a' * 21, isPublic: false), throwsA(isA<ArgumentError>()));
    });

    test('mã rỗng hoặc có ký tự ngoài bảng chữ bị từ chối', () {
      expect(() => ShareLink(code: '', isPublic: false), throwsA(isA<ArgumentError>()));
      expect(() => ShareLink(code: '${'a' * 21} ', isPublic: false), throwsA(isA<ArgumentError>()));
      expect(() => ShareLink(code: '${'a' * 21}/', isPublic: false), throwsA(isA<ArgumentError>()));
      expect(() => ShareLink(code: '${'a' * 21}?', isPublic: false), throwsA(isA<ArgumentError>()));
    });

    test('mã hợp lệ: 22 ký tự base62, hoặc base64url (có - và _)', () {
      expect(ShareLink(code: 'a' * 22, isPublic: false).code.length, 22);
      expect(ShareLink(code: 'Ab3_-${'x' * 18}', isPublic: true).isPublic, isTrue);
      expect(ShareLink(code: newSecureCode(), isPublic: true).code.length, 22);
    });

    test('URL đầy đủ có cả mã; hiển thị rút gọn chỉ 4 ký tự đầu rồi …', () {
      final l = ShareLink(code: 'Zr83mW${'x' * 16}', isPublic: true);
      expect(l.url('teamnotes.example'), 'https://teamnotes.example/p/Zr83mW${'x' * 16}');
      expect(l.display('teamnotes.example'), 'teamnotes.example/p/');
      expect(l.shortCode, 'Zr83…');
    });
  });
}

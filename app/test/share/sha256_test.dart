import 'package:best_note/core/utils/sha256.dart';
import 'package:flutter_test/flutter_test.dart';

/// Vector kiểm thử chuẩn (FIPS 180-2) cho SHA-256 tự cài, vì liên kết chỉ lưu băm của token.
void main() {
  test('chuỗi rỗng', () => expect(sha256Hex(''), 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'));
  test('"abc"', () => expect(sha256Hex('abc'), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'));
  test('448 bit (nhiều khối do đệm)', () => expect(sha256Hex('abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq'), '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1'));
  test('một triệu chữ "a"', () => expect(sha256Hex('a' * 1000000), 'cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0'));
  test('55, 56, 63, 64 ký tự (mép đệm) đều ra 64 ký tự hex khác nhau', () {
    final hs = {for (final n in [55, 56, 63, 64, 65]) sha256Hex('x' * n)};
    expect(hs, hasLength(5));
    expect(hs.every((h) => RegExp(r'^[0-9a-f]{64}$').hasMatch(h)), isTrue);
  });
  test('UTF-8: "Họp" khác "Hop", ổn định giữa các lần gọi', () {
    expect(sha256Hex('Họp'), sha256Hex('Họp'));
    expect(sha256Hex('Họp'), isNot(sha256Hex('Hop')));
  });
}

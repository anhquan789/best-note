import 'dart:math';

/// Độ dài mã ngẫu nhiên: 22 ký tự base62 ≈ 131 bit (>= 128 bit, docs/ARCHITECTURE.md mục 7).
const secureCodeLength = 22;
const _alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

/// Mã ngẫu nhiên không đoán được: [secureCodeLength] ký tự base62 từ `Random.secure()`.
/// [random] chỉ để test cho kết quả tất định; ngoài test luôn dùng mặc định (nguồn mật mã của hệ điều hành).
/// `nextInt(62)` phân bố đều (không lệch modulo).
String newSecureCode({Random? random}) {
  final r = random ?? Random.secure();
  final b = StringBuffer();
  for (var i = 0; i < secureCodeLength; i++) {
    b.write(_alphabet[r.nextInt(_alphabet.length)]);
  }
  return b.toString();
}

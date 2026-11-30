import 'dart:math';

/// Khung khai báo (bước ĐỎ). Cài đặt thật ở bước XANH.
const secureCodeLength = 22;

/// Mã ngẫu nhiên không đoán được: [secureCodeLength] ký tự base62 (~131 bit) từ `Random.secure()`.
/// [random] chỉ để test cho kết quả tất định; luôn truyền `Random.secure()` ngoài test.
String newSecureCode({Random? random}) => throw UnimplementedError('newSecureCode');

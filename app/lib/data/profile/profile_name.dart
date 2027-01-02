import 'package:flutter/widgets.dart' show StringCharacters;

/// Tên hiển thị tối đa (ký tự hiển thị).
const profileNameMax = 40;

enum ProfileNameError { empty, tooLong }

/// Kiểm tên hiển thị: cắt khoảng trắng hai đầu; rỗng hoặc quá [profileNameMax] ký tự hiển thị thì báo lỗi.
ProfileNameError? validateProfileName(String raw) {
  final n = raw.trim().characters.length;
  if (n == 0) return ProfileNameError.empty;
  if (n > profileNameMax) return ProfileNameError.tooLong;
  return null;
}

/// Chữ cái đầu của tên (viết hoa); tên rỗng là "?".
String profileInitial(String name) {
  final t = name.trim();
  return t.isEmpty ? '?' : t.characters.first.toUpperCase();
}

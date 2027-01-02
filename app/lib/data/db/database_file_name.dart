/// Tên tệp SQLite theo người dùng. Phiên cục bộ ('local' hoặc rỗng) giữ tên cũ để không mất dữ liệu đang có.
///
/// Mọi ký tự ngoài `a-z0-9` mã hóa thành `_` + 4 chữ số hex (chữ hoa cũng vậy), nên: không thoát được khỏi thư mục dữ liệu,
/// hai uid khác nhau không bao giờ ra cùng một tên, và hệ tệp không phân biệt hoa thường cũng không làm trùng tên.
String databaseFileNameFor(String uid) {
  if (uid.isEmpty || uid == 'local') return 'best_note.sqlite';
  return 'best_note_${encodeUidForKey(uid)}.sqlite';
}

/// Mã tài khoản thành chuỗi an toàn để đặt vào tên tệp hoặc khóa lưu trữ: `a-z0-9` giữ nguyên, ký tự khác mã hóa `_xxxx` (hex 4 chữ số).
/// Hai mã khác nhau không bao giờ ra cùng chuỗi (kể cả chỉ khác hoa/thường); không chứa `/` hay `.`.
String encodeUidForKey(String uid) {
  final b = StringBuffer();
  for (final u in uid.codeUnits) {
    final isLower = u >= 0x61 && u <= 0x7a;
    final isDigit = u >= 0x30 && u <= 0x39;
    if (isLower || isDigit) {
      b.writeCharCode(u);
    } else {
      b.write('_${u.toRadixString(16).padLeft(4, '0')}');
    }
  }
  return b.toString();
}

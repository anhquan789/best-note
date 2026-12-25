import 'package:flutter/widgets.dart' show StringCharacters;

import '../db/database_file_name.dart' show encodeUidForKey;

/// Tên hiện cho người đã đăng nhập (Q204): tên ở hồ sơ, không có thì tên hiển thị của tài khoản, không có nữa thì phần trước `@` của email.
String accountDisplayName({required String profile, required String account, required String email}) {
  if (profile.trim().isNotEmpty) return profile.trim();
  if (account.trim().isNotEmpty) return account.trim();
  return email.split('@').first.trim();
}

/// Khóa lưu giờ đồng bộ thành công gần nhất, theo từng tài khoản.
String lastSyncedUidKey(String uid) => 'pref.lastSynced.${encodeUidForKey(uid)}';

/// Chữ cái đầu trên hình đại diện: trọn một ký tự người đọc thấy (không cắt đôi emoji ghép hay chữ có dấu).
String initialOf(String name) => name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();

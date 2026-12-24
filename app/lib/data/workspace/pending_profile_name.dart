import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_file_name.dart' show encodeUidForKey;

/// Dấu bền "tên chưa đẩy lên tài khoản", riêng từng tài khoản (khóa kèm mã tài khoản đã mã hóa) nên không bao giờ đẩy nhầm sang người khác.
/// Đăng xuất thì bỏ dấu.
class PendingProfileNames {
  const PendingProfileNames(this.prefs);
  final SharedPreferences? prefs;

  String _key(String uid) => 'pref.pendingProfileName.${encodeUidForKey(uid)}';

  String? read(String uid) => prefs?.getString(_key(uid));
  Future<void> write(String uid, String name) async => prefs?.setString(_key(uid), name);
  Future<void> clear(String uid) async => prefs?.remove(_key(uid));
}

/// Đẩy tên lên tài khoản và không gian chung, nhớ lại nếu chưa được. Các lượt đẩy chạy nối tiếp nên không đẩy trùng.
class ProfileNameSync {
  ProfileNameSync({required this.uid, required this.pending, required this.isCurrentUser, required this.push});
  final String uid;
  final PendingProfileNames pending;

  /// Tài khoản đang đăng nhập còn là [uid] không (đổi tài khoản giữa chừng thì thôi).
  final bool Function() isCurrentUser;
  final Future<void> Function(String name) push;

  Future<void> _last = Future.value();

  /// Người dùng vừa đổi tên: ghi dấu rồi đẩy. Lỗi được ném ra, dấu còn nguyên để đẩy lại.
  Future<void> publish(String name) async {
    await pending.write(uid, name);
    await _flush();
  }

  /// Đẩy lại nếu còn dấu (lúc mở app hay có mạng lại). Lỗi được nuốt.
  Future<void> resume() async {
    try {
      await _flush();
    } catch (_) {/* còn dấu: thử lại lần sau */}
  }

  Future<void> _flush() {
    Future<void> run() async {
      final name = pending.read(uid);
      if (name == null || !isCurrentUser()) return;
      await push(name);
      if (pending.read(uid) == name) await pending.clear(uid);
    }

    final next = _last.then((_) => run());
    _last = next.then((_) {}, onError: (Object _) {});
    return next;
  }
}

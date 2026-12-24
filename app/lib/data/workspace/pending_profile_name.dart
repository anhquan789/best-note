import 'package:shared_preferences/shared_preferences.dart';

/// Dấu bền "tên chưa đẩy" theo từng tài khoản (khung).
class PendingProfileNames {
  const PendingProfileNames(this.prefs);
  final SharedPreferences? prefs;

  String? read(String uid) => null;
  Future<void> write(String uid, String name) async {}
  Future<void> clear(String uid) async {}
}

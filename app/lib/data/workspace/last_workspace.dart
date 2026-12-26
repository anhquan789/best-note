import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/workspace_role.dart';

/// Không gian CHUNG đang mở lần cuối, theo từng tài khoản trên máy (Q267). Không gian cá nhân là mặc định nên không lưu.
/// [role] null khi chưa biết: nơi đọc phải coi là chỉ xem. [name] để còn báo được tên khi đã bị gỡ.
class LastWorkspace {
  const LastWorkspace({required this.id, this.role, this.name = ''});
  final String id, name;
  final WorkspaceRole? role;

  static String _key(String uid) => 'pref.workspace.last.${base64Url.encode(utf8.encode(uid))}';
  static String _roleKey(String uid) => 'pref.workspace.role.${base64Url.encode(utf8.encode(uid))}';

  static LastWorkspace? read(SharedPreferences? p, String uid) {
    final raw = p?.getStringList(_key(uid));
    if (raw == null || raw.length < 2) return null;
    return LastWorkspace(id: raw[0], name: raw[1], role: WorkspaceRole.values.asNameMap()[p!.getString(_roleKey(uid))]);
  }

  /// null = quên (đã về không gian cá nhân).
  static void write(SharedPreferences? p, String uid, LastWorkspace? w) {
    if (p == null) return;
    if (w == null) {
      p.remove(_key(uid));
      p.remove(_roleKey(uid));
      return;
    }
    p.setStringList(_key(uid), [w.id, w.name]);
    w.role == null ? p.remove(_roleKey(uid)) : p.setString(_roleKey(uid), w.role!.name);
  }
}

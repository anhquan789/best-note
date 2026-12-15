import 'package:shared_preferences/shared_preferences.dart';

/// Id của không gian cá nhân duy nhất ở phiên cục bộ.
const localWorkspaceId = 'local-ws';

class LocalWorkspaceInfo {
  const LocalWorkspaceInfo({required this.name, required this.colorIndex, required this.icon});
  final String name, icon;
  final int colorIndex;
}

/// Nơi lưu không gian cá nhân của phiên cục bộ (tên, màu, biểu tượng) vào `SharedPreferences`, để còn sau khi mở lại app.
/// Không có prefs (test cũ) thì không lưu gì.
class LocalWorkspaceStore {
  const LocalWorkspaceStore(this.prefs);
  final SharedPreferences? prefs;

  static const _name = 'pref.localWs.name', _color = 'pref.localWs.color', _icon = 'pref.localWs.icon';

  LocalWorkspaceInfo? load() {
    final p = prefs, name = p?.getString(_name);
    if (p == null || name == null) return null;
    return LocalWorkspaceInfo(name: name, colorIndex: p.getInt(_color) ?? 0, icon: p.getString(_icon) ?? 'folder');
  }

  Future<void> save({required String name, required int colorIndex, required String icon}) async {
    final p = prefs;
    if (p == null) return;
    await p.setString(_name, name);
    await p.setInt(_color, colorIndex);
    await p.setString(_icon, icon);
  }
}

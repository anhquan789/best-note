import 'dart:convert';

import 'gesture_prefs.dart';
import 'notes_prefs.dart';
import 'personalize_prefs.dart';
import 'reach.dart';
import 'setup_flow.dart';

/// Mỗi cài đặt chỉ có hiệu lực ở MỘT phạm vi.
enum SettingScope { device, account, workspace }

class SettingDef {
  const SettingDef(this.id, this.scope, this.defaultValue, {this.sensitive = false});
  final String id;
  final SettingScope scope;

  /// int, bool, String hoặc danh sách chuỗi. Kiểu của mặc định là kiểu duy nhất được lưu.
  final Object defaultValue;

  /// Giá trị là mã/định danh riêng tư: nhật ký cài đặt chỉ ghi tên và giờ, không ghi giá trị.
  final bool sensitive;
}

const defLanguage = SettingDef('language', SettingScope.account, 'vi');
const defDarkTheme = SettingDef('dark_theme', SettingScope.device, false);
const defTrashDays = SettingDef('trash_days', SettingScope.workspace, 30);
const defNavItems = SettingDef('nav_items', SettingScope.device, 3);
const defOfflineMonths = SettingDef('offline_months', SettingScope.device, 3);
const defOfflineWorkspaces = SettingDef(
  'offline_workspaces',
  SettingScope.device,
  <String>[],
);

/// Cài đặt không còn lựa chọn nào trên giao diện (Q255, Q256). Giữ trong [settingDefs] để giá trị và nhật ký đã lưu vẫn đọc được.
const retiredSettingDefs = [defOfflineMonths, defOfflineWorkspaces, defLookOneHand];

const settingDefs = [
  defLanguage,
  defDarkTheme,
  defTrashDays,
  defNavItems,
  defOfflineMonths,
  defOfflineWorkspaces,
  ...notesDefs,
  ...gestureDefs,
  ...personalizeDefs,
  defSetupDone,
  defSetupOffered,
  defWeekDragHintSeen,
  defNotesFabHintSeen,
  ...reachDefs,
];

String _key(SettingDef d, String? ws) {
  if (d.scope != SettingScope.workspace) return '${d.scope.name}:${d.id}';
  if (ws == null || ws.isEmpty) {
    throw ArgumentError('Cài đặt ${d.id} thuộc phạm vi không gian: cần workspaceId');
  }
  return 'w:$ws:${d.id}';
}

bool _sameType(Object def, Object v) => switch (def) {
  int _ => v is int,
  bool _ => v is bool,
  String _ => v is String,
  List _ => v is List && v.every((e) => e is String),
  _ => false,
};

Object _norm(Object v) => v is List ? List<String>.from(v) : v;
bool _eq(Object a, Object b) => jsonEncode(a) == jsonEncode(b);

/// Giá trị đã chỉnh, theo phạm vi. Cài đặt không gian được tách theo mã không gian (không rò giữa các không gian).
class ScopedValues {
  const ScopedValues([this.raw = const {}]);
  final Map<String, Object> raw;

  /// Giá trị hiện hành (mặc định nếu chưa chỉnh). Cài đặt phạm vi không gian cần [workspaceId].
  Object valueOf(SettingDef d, {String? workspaceId}) =>
      raw[_key(d, workspaceId)] ?? d.defaultValue;

  /// Ghi giá trị (không sửa đối tượng này). Sai kiểu hoặc thiếu [workspaceId] khi cần thì ném [ArgumentError].
  ScopedValues set(SettingDef d, Object value, {String? workspaceId}) {
    final k = _key(d, workspaceId);
    if (!_sameType(d.defaultValue, value)) {
      throw ArgumentError('Sai kiểu giá trị cho ${d.id}');
    }
    final next = {...raw};
    if (_eq(value, d.defaultValue)) {
      next.remove(k);
    } else {
      next[k] = _norm(value);
    }
    return ScopedValues(next);
  }

  /// Về mặc định cho một cài đặt.
  ScopedValues reset(SettingDef d, {String? workspaceId}) =>
      ScopedValues({...raw}..remove(_key(d, workspaceId)));

  /// Về mặc định cho cả phạm vi (phạm vi không gian chỉ cho [workspaceId] đó).
  ScopedValues resetScope(SettingScope s, {String? workspaceId}) {
    final next = {...raw};
    for (final d in settingDefs.where((d) => d.scope == s)) {
      if (s == SettingScope.workspace && workspaceId == null) continue;
      next.remove(_key(d, workspaceId));
    }
    return ScopedValues(next);
  }

  /// Các cài đặt đang khác mặc định trong ngữ cảnh này (máy, tài khoản, và không gian [workspaceId]).
  List<SettingDef> changed({String? workspaceId}) => [
    for (final d in settingDefs)
      if ((d.scope != SettingScope.workspace || workspaceId != null) &&
          !_eq(valueOf(d, workspaceId: workspaceId), d.defaultValue))
        d,
  ];

  Map<String, Object?> toJson() => {...raw};

  /// Đọc khoan dung: khóa lạ, sai kiểu, JSON hỏng đều bị bỏ (về mặc định).
  static ScopedValues tryParse(String? s) {
    if (s == null) return const ScopedValues();
    try {
      final j = jsonDecode(s);
      if (j is! Map) return const ScopedValues();
      final out = <String, Object>{};
      for (final e in j.entries) {
        final k = e.key;
        final v = e.value;
        if (k is! String || v == null) continue;
        for (final d in settingDefs) {
          final ok = d.scope == SettingScope.workspace
              ? (k.startsWith('w:') &&
                    k.endsWith(':${d.id}') &&
                    k.length > 4 + d.id.length)
              : k == '${d.scope.name}:${d.id}';
          if (ok && _sameType(d.defaultValue, v)) out[k] = _norm(v);
        }
      }
      return ScopedValues(out);
    } catch (_) {
      return const ScopedValues();
    }
  }
}

class Resolved {
  const Resolved(this.value, {required this.byWorkspace});
  final Object value;

  /// Quy tắc của không gian đang ghi đè lựa chọn của người dùng (phải có chú thích).
  final bool byWorkspace;
}

/// Giá trị hiệu lực: quy tắc của không gian [workspaceRule] (nếu có) thắng cài đặt cá nhân.
Resolved resolve(
  SettingDef d,
  ScopedValues v, {
  String? workspaceId,
  Object? workspaceRule,
}) => workspaceRule != null
    ? Resolved(workspaceRule, byWorkspace: true)
    : Resolved(v.valueOf(d, workspaceId: workspaceId), byWorkspace: false);

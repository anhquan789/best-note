import 'dart:convert';

import 'setting_scopes.dart';

/// SCR-SET-LOG: nhật ký thay đổi cài đặt. Chỉ ghi tên cài đặt, phạm vi, giờ và (khi an toàn) giá trị cũ/mới.
/// Cài đặt nhạy cảm (mã thư mục, danh sách không gian…) chỉ ghi tên và giờ ([redacted]); không bao giờ có nội dung ghi chú.
class SettingsLogEntry {
  const SettingsLogEntry({required this.settingId, required this.scope, required this.at, this.workspaceId, this.from, this.to, this.redacted = false});
  final String settingId;
  final SettingScope scope;
  final DateTime at;
  final String? workspaceId;
  final Object? from, to;
  final bool redacted;

  Map<String, Object?> toJson() => {
        'id': settingId,
        'scope': scope.name,
        'at': at.toUtc().toIso8601String(),
        if (workspaceId != null) 'ws': workspaceId,
        if (redacted) 'redacted': true else ...{'from': from, 'to': to},
      };
}

bool _redact(SettingDef d) => d.sensitive || d.defaultValue is List;

SettingDef? _defById(String id) => settingDefs.where((d) => d.id == id).firstOrNull;

SettingsLogEntry _entry(SettingDef d, ScopedValues a, ScopedValues b, DateTime at, String? ws) {
  final red = _redact(d);
  return SettingsLogEntry(
    settingId: d.id,
    scope: d.scope,
    at: at,
    workspaceId: ws,
    redacted: red,
    from: red ? null : a.valueOf(d, workspaceId: ws),
    to: red ? null : b.valueOf(d, workspaceId: ws),
  );
}

bool _same(Object a, Object b) => jsonEncode(a) == jsonEncode(b);

/// Các dòng nhật ký cho mọi cài đặt khác nhau giữa [before] và [after].
List<SettingsLogEntry> diffScoped(ScopedValues before, ScopedValues after, DateTime at) {
  final out = <SettingsLogEntry>[];
  final keys = {...before.raw.keys, ...after.raw.keys};
  for (final d in settingDefs) {
    if (d.scope != SettingScope.workspace) {
      if (!_same(before.valueOf(d), after.valueOf(d))) out.add(_entry(d, before, after, at, null));
      continue;
    }
    for (final k in keys) {
      if (!k.startsWith('w:') || !k.endsWith(':${d.id}') || k.length <= 4 + d.id.length) continue;
      final ws = k.substring(2, k.length - d.id.length - 1);
      if (!_same(before.valueOf(d, workspaceId: ws), after.valueOf(d, workspaceId: ws))) out.add(_entry(d, before, after, at, ws));
    }
  }
  return out;
}

/// Thêm [add] lên đầu (mới nhất trước) và giữ tối đa [max] dòng.
List<SettingsLogEntry> appendLog(List<SettingsLogEntry> log, List<SettingsLogEntry> add, {int max = 200}) {
  final all = [...add.reversed, ...log];
  all.sort((a, b) => b.at.compareTo(a.at));
  return all.length > max ? all.sublist(0, max) : all;
}

String encodeLog(List<SettingsLogEntry> log) => jsonEncode([for (final e in log) e.toJson()]);

/// Đọc khoan dung: JSON hỏng hoặc dòng sai bị bỏ.
List<SettingsLogEntry> decodeLog(String? raw) {
  if (raw == null) return const [];
  try {
    final j = jsonDecode(raw);
    if (j is! List) return const [];
    final out = <SettingsLogEntry>[];
    for (final m in j) {
      if (m is! Map) continue;
      final id = m['id'], scope = m['scope'], at = m['at'];
      final sc = SettingScope.values.where((s) => s.name == scope).firstOrNull;
      final when = at is String ? DateTime.tryParse(at) : null;
      if (id is! String || sc == null || when == null) continue;
      final red = m['redacted'] == true;
      out.add(SettingsLogEntry(settingId: id, scope: sc, at: when.toUtc(), workspaceId: m['ws'] is String ? m['ws'] as String : null, redacted: red, from: red ? null : m['from'], to: red ? null : m['to']));
    }
    return out;
  } catch (_) {
    return const [];
  }
}

/// Hoàn tác được khi giá trị cũ được ghi và cài đặt vẫn còn.
bool canRevert(SettingsLogEntry e) => !e.redacted && e.from != null && _defById(e.settingId) != null;

/// Đưa cài đặt của dòng này về giá trị cũ. Dòng che giá trị, cài đặt đã bị gỡ hoặc sai kiểu thì giữ nguyên.
ScopedValues revertEntry(ScopedValues v, SettingsLogEntry e) {
  final d = _defById(e.settingId);
  if (d == null || !canRevert(e)) return v;
  if (d.scope == SettingScope.workspace && (e.workspaceId == null || e.workspaceId!.isEmpty)) return v;
  try {
    return v.set(d, e.from!, workspaceId: e.workspaceId);
  } on ArgumentError {
    return v;
  }
}

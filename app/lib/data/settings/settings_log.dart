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

/// Tên cài đặt tiếng Việt để hiển thị. TODO(i18n): chuyển sang ARB.
String settingLabel(String id) => switch (id) {
      'language' => 'Ngôn ngữ',
      'dark_theme' => 'Giao diện tối',
      'trash_days' => 'Số ngày giữ thùng rác',
      'nav_items' => 'Số mục thanh điều hướng',
      'offline_months' => 'Số tháng lịch giữ sẵn',
      'offline_workspaces' => 'Không gian giữ sẵn',
      'notes_folder' => 'Thư mục mặc định cho ghi chú mới',
      'notes_font_scale' => 'Cỡ chữ trình soạn thảo',
      'notes_line_height' => 'Giãn dòng',
      'notes_auto_checklist' => 'Gõ [] thành checklist',
      'notes_spell' => 'Kiểm tra chính tả',
      'notes_open_last' => 'Mở lại ghi chú đang sửa dở',
      'gest_swipe_l' => 'Vuốt trái trên ghi chú',
      'gest_swipe_r' => 'Vuốt phải trên ghi chú',
      'gest_long' => 'Nhấn giữ một ghi chú',
      'gest_fab' => 'Nút + chạm một lần',
      'fb_haptics' => 'Rung phản hồi',
      'fb_sounds' => 'Âm thanh thao tác',
      'look_accent' => 'Màu nhấn',
      'look_density' => 'Mật độ',
      'look_radius' => 'Độ bo góc',
      'look_touch' => 'Vùng chạm tối thiểu',
      'look_hand' => 'Tay thuận',
      'look_reach' => 'Tầm với của ngón cái',
      'look_onehand' => 'Chế độ một tay',
      'setup_done' => 'Tùy chỉnh lần đầu',
      _ => id,
    };

/// Giá trị cài đặt dễ đọc cho nhật ký (bool → Bật/Tắt, mã → tên tiếng Việt). Giá trị lạ hiện nguyên văn.
String settingValueLabel(String id, Object? v) {
  if (v is bool) return v ? 'Bật' : 'Tắt';
  final s = '$v';
  return switch ((id, s)) {
    ('look_accent', '-1') => 'Mặc định',
    ('look_accent', _) when v is int => 'Màu ${v + 1}',
    ('look_density', 'compact') => 'Gọn',
    ('look_density', 'comfortable') => 'Vừa',
    ('look_density', 'spacious') => 'Thoáng',
    ('look_radius', 'sharp') => 'Vuông',
    ('look_radius', 'soft') => 'Mềm',
    ('look_radius', 'round') => 'Tròn',
    ('look_touch', _) => '${s}dp',
    ('look_reach', _) => '${s}dp',
    ('look_hand', 'R') => 'Tay phải',
    ('look_hand', 'L') => 'Tay trái',
    ('gest_swipe_l' || 'gest_swipe_r', 'trash') => 'Xóa',
    ('gest_swipe_l' || 'gest_swipe_r', 'pin') => 'Ghim / bỏ ghim',
    ('gest_swipe_l' || 'gest_swipe_r', 'move') => 'Chuyển thư mục',
    ('gest_swipe_l' || 'gest_swipe_r', 'none') => 'Giữ nguyên',
    ('gest_long', 'select') => 'Chọn nhiều',
    ('gest_long', 'menu') => 'Mở menu',
    ('gest_long', 'preview') => 'Xem nhanh',
    ('gest_fab', 'note') => 'Ghi chú mới',
    ('gest_fab', 'checklist') => 'Danh sách việc',
    ('gest_fab', 'event') => 'Sự kiện mới',
    ('gest_fab', 'quick') => 'Ghi nhanh',
    ('language', 'vi') => 'Tiếng Việt',
    ('language', 'en') => 'English',
    ('language', 'ja') => '日本語',
    ('notes_font_scale', _) => '$s%',
    ('trash_days', _) => '$s ngày',
    ('offline_months', _) => '$s tháng',
    _ => s,
  };
}

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart' show WorkspaceRolePermissions;

/// SCR-SET-SHORTCUTS: phím tắt iPad (bàn phím rời). Mọi phím tắt dùng ⌘; một số thêm ⇧.
enum ShortcutGroup { notes, calendar, editing, general }

class ShortcutDef {
  const ShortcutDef(this.id, this.key, this.group, {this.shift = false, this.needsEdit = false});
  final String id, key;
  final ShortcutGroup group;
  final bool shift, needsEdit;
}

const shortcutDefs = [
  ShortcutDef('new', 'n', ShortcutGroup.notes, needsEdit: true),
  ShortcutDef('quick', 'n', ShortcutGroup.notes, shift: true, needsEdit: true),
  ShortcutDef('search', 'f', ShortcutGroup.notes),
  ShortcutDef('today', 't', ShortcutGroup.calendar),
  ShortcutDef('prev', '←', ShortcutGroup.calendar),
  ShortcutDef('next', '→', ShortcutGroup.calendar),
  ShortcutDef('viewDay', '1', ShortcutGroup.calendar),
  ShortcutDef('viewWeek', '2', ShortcutGroup.calendar),
  ShortcutDef('viewMonth', '3', ShortcutGroup.calendar),
  ShortcutDef('newEvent', 'e', ShortcutGroup.calendar, shift: true, needsEdit: true),
  ShortcutDef('bold', 'b', ShortcutGroup.editing, needsEdit: true),
  ShortcutDef('italic', 'i', ShortcutGroup.editing, needsEdit: true),
  ShortcutDef('underline', 'u', ShortcutGroup.editing, needsEdit: true),
  ShortcutDef('undo', 'z', ShortcutGroup.editing, needsEdit: true),
  ShortcutDef('redo', 'z', ShortcutGroup.editing, shift: true, needsEdit: true),
  ShortcutDef('settings', ',', ShortcutGroup.general),
  ShortcutDef('back', '[', ShortcutGroup.general),
];

ShortcutDef? shortcutFor(String id) => shortcutDefs.where((d) => d.id == id).firstOrNull;

/// Nhãn như iPadOS: ⌘N, ⌘⇧N.
String shortcutLabel(ShortcutDef d) => '⌘${d.shift ? '⇧' : ''}${d.key.toUpperCase()}';

/// Phím tắt khớp tổ hợp đang nhấn; thiếu ⌘ hoặc thừa/thiếu ⇧ thì không khớp.
ShortcutDef? matchShortcut({required String key, required bool meta, required bool shift}) {
  if (!meta) return null;
  final k = key.toLowerCase();
  return shortcutDefs.where((d) => d.key == k && d.shift == shift).firstOrNull;
}

bool canRunShortcut(ShortcutDef d, WorkspaceRole role) => !d.needsEdit || role.canEdit;

List<({ShortcutGroup group, List<ShortcutDef> items})> shortcutGroups() => [
  for (final g in ShortcutGroup.values) (group: g, items: [for (final d in shortcutDefs) if (d.group == g) d]),
];

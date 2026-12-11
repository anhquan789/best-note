import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/settings/shortcuts.dart';
import '../models/workspace_role.dart';
import '../router/guards.dart' show sessionProvider;
import '../state/app_state.dart';

/// Phím tắt đã có hành động thật (SCR-SET-SHORTCUTS liệt kê cả bảng; các phím lịch/soạn thảo cần màn tương ứng đọc chúng nên chưa nằm ở đây).
const appShortcutIds = {'new', 'quick', 'search', 'settings', 'back'};

class AppShortcutIntent extends Intent {
  const AppShortcutIntent(this.id);
  final String id;
}

LogicalKeyboardKey _logical(String key) => switch (key) {
      ',' => LogicalKeyboardKey.comma,
      '[' => LogicalKeyboardKey.bracketLeft,
      '←' => LogicalKeyboardKey.arrowLeft,
      '→' => LogicalKeyboardKey.arrowRight,
      _ => LogicalKeyboardKey(key.toLowerCase().codeUnitAt(0)),
    };

/// Mỗi phím tắt chạy với ⌘ (iPad) hoặc Ctrl (bàn phím không có ⌘); thừa hay thiếu ⇧ thì không khớp.
Map<ShortcutActivator, Intent> _bindings() => {
      for (final id in appShortcutIds)
        for (final meta in [true, false])
          SingleActivator(_logical(shortcutFor(id)!.key), meta: meta, control: !meta, shift: shortcutFor(id)!.shift): AppShortcutIntent(id),
    };

/// Phím tắt bàn phím ngoài / iPad: đặt quanh toàn bộ ứng dụng (mọi tiêu điểm nằm dưới nó), tra trong bảng `shortcutFor`; chỉ chạy khi đã đăng nhập và chọn không gian.
/// Không chạy khi vai trò thiếu quyền ([canRunShortcut]) và không chạy khi đang gõ trong ô nhập (để ⌘ + chữ thuộc về ô nhập).
class AppShortcutsHost extends ConsumerWidget {
  const AppShortcutsHost({super.key, required this.router, required this.child});
  final GoRouter Function() router;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Shortcuts(
        shortcuts: _bindings(),
        child: Actions(
          actions: {AppShortcutIntent: _AppShortcutAction(() => ref.read(currentRoleProvider), () => ref.read(sessionProvider).workspaceChosen, router)},
          child: Focus(autofocus: true, child: child),
        ),
      );
}

class _AppShortcutAction extends Action<AppShortcutIntent> {
  _AppShortcutAction(this._role, this._ready, this._router);
  final WorkspaceRole Function() _role;
  final bool Function() _ready;
  final GoRouter Function() _router;

  static bool get _typing => FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() != null;

  @override
  bool isEnabled(AppShortcutIntent intent, [BuildContext? context]) {
    final d = shortcutFor(intent.id);
    return d != null && _ready() && canRunShortcut(d, _role()) && !_typing;
  }

  @override
  Object? invoke(AppShortcutIntent intent) {
    final r = _router();
    switch (intent.id) {
      case 'new':
        r.push('/notes/new');
      case 'quick':
        r.push('/notes/quick');
      case 'search':
        r.push('/notes/search');
      case 'settings':
        r.go('/settings');
      case 'back':
        if (r.canPop()) r.pop();
    }
    return null;
  }
}

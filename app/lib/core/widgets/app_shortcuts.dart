import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/settings/shortcuts.dart';
import '../models/workspace_role.dart';
import '../router/guards.dart' show sessionProvider;
import '../state/app_state.dart';

/// Phím tắt chạy ở cấp ứng dụng (mở màn khác).
const appShortcutIds = {'new', 'quick', 'search', 'settings', 'back'};

/// Phím tắt của màn Lịch: do chính màn Lịch đăng ký ([ScreenShortcuts]) và chỉ chạy khi màn đó đang hiện.
/// Phím soạn thảo (⌘B/I/U/Z) có trong bảng tra nhưng trình soạn thảo chưa có mô hình chữ đậm/nghiêng/gạch chân và hoàn tác nên chưa đăng ký.
const screenShortcutIds = {'today', 'prev', 'next', 'viewDay', 'viewWeek', 'viewMonth', 'newEvent'};

/// Một màn đăng ký các phím tắt của mình: [handlers] theo mã phím tắt, [active] cho biết màn có đang hiện không.
class ScreenShortcutEntry {
  ScreenShortcutEntry(this.handlers, this.active);
  Map<String, VoidCallback> handlers;
  final bool Function() active;
}

/// Sổ đăng ký phím tắt theo màn: mục đăng ký sau cùng đang hiện thắng.
class ScreenShortcutRegistry {
  final _entries = <ScreenShortcutEntry>[];

  void register(ScreenShortcutEntry e) => _entries.add(e);
  void unregister(ScreenShortcutEntry e) => _entries.remove(e);

  VoidCallback? find(String id) {
    for (final e in _entries.reversed) {
      final h = e.handlers[id];
      if (h != null && e.active()) return h;
    }
    return null;
  }
}

final screenShortcutsProvider = Provider<ScreenShortcutRegistry>((ref) => ScreenShortcutRegistry());

/// Bọc một màn để đăng ký phím tắt của nó. Chỉ chạy khi màn là route hiện tại và đang được hiển thị (không nằm ở tab khác).
class ScreenShortcuts extends ConsumerStatefulWidget {
  const ScreenShortcuts({super.key, required this.handlers, required this.child});
  final Map<String, VoidCallback> handlers;
  final Widget child;

  @override
  ConsumerState<ScreenShortcuts> createState() => _ScreenShortcutsState();
}

class _ScreenShortcutsState extends ConsumerState<ScreenShortcuts> {
  late final ScreenShortcutRegistry _registry = ref.read(screenShortcutsProvider);
  late final ScreenShortcutEntry _entry = ScreenShortcutEntry(widget.handlers, () => mounted && (ModalRoute.of(context)?.isCurrent ?? true) && TickerMode.valuesOf(context).enabled);

  @override
  void initState() {
    super.initState();
    _registry.register(_entry);
  }

  @override
  void didUpdateWidget(ScreenShortcuts old) {
    super.didUpdateWidget(old);
    _entry.handlers = widget.handlers;
  }

  @override
  void dispose() {
    _registry.unregister(_entry);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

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
      for (final id in {...appShortcutIds, ...screenShortcutIds})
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
          actions: {AppShortcutIntent: _AppShortcutAction(() => ref.read(currentRoleProvider), () => ref.read(sessionProvider).workspaceChosen, router, () => ref.read(screenShortcutsProvider))},
          child: Focus(autofocus: true, child: child),
        ),
      );
}

class _AppShortcutAction extends Action<AppShortcutIntent> {
  _AppShortcutAction(this._role, this._ready, this._router, this._screens);
  final ScreenShortcutRegistry Function() _screens;
  final WorkspaceRole Function() _role;
  final bool Function() _ready;
  final GoRouter Function() _router;

  static bool get _typing => FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() != null;

  @override
  bool isEnabled(AppShortcutIntent intent, [BuildContext? context]) {
    final d = shortcutFor(intent.id);
    if (d == null || !_ready() || !canRunShortcut(d, _role()) || _typing) return false;
    return appShortcutIds.contains(intent.id) || _screens().find(intent.id) != null;
  }

  @override
  Object? invoke(AppShortcutIntent intent) {
    if (screenShortcutIds.contains(intent.id)) {
      _screens().find(intent.id)?.call();
      return null;
    }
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

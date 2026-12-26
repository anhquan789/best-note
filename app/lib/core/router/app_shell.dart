import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/analytics_providers.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/layout_class.dart';
import '../../l10n/l10n.dart';
import '../theme/tokens.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_widgets.dart' show ts;
import '../../data/providers/entry_providers.dart';

/// Khung điều hướng theo prototype (`.navbar`): 3 hoặc 4 mục (cài đặt "Bố cục"), thanh ĐÁY khi cửa sổ hẹp (Compact) và thanh BÊN
/// khi rộng (Medium/Expanded, ví dụ máy bảng hay xoay ngang). Mỗi mục cao ≥ 56, "viên" 64×32 bo 16 đổi màu primary-soft khi chọn.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell, this.hideNav = false});

  final StatefulNavigationShell shell;

  /// Ẩn thanh điều hướng cho các màn toàn trang đẩy lên trên một tab.
  final bool hideNav;

  static String _label(BuildContext context, String id) {
    final l = context.l10n;
    return switch (id) {
      'notes' => l.navNotes,
      'calendar' => l.navCalendar,
      'notifications' => l.navNotifications,
      _ => l.navSettings,
    };
  }
  static const _icons = {
    'notes': 'notes',
    'calendar': 'calendar',
    'notifications': 'bell',
    'settings': 'settings',
  };
  static const _branch = {'notes': 0, 'calendar': 1, 'settings': 2};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final inbox = ref.watch(entryAvailableProvider(Entry.inbox));
    final ids = [for (final id in navItemIds(ref.watch(navItemCountProvider))) if (id != 'notifications' || inbox) id];
    final side = navAtSide(layoutClassFor(MediaQuery.sizeOf(context).width));
    final current = _branch.entries
        .firstWhere(
          (e) => e.value == shell.currentIndex,
          orElse: () => const MapEntry('notes', 0),
        )
        .key;

    Widget item(String id) => _NavItem(
      icon: _icons[id]!,
      label: _label(context, id),
      active: id == current,
      onTap: () {
        final branch = _branch[id];
        if (branch == null) {
          ref.read(analyticsSinkProvider).log('screen_view', {'screen': id});
          context.push('/notifications');
        } else {
          if (branch != shell.currentIndex) ref.read(analyticsSinkProvider).log('screen_view', {'screen': id});
          shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
        }
      },
    );

    if (side && !hideNav) {
      // Vết cắt màn hình (notch) nằm bên trái khi xoay ngang: nền thanh bên phủ cả vùng đó, mục nằm trong vùng an toàn.
      final inset = MediaQuery.paddingOf(context).left;
      return Scaffold(
        backgroundColor: t.bg,
        body: Row(
          children: [
            Container(
              width: AppTokens.navRail + inset,
              decoration: BoxDecoration(
                color: t.surface,
                border: Border(right: BorderSide(color: t.line)),
              ),
              child: SafeArea(
                right: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [for (final id in ids) item(id)],
                ),
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                child: shell,
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: shell,
      bottomNavigationBar: hideNav
          ? null
          : Container(
              decoration: BoxDecoration(
                color: t.surface,
                border: Border(top: BorderSide(color: t.line)),
              ),
              padding: EdgeInsets.fromLTRB(
                0,
                AppTokens.s1h,
                0,
                AppTokens.s1h + MediaQuery.paddingOf(context).bottom,
              ),
              child: Row(
                children: [for (final id in ids) Expanded(child: item(id))],
              ),
            ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  final String icon, label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          // Cao tối thiểu 56 và nở theo cỡ chữ (nhãn 12sp ở 200% cao hơn 24sp), không cố định để không tràn.
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: AppTokens.d64,
                height: AppTokens.s8,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? t.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTokens.rLg),
                ),
                child: AppIcon(icon, color: active ? t.primary : t.ink3),
              ),
              const SizedBox(height: AppTokens.sHalf),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(
                  active ? t.ink : t.ink3,
                  AppTokens.tXs,
                  w: FontWeight.w600,
                  h: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

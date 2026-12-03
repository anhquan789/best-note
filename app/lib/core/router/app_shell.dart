import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/tokens.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_widgets.dart' show ts;

/// Khung 3 tab đáy theo prototype (`.navbar`): nền surface, viền trên 1px,
/// mỗi mục cao 56, "viên" 64×32 bo 16 đổi màu primary-soft khi chọn.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, this.hideNav = false});

  final StatefulNavigationShell shell;

  /// Ẩn thanh tab đáy cho các màn toàn trang đẩy lên trên một tab.
  final bool hideNav;

  static const _items = [
    ('notes', 'Ghi chú'),
    ('calendar', 'Lịch'),
    ('settings', 'Cài đặt'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: shell,
      bottomNavigationBar: hideNav ? null : Container(
        decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
        padding: EdgeInsets.fromLTRB(0, 6, 0, 6 + MediaQuery.paddingOf(context).bottom),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: _NavItem(
                  icon: _items[i].$1,
                  label: _items[i].$2,
                  active: shell.currentIndex == i,
                  onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});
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
                width: 64,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: active ? t.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                child: AppIcon(icon, color: active ? t.primary : t.ink3),
              ),
              const SizedBox(height: 2),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(active ? t.ink : t.ink3, 12, w: FontWeight.w600, h: 1.45)),
            ],
          ),
        ),
      ),
    );
  }
}

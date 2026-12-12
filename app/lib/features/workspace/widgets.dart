import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';

/// Biểu tượng không gian làm việc (`.ws-tile`): ô bo góc, nền màu sự kiện, chữ cái đầu hoặc icon.
class WorkspaceTile extends StatelessWidget {
  const WorkspaceTile({super.key, required this.name, required this.colorIndex, this.icon = '', this.size = 48});
  final String name;
  final int colorIndex;
  final String icon;
  final double size;

  static String initial(String n) {
    final s = n.trim();
    return s.isEmpty ? '?' : String.fromCharCodes(s.runes.take(1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: palette[colorIndex % palette.length], borderRadius: BorderRadius.circular(size * .3)),
      child: icon.isEmpty
          ? Text(initial(name), style: ts(t.onColor, size * .42, w: FontWeight.w800, h: 1))
          : AppIcon(icon, size: size * .52, color: t.onColor),
    );
  }
}

/// Thanh tiêu đề (`.appbar`): nút icon ≥ 48 + tiêu đề.
class WsAppBar extends StatelessWidget {
  const WsAppBar({super.key, required this.title, required this.icon, required this.onBack});
  final String title, icon;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s4, AppTokens.s1),
      decoration: BoxDecoration(color: t.bg, border: Border(bottom: BorderSide(color: t.line))),
      child: Row(children: [
        Semantics(
          button: true,
          label: icon == 'x' ? context.l10n.wsfClose : context.l10n.wsfBack,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink))),
          ),
        ),
        const SizedBox(width: AppTokens.s1),
        Expanded(child: Text(title, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

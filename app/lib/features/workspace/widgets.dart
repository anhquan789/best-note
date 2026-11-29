import 'package:flutter/material.dart';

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

/// Khối rỗng có hình minh họa (`.empty`): dùng cho hết hạn, thu hồi, không tìm thấy, lỗi.
class StateBlock extends StatelessWidget {
  const StateBlock({super.key, required this.art, required this.title, required this.text, this.actions = const []});
  final Widget art;
  final String title, text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(children: [
        art,
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25)),
        const SizedBox(height: 8),
        Text(text, textAlign: TextAlign.center, style: ts(t.ink2, 16, h: 1.5)),
        const SizedBox(height: 24),
        for (final a in actions) ...[a, const SizedBox(height: 8)],
      ]),
    );
  }
}

/// Ô minh họa tròn góc có icon, màu soft/đậm theo tông.
class ToneArt extends StatelessWidget {
  const ToneArt({super.key, required this.icon, required this.tone, this.size = 104});
  final String icon;
  final NoteTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = switch (tone) {
      NoteTone.warn => (t.warnSoft, t.warn),
      NoteTone.danger => (t.dangerSoft, t.danger),
      NoteTone.ok => (t.successSoft, t.success),
      NoteTone.info => (t.infoSoft, t.info),
      NoteTone.neutral => (t.primarySoft, t.primary),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * .3)),
      child: AppIcon(icon, size: size * .32, color: fg),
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
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
      decoration: BoxDecoration(color: t.bg, border: Border(bottom: BorderSide(color: t.line))),
      child: Row(children: [
        Semantics(
          button: true,
          label: icon == 'x' ? 'Đóng' : 'Quay lại',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink))),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(child: Text(title, style: ts(t.ink, 17, w: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';

/// Khối rỗng có hình minh họa (`.empty`): dùng cho hết hạn, thu hồi, không tìm thấy, lỗi.
class StateBlock extends StatelessWidget {
  const StateBlock({super.key, required this.art, required this.title, required this.text, this.actions = const []});
  final Widget art;
  final String title, text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Chiếm hết bề ngang được cho (cao đúng bằng nội dung) để luôn nằm giữa, kể cả khi cột cha căn trái.
    return Align(
      heightFactor: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s6, horizontal: AppTokens.s4),
        child: Column(children: [
          art,
          const SizedBox(height: AppTokens.s4),
          Text(title, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text(text, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s6),
          for (final a in actions) ...[a, const SizedBox(height: AppTokens.s2)],
        ]),
      ),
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

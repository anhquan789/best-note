import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';

/// Khung màn con: thanh trên 56 (nút quay lại + tiêu đề), nội dung cuộn, thanh nút đáy.
class DeleteScaffold extends StatelessWidget {
  const DeleteScaffold({super.key, required this.title, required this.body, this.bottom});
  final String title;
  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: AppTokens.touchLg,
              child: Row(children: [
                Semantics(
                  button: true,
                  label: context.l10n.authAuthBack,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.canPop() ? context.pop() : context.go('/settings/profile'),
                    child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                  ),
                ),
                Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800))),
              ]),
            ),
            Expanded(child: body),
            if (bottom != null) BottomBar(child: bottom!),
          ],
        ),
      ),
    );
  }
}

/// Ô icon vuông bo 12 (`.di-ic`): nền soft + icon cùng tông.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.bg, required this.fg, this.size = 40, this.ring});
  final String icon;
  final Color bg, fg;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppTokens.rMd),
          border: ring == null ? null : Border.all(color: ring!, width: 2),
        ),
        child: AppIcon(icon, color: fg),
      );
}

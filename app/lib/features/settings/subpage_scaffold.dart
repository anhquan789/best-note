import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import 'settings_strings.dart';

/// Khung chung cho màn con của Cài đặt: thanh tiêu đề có nút quay lại + nội dung cuộn.
class SettingsSubpage extends StatelessWidget {
  const SettingsSubpage({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: AppTokens.touchLg,
            child: Row(children: [
              Semantics(
                button: true,
                label: SettingsStrings.back,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/settings'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))),
            ]),
          ),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s6), children: children)),
        ]),
      ),
    );
  }
}

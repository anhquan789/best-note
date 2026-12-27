import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart' show ts;

/// Thanh đầu của màn con: nút quay lại (vùng chạm đủ lớn, có tên cho trình đọc màn hình) và tiêu đề.
class SubpageBar extends StatelessWidget {
  const SubpageBar({super.key, required this.title, required this.backLabel, required this.onBack});
  final String title, backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
      child: Row(children: [
        Semantics(
          button: true,
          label: backLabel,
          excludeSemantics: true, onTap: onBack,
          child: GestureDetector(
            key: const Key('subpage-back'),
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
          ),
        ),
        Expanded(child: Semantics(header: true, child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
      ]),
    );
  }
}

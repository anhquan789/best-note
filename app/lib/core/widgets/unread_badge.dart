import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_widgets.dart';

/// Huy hiệu số chưa đọc (`.sw-badge` của prototype): 0 thì không dựng gì, quá 99 hiện "99+".
/// Huy hiệu không tự có nhãn Semantics: nút chứa nó khai số thật trong nhãn của mình (xem `unreadBadgeLabel`).
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});
  final int count;

  static String text(int n) => n <= 0 ? '' : (n > 99 ? '99+' : '$n');

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final t = context.tokens;
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: AppTokens.s5, minHeight: AppTokens.s5),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1h),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: t.danger, borderRadius: BorderRadius.circular(AppTokens.rPill)),
        child: Text(text(count), maxLines: 1, style: ts(t.onColor, AppTokens.tXs, w: FontWeight.w800, h: 1.1)),
      ),
    );
  }
}

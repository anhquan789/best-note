import 'package:flutter/material.dart';

import '../../../core/widgets/app_widgets.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../l10n/l10n.dart';

/// Gợi ý lần đầu trên lịch tuần: kéo trên lưới để tạo, giữ rồi kéo để dời. Đóng được, chỉ hiện một lần.
class WeekDragHintCard extends StatelessWidget {
  const WeekDragHintCard({super.key, required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        key: const Key('week-drag-hint'),
        margin: const EdgeInsets.fromLTRB(
          AppTokens.s4,
          0,
          AppTokens.s4,
          AppTokens.s2,
        ),
        padding: const EdgeInsetsDirectional.only(start: AppTokens.s4),
        decoration: BoxDecoration(
          color: t.surface2,
          borderRadius: BorderRadius.circular(AppTokens.rMd),
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: AppIcon.sm('drag', color: t.ink2)),
            const SizedBox(width: AppTokens.s2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTokens.s3),
                child: Text(
                  l.calWeekDragHint,
                  style: ts(t.ink2, AppTokens.tSm, h: 1.4),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: l.calWeekDragHintClose,
              excludeSemantics: true, onTap: onClose,
              child: InkResponse(
                key: const Key('week-drag-hint-close'),
                onTap: onClose,
                child: SizedBox(
                  width: AppTokens.touchMin,
                  height: AppTokens.touchMin,
                  child: Center(child: AppIcon.sm('x', color: t.ink3)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

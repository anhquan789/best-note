import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/calendar_labels.dart';
import '../../../core/widgets/app_widgets.dart';

/// Lưới giờ hạn của việc (06:00 đến 21:30, bước 30 phút).
class TimeSlots extends StatelessWidget {
  const TimeSlots({super.key, required this.current, required this.labels, required this.onPick, this.keyPrefix});
  final int? current;
  final CalendarLabels labels;
  final ValueChanged<int> onPick;
  final String? keyPrefix;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
      for (var m = 6 * 60; m <= 21 * 60 + 30; m += 30)
        Semantics(
          button: true,
          selected: current == m,
          label: labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60)),
          child: GestureDetector(
            key: keyPrefix == null ? null : Key('$keyPrefix-$m'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onPick(m),
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.d72),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: current == m ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: current == m ? Border.all(color: t.primary, width: 2) : null),
              child: Center(widthFactor: 1, child: Text(labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60)), style: ts(current == m ? t.primary : t.ink, AppTokens.tBody, w: FontWeight.w700))),
            ),
          ),
        ),
    ]);
  }
}

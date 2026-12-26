import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/calendar_labels.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../l10n/l10n.dart';

/// Lưới giờ hạn của việc (06:00 đến 21:30, bước 30 phút).
class TimeSlots extends StatelessWidget {
  const TimeSlots({super.key, required this.current, required this.labels, required this.onPick, required this.onOther, this.keyPrefix});
  final int? current;
  final CalendarLabels labels;
  final ValueChanged<int> onPick;

  /// Mở bảng chọn giờ đầy đủ (ngoài lưới, Q300).
  final VoidCallback onOther;
  final String? keyPrefix;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget chip({Key? key, required String text, required bool on, required VoidCallback onTap}) => Semantics(
          button: true,
          selected: on,
          label: text,
          excludeSemantics: true,
          onTap: onTap, // excludeSemantics bỏ luôn thao tác bấm của GestureDetector
          child: GestureDetector(
            key: key,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.d72),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: on ? Border.all(color: t.primary, width: 2) : null),
              child: Center(widthFactor: 1, child: Text(text, style: ts(on ? t.primary : t.ink, AppTokens.tBody, w: FontWeight.w700))),
            ),
          ),
        );
    String clock(int m) => labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60));
    final slots = [for (var m = 6 * 60; m <= 21 * 60 + 30; m += 30) m];
    // Giờ đang có không nằm trong lưới (giờ khuya, giờ lẻ) hiện thành một ô được chọn.
    final odd = current != null && !slots.contains(current) ? current : null;
    return Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
      if (odd != null) chip(text: clock(odd), on: true, onTap: () => onPick(odd)),
      for (final m in slots) chip(key: keyPrefix == null ? null : Key('$keyPrefix-$m'), text: clock(m), on: current == m, onTap: () => onPick(m)),
      chip(key: keyPrefix == null ? null : Key('$keyPrefix-other'), text: context.l10n.dayOtherTime, on: false, onTap: onOther),
    ]);
  }
}

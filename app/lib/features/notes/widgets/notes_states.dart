import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_widgets.dart';

/// Banner ngoại tuyến (`.banner.warn.offline-banner`) kèm nút "Chi tiết" cao ≥ 44.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onDetails});
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: 8),
        Expanded(child: Text('Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng', style: ts(t.warn, 14, w: FontWeight.w600, h: 1.4))),
        Semantics(
          button: true,
          label: 'Chi tiết',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetails,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Center(child: Text('Chi tiết', style: ts(t.warn, 14, w: FontWeight.w800)))),
            ),
          ),
        ),
      ]),
    );
  }
}

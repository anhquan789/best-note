import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import 'sheet_parts.dart';
import '../../l10n/l10n.dart';

/// SCR-SYNC-NEEDNET — báo "Cần mạng để [verb]" khi một thao tác không làm ngoại tuyến được. Thao tác CHƯA được thực hiện hay ghi nhận.
/// "Đã hiểu" đóng; "Thử lại" (khi có [onRetry]) đóng rồi chạy lại thao tác. Trả về true nếu người dùng chọn "Thử lại".
Future<bool> showNeedNetworkSheet(BuildContext context, {required String verb, VoidCallback? onRetry}) async {
  final retry = await showEventSheet<bool>(
    context,
    (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: AppTokens.touchLg, height: AppTokens.touchLg, decoration: BoxDecoration(color: t.warnSoft, shape: BoxShape.circle), child: Center(child: AppIcon('cloud_off', color: t.warn)))),
            const SizedBox(height: AppTokens.s3),
            Semantics(header: true, child: Text(context.l10n.connectivityNeedTitle(verb), key: const Key('neednet-title'), textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.connectivityNeedText, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(key: const Key('neednet-ok'), child: PillButton(label: context.l10n.connectivityUnderstood, onTap: () => Navigator.of(ctx).pop(false))),
            if (onRetry != null) ...[
              const SizedBox(height: AppTokens.s2),
              KeyedSubtree(key: const Key('neednet-retry'), child: PillButton(label: context.l10n.connectivityRetry, kind: BtnKind.tonal, leading: 'refresh', onTap: () => Navigator.of(ctx).pop(true))),
            ],
          ]),
        ),
      );
    },
  );
  if (retry == true) onRetry?.call();
  return retry == true;
}

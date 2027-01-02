import 'package:flutter/material.dart';

import '../../data/sync/connectivity_states.dart';
import '../theme/tokens.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import '../../l10n/l10n.dart';
import 'sync_text.dart';
import '../../data/providers/sync_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// SCR-SYNC-OFFLINE — biểu ngữ kết nối dùng chung cho mọi màn: "Ngoại tuyến — …" (cam) hoặc "Đã có mạng — đang cập nhật…" (xanh dương);
/// không hiện gì khi [kind] là [BannerKind.none]. [onDetails] (nếu có) thêm nút "Chi tiết" cao ≥ 44. [message] thay chữ mặc định của riêng màn đó.
class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key, required this.kind, this.onDetails, this.message, this.margin = const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2)});
  final BannerKind kind;
  final VoidCallback? onDetails;
  final String? message;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kind == BannerKind.none) return const SizedBox.shrink();
    final t = context.tokens;
    final offline = kind == BannerKind.offline;
    final bg = offline ? t.warnSoft : t.infoSoft, fg = offline ? t.warn : t.info;
    final text = message ?? (offline ? offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.connectivityOfflineBanner) : context.l10n.connectivityUpdatingBanner);
    return Semantics(
      container: true,
      liveRegion: true,
      label: text,
      child: Container(
        key: Key(offline ? 'connectivity-offline' : 'connectivity-updating'),
        margin: margin,
        padding: EdgeInsets.only(left: AppTokens.s4, right: onDetails == null ? AppTokens.s4 : 0, top: onDetails == null ? AppTokens.s3 : 0, bottom: onDetails == null ? AppTokens.s3 : 0),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
        child: Row(children: [
          AppIcon.sm(offline ? 'cloud_off' : 'cloud_sync', color: fg),
          const SizedBox(width: AppTokens.s2),
          Expanded(child: ExcludeSemantics(child: Text(text, style: ts(fg, AppTokens.tSm, w: FontWeight.w600, h: 1.4)))),
          if (onDetails != null)
            Semantics(
              button: true,
              label: context.l10n.connectivityDetails,
              child: GestureDetector(
                key: const Key('connectivity-details'),
                behavior: HitTestBehavior.opaque,
                onTap: onDetails,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touchMin, minWidth: AppTokens.touchMin),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3), child: Center(child: Text(context.l10n.connectivityDetails, style: ts(fg, AppTokens.tSm, w: FontWeight.w800)))),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

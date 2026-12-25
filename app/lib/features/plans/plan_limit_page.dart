import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/plans/plans.dart';
import '../../data/providers/plan_providers.dart';
import '../../data/sync/connectivity_states.dart';
import 'plan_widgets.dart';
import '../../l10n/l10n.dart';
import 'plans_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-PLAN-LIMIT — chạm giới hạn gói: nói rõ dữ liệu không mất (vẫn đọc, sửa, bình luận, xuất), chọn nâng cấp (Chủ sở hữu), dọn bớt, hoặc nhờ Chủ sở hữu.
/// [overflow] là số mục tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ: được giữ lại, không mất.
class PlanLimitPage extends ConsumerWidget {
  const PlanLimitPage({super.key, required this.kind, this.overflow = 0});
  final LimitKind kind;
  final int overflow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final snap = ref.watch(planProvider).asData?.value;
    final cleanupRoute = kind == LimitKind.members ? '/settings/members' : '/settings';

    Widget option(String key, String icon, String label, VoidCallback onTap, {bool primary = false}) =>
        Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: KeyedSubtree(key: Key(key), child: PillButton(label: label, leading: icon, kind: primary ? BtnKind.primary : BtnKind.tonal, onTap: onTap)));

    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(title: context.l10n.planLimitPageTitle, backLabel: context.l10n.planBack, fallbackRoute: '/settings/plan', children: [
        if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(key: Key('limit-offline'), kind: BannerKind.offline, message: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.planLimitOffline), margin: EdgeInsets.zero)),
        NoteBox(key: Key('plan-banner-g1'), tone: NoteTone.info, icon: 'info', text: context.l10n.planG1),
        const SizedBox(height: AppTokens.s3),
        Semantics(header: true, child: Text(context.l10n.planLimitTitle(kind), key: const Key('limit-title'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s3),
        if (overflow > 0) ...[NoteBox(key: const Key('limit-overflow'), tone: NoteTone.warn, icon: 'alert', text: context.l10n.planOverflow(overflow)), const SizedBox(height: AppTokens.s3)],
        if (snap != null && canSeeUsage(role)) LimitMeter(kind: kind, used: usedOf(snap.usage, kind), limit: limitOf(planLimits(snap.plan), kind)),
        Container(
          key: const Key('limit-data-safe'),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [AppIcon('check', color: t.success), const SizedBox(width: AppTokens.s2), Text(context.l10n.planYourData, style: ts(t.success, AppTokens.tSm, w: FontWeight.w800))]),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.planNoLoss, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            Text(context.l10n.planStillThere, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            Text(context.l10n.planStillWorks, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          ]),
        ),
        const SizedBox(height: AppTokens.s4),
        Text(context.l10n.planYouCan, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
        const SizedBox(height: AppTokens.s2),
        if (canManagePlan(role)) option('limit-upgrade', 'star', context.l10n.planUpgradeTeam, () => context.push('/settings/plan/upgrade'), primary: true),
        option('limit-cleanup', 'trash', context.l10n.planCleanup, () => context.push(cleanupRoute)),
        if (!canManagePlan(role)) ...[
          Text(context.l10n.planAskOwner, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          const SizedBox(height: AppTokens.s2),
          option('limit-copy', 'copy', context.l10n.planCopyMessage, () async {
            await Clipboard.setData(ClipboardData(text: context.l10n.planOwnerMessage));
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.planCopied)));
          }),
          NoteBox(key: Key('limit-owner-only'), icon: 'lock', text: context.l10n.planLimitOwnerOnly),
        ],
      ]),
    );
  }
}

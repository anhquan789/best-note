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
import 'plan_strings.dart';
import 'plan_widgets.dart';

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
      body: SubpageScaffold(title: 'Chạm giới hạn gói', backLabel: PlanStrings.back, fallbackRoute: '/settings/plan', children: [
        if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(key: Key('limit-offline'), kind: BannerKind.offline, message: PlanStrings.limitOffline, margin: EdgeInsets.zero)),
        const NoteBox(key: Key('plan-banner-g1'), tone: NoteTone.info, icon: 'info', text: PlanStrings.g1),
        const SizedBox(height: AppTokens.s3),
        Semantics(header: true, child: Text(PlanStrings.limitTitle(kind), key: const Key('limit-title'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s3),
        if (overflow > 0) ...[NoteBox(key: const Key('limit-overflow'), tone: NoteTone.warn, icon: 'alert', text: PlanStrings.overflow(overflow)), const SizedBox(height: AppTokens.s3)],
        if (snap != null && canSeeUsage(role)) LimitMeter(kind: kind, used: usedOf(snap.usage, kind), limit: limitOf(planLimits(snap.plan), kind)),
        Container(
          key: const Key('limit-data-safe'),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [AppIcon('check', color: t.success), const SizedBox(width: AppTokens.s2), Text(PlanStrings.yourData, style: ts(t.success, AppTokens.tSm, w: FontWeight.w800))]),
            const SizedBox(height: AppTokens.s2),
            Text(PlanStrings.noLoss, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            Text(PlanStrings.stillThere, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            Text(PlanStrings.stillWorks, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          ]),
        ),
        const SizedBox(height: AppTokens.s4),
        Text(PlanStrings.youCan, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
        const SizedBox(height: AppTokens.s2),
        if (canManagePlan(role)) option('limit-upgrade', 'star', PlanStrings.upgradeTeam, () => context.push('/settings/plan/upgrade'), primary: true),
        option('limit-cleanup', 'trash', PlanStrings.cleanup, () => context.push(cleanupRoute)),
        if (!canManagePlan(role)) ...[
          Text(PlanStrings.askOwner, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          const SizedBox(height: AppTokens.s2),
          option('limit-copy', 'copy', PlanStrings.copyMessage, () async {
            await Clipboard.setData(const ClipboardData(text: PlanStrings.ownerMessage));
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(PlanStrings.copied)));
          }),
          const NoteBox(key: Key('limit-owner-only'), icon: 'lock', text: PlanStrings.limitOwnerOnly),
        ],
      ]),
    );
  }
}

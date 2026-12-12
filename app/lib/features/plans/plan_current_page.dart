import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/plans/plans.dart';
import '../../data/providers/plan_providers.dart';
import '../../data/providers/reminder_providers.dart' show releaseModeProvider;
import '../../data/repositories/plan_gateway.dart';
import '../../data/sync/connectivity_states.dart';
import 'plan_widgets.dart';
import '../../l10n/l10n.dart';
import 'plans_l10n.dart';

/// SCR-PLAN-CURRENT — gói hiện tại và giới hạn: tên gói, ba thanh giới hạn (thành viên, không gian, dung lượng) cho Chủ sở hữu/Quản trị viên,
/// báo khi vượt giới hạn do hạ gói (dữ liệu vẫn nguyên, chỉ chặn thêm mới). Số liệu là minh họa nên luôn ghi "Chờ G1"; không có giá.
class PlanCurrentPage extends ConsumerWidget {
  const PlanCurrentPage({super.key});

  void _toast(BuildContext c, String m) => ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final plan = ref.watch(planProvider);
    final snap = plan.asData?.value;

    Widget row(String id, String icon, String title, {VoidCallback? onTap}) => Semantics(
          button: true,
          label: title,
          excludeSemantics: true,
          child: GestureDetector(
            key: Key(id),
            behavior: HitTestBehavior.opaque,
            onTap: onTap ?? () => _toast(context, context.l10n.planSoon),
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
              margin: const EdgeInsets.only(bottom: AppTokens.s2),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
              child: Row(children: [AppIcon(icon, color: t.ink2), const SizedBox(width: AppTokens.s3), Expanded(child: Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))), AppIcon.sm('chevron_r', color: t.ink3)]),
            ),
          ),
        );

    final List<Widget> body;
    if (plan.isLoading && snap == null) {
      body = [Semantics(label: context.l10n.planCurrentTitle, container: true, child: const Padding(padding: EdgeInsets.all(AppTokens.s6), child: Center(child: CircularProgressIndicator())))];
    } else if (snap == null) {
      final unavailable = plan.error is PlanException && (plan.error! as PlanException).error == PlanError.unavailable;
      body = [
        if (unavailable)
          StateBlock(key: Key('plan-unavailable'), art: ToneArt(icon: 'cloud_off', tone: NoteTone.warn), title: context.l10n.planUnavailableTitle, text: context.l10n.planUnavailableText)
        else
          StateBlock(
            key: const Key('plan-error'),
            art: const ToneArt(icon: 'cloud_off', tone: NoteTone.warn),
            title: context.l10n.planErrorTitle,
            text: context.l10n.planErrorText,
            actions: [KeyedSubtree(key: const Key('plan-retry'), child: PillButton(label: context.l10n.planRetry, expand: false, onTap: () => ref.invalidate(planProvider)))],
          ),
      ];
    } else {
      final limits = planLimits(snap.plan);
      final showUsage = canSeeUsage(role);
      final over = overLimitKinds(snap.usage, limits);
      body = [
        if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(key: Key('plan-offline'), kind: BannerKind.offline, message: context.l10n.planOffline, margin: EdgeInsets.zero)),
        NoteBox(key: Key('plan-banner-g1'), tone: NoteTone.info, icon: 'info', text: context.l10n.planG1),
        const SizedBox(height: AppTokens.s3),
        if (over.isNotEmpty && showUsage) ...[NoteBox(key: Key('plan-over-banner'), tone: NoteTone.warn, icon: 'alert', text: context.l10n.planOverBanner), const SizedBox(height: AppTokens.s3)],
        Container(
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.planCurrentPlan.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
            const SizedBox(height: AppTokens.s1),
            Text(context.l10n.planName(snap.plan), key: const Key('plan-name'), style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.15)),
          ]),
        ),
        const SizedBox(height: AppTokens.s4),
        if (showUsage) ...[
          Semantics(header: true, child: Text(context.l10n.planPlanLimits, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800))),
          const SizedBox(height: AppTokens.s2),
          for (final k in LimitKind.values) LimitMeter(kind: k, used: usedOf(snap.usage, k), limit: limitOf(limits, k)),
          Text('${context.l10n.planHistory}: ${context.l10n.planHistoryText(limits.historyDays)}', style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s4),
          if (!ref.watch(releaseModeProvider))
            Container(
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(context.l10n.planTryInvite, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), Text(context.l10n.planTryInviteHint, style: ts(t.ink3, AppTokens.tXs, h: 1.4))])),
                const SizedBox(width: AppTokens.s2),
                KeyedSubtree(
                  key: const Key('plan-try-invite'),
                  child: PillButton(
                    label: context.l10n.planInviteMore,
                    expand: false,
                    small: true,
                    onTap: () => actionAllowed(PlanAction.inviteMember, snap.usage, limits) ? _toast(context, context.l10n.planRoomLeft) : context.push('/settings/plan/limit?kind=members'),
                  ),
                ),
              ]),
            ),
        ] else
          NoteBox(key: Key('plan-no-usage'), icon: 'lock', text: context.l10n.planNoUsage),
        const SizedBox(height: AppTokens.s4),
        if (showUsage && !canManagePlan(role)) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('plan-owner-only'), icon: 'info', text: context.l10n.planOwnerOnly)),
        if (canManagePlan(role) && snap.plan == PlanId.free)
          Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: KeyedSubtree(key: const Key('plan-upgrade'), child: PillButton(label: context.l10n.planUpgrade, leading: 'star', onTap: () => context.push('/settings/plan/upgrade')))),
        if (canManagePlan(role)) row('plan-manage', 'settings', context.l10n.planManage),
        row('plan-restore', 'refresh', context.l10n.planRestore),
      ];
    }
    return Scaffold(backgroundColor: t.bg, body: SubpageScaffold(title: context.l10n.planCurrentTitle, backLabel: context.l10n.planBack, children: body));
  }
}

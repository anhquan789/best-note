import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/plans/plans.dart';
import '../../data/providers/plan_providers.dart';
import '../../data/repositories/plan_gateway.dart';
import '../../data/sync/connectivity_states.dart';
import 'plan_strings.dart';
import 'plan_widgets.dart';

/// SCR-PLAN-UPGRADE — so sánh gói và chọn gói. Chỉ Chủ sở hữu chọn được; cần mạng; chưa có thanh toán (release) thì báo chưa khả dụng.
/// Không có giá (chưa chốt, chờ G1); đọc, xuất và khôi phục luôn miễn phí.
class PlanUpgradePage extends ConsumerStatefulWidget {
  const PlanUpgradePage({super.key});

  @override
  ConsumerState<PlanUpgradePage> createState() => _PlanUpgradePageState();
}

class _PlanUpgradePageState extends ConsumerState<PlanUpgradePage> {
  var _busy = false;

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _choose() async {
    setState(() => _busy = true);
    try {
      await ref.read(planProvider.notifier).change(PlanId.team);
      if (mounted) _toast(PlanStrings.switched);
    } on PlanException catch (e) {
      if (mounted) {
        _toast(switch (e.error) {
          PlanError.needsNetwork => PlanStrings.upgradeOffline,
          PlanError.forbidden => PlanStrings.upgradeOwnerOnly,
          PlanError.unavailable => PlanStrings.upgradeUnavailable,
          PlanError.failed => PlanStrings.errorText,
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _card(BuildContext context, PlanId id, {required bool current, required bool recommended}) {
    final t = context.tokens;
    final l = planLimits(id);
    final key = id.name;
    return Container(
      key: Key('compare-$key'),
      margin: const EdgeInsets.only(bottom: AppTokens.s3),
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: recommended ? t.primary : t.line, width: recommended ? AppTokens.strokeStrong : AppTokens.stroke)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(PlanStrings.planName(id), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
          if (recommended && !current) Text(PlanStrings.recommended, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700)),
          if (current) Text(PlanStrings.currentPlan, key: Key('current-$key'), style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700)),
        ]),
        const SizedBox(height: AppTokens.s2),
        for (final line in [
          '${l.workspaces} ${PlanStrings.workspaces.toLowerCase()}',
          '${l.members} ${PlanStrings.members.toLowerCase()}',
          '${formatGb(l.storageBytes)} GB ${PlanStrings.storage.toLowerCase()}',
          '${PlanStrings.history}: ${PlanStrings.historyDays(l.historyDays)}',
        ])
          Padding(padding: const EdgeInsets.only(bottom: AppTokens.s1), child: Text(line, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
        if (id == PlanId.team) Text(PlanStrings.priceTbd, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final plan = ref.watch(planProvider);
    final snap = plan.asData?.value;
    final unavailable = plan.hasError && plan.error is PlanException && (plan.error! as PlanException).error == PlanError.unavailable;
    final List<Widget> body;
    if (!canManagePlan(role)) {
      body = [
        const NoteBox(key: Key('upgrade-owner-only'), icon: 'lock', text: PlanStrings.upgradeOwnerOnly),
        const SizedBox(height: AppTokens.s3),
        KeyedSubtree(key: const Key('upgrade-back'), child: PillButton(label: PlanStrings.backToSettings, kind: BtnKind.tonal, onTap: () => context.go('/settings'))),
      ];
    } else if (unavailable) {
      body = [const NoteBox(key: Key('upgrade-unavailable'), tone: NoteTone.warn, icon: 'cloud_off', text: PlanStrings.upgradeUnavailable)];
    } else {
      final current = snap?.plan ?? PlanId.free;
      body = [
        if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(key: Key('upgrade-offline'), kind: BannerKind.offline, message: PlanStrings.upgradeOffline, margin: EdgeInsets.zero)),
        const NoteBox(key: Key('plan-banner-g1'), tone: NoteTone.info, icon: 'info', text: PlanStrings.g1),
        const SizedBox(height: AppTokens.s3),
        Text(PlanStrings.upgradeIntro, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s3),
        Semantics(header: true, child: Text(PlanStrings.compare, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800))),
        const SizedBox(height: AppTokens.s2),
        _card(context, PlanId.free, current: current == PlanId.free, recommended: false),
        _card(context, PlanId.team, current: current == PlanId.team, recommended: true),
        Text(PlanStrings.alwaysFree, style: ts(t.success, AppTokens.tSm, w: FontWeight.w700, h: 1.4)),
        const SizedBox(height: AppTokens.s3),
        if (current != PlanId.team) KeyedSubtree(key: const Key('choose-team'), child: PillButton(label: PlanStrings.chooseTeam, onTap: offline || _busy || snap == null ? null : _choose)),
      ];
    }
    return Scaffold(backgroundColor: t.bg, body: SubpageScaffold(title: PlanStrings.upgradeTitle, backLabel: PlanStrings.back, fallbackRoute: '/settings/plan', children: body));
  }
}

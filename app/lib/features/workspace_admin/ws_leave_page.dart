import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/late_toast.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/repositories/workspace_admin_repository.dart';
import '../../data/workspace/danger_policy.dart';
import 'ws_danger_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/admin_l10n.dart';
import '../../l10n/flows_l10n.dart';

/// SCR-WS-LEAVE (Gói WP-13) — rời không gian. Chủ sở hữu phải chuyển quyền trước (hoặc xóa nếu là người duy nhất). Cần mạng.
class WsLeavePage extends ConsumerStatefulWidget {
  const WsLeavePage({super.key});

  @override
  ConsumerState<WsLeavePage> createState() => _WsLeavePageState();
}

class _WsLeavePageState extends ConsumerState<WsLeavePage> {
  bool _wipe = true, _understood = false, _busy = false;
  WorkspaceAdminError? _error;

  Future<void> _leave() async {
    if (_busy) return;
    final gone = LateToast(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: _wipe);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      context.go('/notes');
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.wsDangerLeft)));
    } on WorkspaceAdminException catch (e) {
      if (!mounted) return gone.show(gone.l10n.wsAdminErrorText(e.error));
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _switch(String id, String title, String? sub, bool v, ValueChanged<bool> on) {
    final t = context.tokens;
    return InkWell(
      onTap: () => on(!v),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
              if (sub != null) Text(sub, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            ]),
          ),
          Switch(key: Key('$id-switch'), value: v, onChanged: on, activeTrackColor: t.primary, activeThumbColor: t.primaryInk, inactiveTrackColor: t.surface3, inactiveThumbColor: t.ink3),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final meId = ref.watch(meIdProvider);
    final w = ref.watch(currentWorkspaceProvider);
    final members = ref.watch(membersProvider);
    final list = members.asData?.value ?? const <Member>[];
    final block = members.hasValue ? leaveBlockFor(list, meId) : LeaveBlock.none;
    final Widget body;
    if (!members.hasValue) {
      body = const SizedBox.shrink();
    } else if (block == LeaveBlock.notMember) {
      body = DangerNote(noteKey: 'danger-forbidden', text: context.l10n.wsDangerNotMember);
    } else if (block == LeaveBlock.ownerMustTransfer || block == LeaveBlock.onlyMember) {
      body = KeyedSubtree(
        key: const Key('leave-blocked'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          DangerNote(noteKey: 'leave-blocked-note', text: block == LeaveBlock.onlyMember ? context.l10n.wsDangerBlockedOnly : context.l10n.wsDangerBlockedTitle),
          if (block == LeaveBlock.ownerMustTransfer) ...[
            DangerCard(children: [
              DangerPoint(context.l10n.wsDangerBlockedTransfer, text: context.l10n.wsDangerBlockedTransferSub, icon: 'crown'),
              const SizedBox(height: AppTokens.s2),
              KeyedSubtree(key: const Key('leave-go-transfer'), child: PillButton(label: context.l10n.wsDangerTransferCta, leading: 'crown', onTap: () => context.push('/settings/workspace/transfer'))),
            ]),
            const SizedBox(height: AppTokens.s3),
          ],
          DangerCard(children: [
            DangerPoint(context.l10n.wsDangerBlockedDelete, text: context.l10n.wsDangerBlockedDeleteSub, icon: 'trash'),
            const SizedBox(height: AppTokens.s2),
            KeyedSubtree(key: const Key('leave-go-delete'), child: PillButton(label: context.l10n.wsDangerDeleteForever, kind: BtnKind.dangerSoft, leading: 'trash', onTap: () => context.push('/settings/workspace/delete'))),
          ]),
        ]),
      );
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (offline) DangerNote(noteKey: 'danger-offline', text: context.l10n.wsDangerOffline, icon: 'cloud_off'),
        if (_error != null) DangerNote(noteKey: 'danger-error', text: context.l10n.wsAdminErrorText(_error!), tone: NoteTone.danger),
        Semantics(header: true, child: Text(context.l10n.wsDangerLeaveHead(w?.name ?? ''), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s4),
        Semantics(header: true, child: Text(context.l10n.wsDangerWhenLeave, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
        const SizedBox(height: AppTokens.s2),
        DangerCard(children: [for (final e in context.l10n.wsDangerLeaveEffects) DangerPoint(e.$1, text: e.$2)]),
        const SizedBox(height: AppTokens.s3),
        DangerCard(children: [
          _switch('leave-wipe', context.l10n.wsDangerWipeLocal, context.l10n.wsDangerWipeLocalSub, _wipe, (v) => setState(() => _wipe = v)),
          _switch('leave-understand', context.l10n.wsDangerUnderstand, null, _understood, (v) => setState(() => _understood = v)),
        ]),
        const SizedBox(height: AppTokens.s4),
        KeyedSubtree(key: const Key('leave-confirm'), child: PillButton(label: context.l10n.wsDangerLeave, kind: BtnKind.danger, leading: 'logout', onTap: _understood && !offline && !_busy ? _leave : null)),
        const SizedBox(height: AppTokens.s2),
        KeyedSubtree(key: const Key('leave-stay'), child: PillButton(label: context.l10n.wsDangerStay, kind: BtnKind.tonal, onTap: () => context.go('/settings/workspace'))),
      ]);
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(title: context.l10n.wsDangerLeaveTitle, backLabel: context.l10n.wsDangerBack, fallbackRoute: '/settings/workspace', children: [body]),
    );
  }
}

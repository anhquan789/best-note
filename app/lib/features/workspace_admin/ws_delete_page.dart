import '../../core/widgets/late_toast.dart';
import '../../l10n/note_text_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/reauth_sheet.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/repositories/workspace_admin_repository.dart';
import '../../data/rules/workspace_rules.dart';
import '../../data/workspace/danger_policy.dart';
import '../../data/workspace/workspace_policy.dart';
import 'ws_danger_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/admin_l10n.dart';
import '../../l10n/flows_l10n.dart';

/// SCR-WS-DELETE (Gói WP-13) — xóa không gian: chỉ Chủ sở hữu, phải gõ lại đúng tên, cần mạng, còn hoàn tác trong 7 ngày.
class WsDeletePage extends ConsumerStatefulWidget {
  const WsDeletePage({super.key});

  @override
  ConsumerState<WsDeletePage> createState() => _WsDeletePageState();
}

class _WsDeletePageState extends ConsumerState<WsDeletePage> {
  final _name = TextEditingController();
  WorkspaceAdminError? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    final gone = LateToast(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } on WorkspaceAdminException catch (e) {
      if (!mounted) return gone.show(gone.l10n.wsAdminErrorText(e.error));
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() => _run(() => runWithRecentLogin(context, ref, () => ref.read(workspacesProvider.notifier).requestDelete(_name.text)).then((_) {}));

  Future<void> _undo() => _run(() async {
        await ref.read(workspacesProvider.notifier).undoDelete();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.wsDangerUndone)));
      });

  void _switchOther() {
    final all = ref.read(workspacesProvider).asData?.value ?? const <WorkspaceSummary>[];
    final next = switchable(all).firstOrNull;
    if (next != null) ref.read(currentWorkspaceIdProvider.notifier).set(next.id);
    context.go('/notes');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final w = ref.watch(currentWorkspaceProvider);
    final members = ref.watch(membersProvider).asData?.value;
    final now = ref.watch(clockProvider)();
    final allowed = canDeleteWorkspace(role);
    final matches = w != null && checkDeleteWorkspace(role: role, workspaceName: w.name, typedName: _name.text) is RuleOk;
    final Widget body;
    if (!allowed) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DangerNote(noteKey: 'danger-forbidden', text: context.l10n.wsDangerForbidden),
        const SizedBox(height: AppTokens.s3),
        KeyedSubtree(key: const Key('delete-confirm'), child: HoldToConfirmButton(label: context.l10n.wsDangerDeleteHold, holdingLabel: context.l10n.wsDangerHolding, enabled: false, onConfirmed: () {})),
      ]);
    } else if (w == null) {
      body = const SizedBox.shrink();
    } else if (w.pendingDeletion) {
      final left = undoRemaining(DeletionPlan(requestedAtUtc: now.toUtc(), undoUntilUtc: w.deletionUndoUntilUtc!), now);
      body = KeyedSubtree(
        key: const Key('delete-done'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (offline) DangerNote(noteKey: 'danger-offline', text: context.l10n.wsDangerOffline, icon: 'cloud_off'),
          if (_error != null) DangerNote(noteKey: 'danger-error', text: context.l10n.wsAdminErrorText(_error!), tone: NoteTone.danger),
          StateBlock(
            art: const ToneArt(icon: 'trash', tone: NoteTone.danger),
            title: context.l10n.wsDangerDeletedTitle(w.name),
            text: context.l10n.wsDangerUndoLeft(context.l10n.undoRemainingText(left)),
            actions: [
              KeyedSubtree(key: const Key('delete-undo'), child: PillButton(label: context.l10n.wsDangerUndo, leading: 'undo', onTap: offline || _busy ? null : _undo)),
              KeyedSubtree(key: const Key('delete-switch'), child: PillButton(label: context.l10n.wsDangerSwitchOther, kind: BtnKind.tonal, onTap: _switchOther)),
            ],
          ),
        ]),
      );
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (offline) DangerNote(noteKey: 'danger-offline', text: context.l10n.wsDangerOffline, icon: 'cloud_off'),
        if (_error != null) DangerNote(noteKey: 'danger-error', text: context.l10n.wsAdminErrorText(_error!), tone: NoteTone.danger),
        Semantics(header: true, child: Text(w.name, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        if (members != null) Text(context.l10n.wsDangerMembersCount(members.length), style: ts(t.ink2, AppTokens.tBody)),
        const SizedBox(height: AppTokens.s4),
        Semantics(header: true, child: Text(context.l10n.wsDangerWhatHappens, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
        const SizedBox(height: AppTokens.s2),
        DangerCard(children: [for (final e in context.l10n.wsDangerDeleteEffects) DangerPoint(e, icon: 'alert')]),
        const SizedBox(height: AppTokens.s3),
        DangerCard(children: [
          Text(context.l10n.wsDangerJustLeave, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
          Text(context.l10n.wsDangerJustLeaveText, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
          const SizedBox(height: AppTokens.s3),
          KeyedSubtree(key: const Key('delete-open-transfer'), child: PillButton(label: context.l10n.wsDangerTransferCta, kind: BtnKind.tonal, leading: 'crown', onTap: () => context.push('/settings/workspace/transfer'))),
        ]),
        const SizedBox(height: AppTokens.s5),
        Text(context.l10n.wsDangerTypeName, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        TextField(key: const Key('delete-name-field'), controller: _name, enabled: !offline, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: w.name, helperText: context.l10n.wsDangerTypeNameHint)),
        const SizedBox(height: AppTokens.s4),
        KeyedSubtree(
          key: const Key('delete-confirm'),
          child: HoldToConfirmButton(
            label: context.l10n.wsDangerDeleteHold,
            holdingLabel: context.l10n.wsDangerHolding,
            enabled: matches && !offline && !_busy,
            onConfirmed: _delete,
            altTitle: context.l10n.wsDangerConfirmDeleteTitle(w.name),
            altText: context.l10n.wsDangerConfirmDeleteText,
            altConfirmLabel: context.l10n.wsDangerDeleteForever,
            altCancelLabel: context.l10n.wsAdminCancel,
          ),
        ),
        const SizedBox(height: AppTokens.s2),
        PillButton(label: context.l10n.wsAdminCancel, kind: BtnKind.text, onTap: () => context.canPop() ? context.pop() : context.go('/settings/workspace')),
      ]);
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(title: context.l10n.wsDangerDeleteTitle, backLabel: context.l10n.wsDangerBack, fallbackRoute: '/settings/workspace', children: [body]),
    );
  }
}

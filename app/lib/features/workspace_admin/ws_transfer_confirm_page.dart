import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/late_toast.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/reauth_sheet.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/repositories/workspace_admin_repository.dart';
import '../../data/workspace/danger_policy.dart';
import 'ws_danger_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/admin_l10n.dart';
import '../../l10n/member_name_l10n.dart';

/// SCR-WS-TRANSFER-CONFIRM (Gói WP-13) — xác nhận chuyển quyền bằng cách GIỮ nút (thả sớm thì hủy). Không thể tự lấy lại.
class WsTransferConfirmPage extends ConsumerStatefulWidget {
  const WsTransferConfirmPage({super.key, required this.toId, this.then});
  final String toId;

  /// Màn quay về sau khi chuyển xong. Chỉ nhận đường dẫn của luồng xóa tài khoản.
  final String? then;

  @override
  ConsumerState<WsTransferConfirmPage> createState() => _WsTransferConfirmPageState();
}

class _WsTransferConfirmPageState extends ConsumerState<WsTransferConfirmPage> {
  WorkspaceAdminError? _error;
  bool _busy = false;

  Future<void> _go(String name) async {
    if (_busy) return;
    final gone = LateToast(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await runWithRecentLogin(context, ref, () => ref.read(workspacesProvider.notifier).transferOwnership(widget.toId));
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      context.go(widget.then == '/delete/owner' ? '/delete/owner' : '/settings/workspace');
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.withMember(name, context.l10n.wsDangerTransferred))));
    } on WorkspaceAdminException catch (e) {
      if (!mounted) return gone.show(gone.l10n.wsAdminErrorText(e.error));
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final meId = ref.watch(meIdProvider);
    final members = ref.watch(membersProvider);
    final list = members.asData?.value ?? const <Member>[];
    final target = list.where((m) => m.id == widget.toId).firstOrNull;
    final valid = members.hasValue && isValidTransferTarget(list, meId, widget.toId);
    final allowed = canUseDanger(role);
    // Từ hai người chưa đặt tên (không tính mình) thì không biết chắc đang giao cho ai (thành viên trên máy chủ không có email): khóa nút.
    final ambiguous = target != null && target.name.isEmpty && list.where((m) => m.id != meId && m.name.isEmpty).length > 1;
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.l10n.wsDangerConfirmTitle,
        backLabel: context.l10n.wsDangerBack,
        fallbackRoute: '/settings/workspace/transfer',
        children: [
          if (!allowed)
            DangerNote(noteKey: 'danger-forbidden', text: context.l10n.wsDangerForbidden)
          else if (members.hasValue && !valid) ...[
            DangerNote(noteKey: 'transfer-invalid', text: context.l10n.wsDangerInvalidTarget),
            KeyedSubtree(key: const Key('transfer-pick-other'), child: PillButton(label: context.l10n.wsDangerPickOther, onTap: () => context.go('/settings/workspace/transfer'))),
          ] else ...[
            if (offline) DangerNote(noteKey: 'danger-offline', text: context.l10n.wsDangerOffline, icon: 'cloud_off'),
            if (_error != null) DangerNote(noteKey: 'danger-error', text: context.l10n.wsAdminErrorText(_error!), tone: NoteTone.danger),
            if (target != null) ...[_Target(member: target), const SizedBox(height: AppTokens.s5)],
            Semantics(header: true, child: Text(context.l10n.wsDangerChangesHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s2),
            DangerCard(children: [
              DangerPoint(context.l10n.withMember(target?.name ?? '', context.l10n.wsDangerBecomesOwner), icon: 'crown'),
              DangerPoint(context.l10n.wsDangerYouBecomeAdmin, icon: 'shield'),
              DangerPoint(context.l10n.wsDangerIrreversible, icon: 'alert'),
            ]),
            const SizedBox(height: AppTokens.s5),
            if (ambiguous) DangerNote(noteKey: 'transfer-unnamed', text: context.l10n.wsTransferAmbiguous),
            KeyedSubtree(
              key: const Key('transfer-hold'),
              child: HoldToConfirmButton(label: context.l10n.wsDangerHold, holdingLabel: context.l10n.wsDangerHolding, enabled: !offline && !_busy && valid && !ambiguous, onConfirmed: () => _go(target?.name ?? ''),
                // Trình đọc màn hình, công tắc và giọng nói không giữ được: chạm thì hỏi lại rồi mới chuyển (Q317).
                altTitle: context.l10n.wsDangerTransferTitle,
                altText: '${context.l10n.withMember(target?.name ?? '', context.l10n.wsDangerBecomesOwner)} ${context.l10n.wsDangerIrreversible}',
                altConfirmLabel: context.l10n.wsDangerTransferCta,
                altCancelLabel: context.l10n.wsAdminCancel),
            ),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.wsDangerHoldHint, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(key: const Key('transfer-pick-other'), child: PillButton(label: context.l10n.wsDangerPickOther, kind: BtnKind.tonal, onTap: () => context.go('/settings/workspace/transfer'))),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: context.l10n.wsDangerToSettings, kind: BtnKind.text, onTap: () => context.go('/settings/workspace')),
          ],
        ],
      ),
    );
  }
}

/// Người sẽ nhận quyền chủ: thao tác không tự lấy lại được nên phải thấy rõ là ai (ảnh đại diện, tên, email, vai).
class _Target extends StatelessWidget {
  const _Target({required this.member});
  final Member member;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MergeSemantics(
      key: const Key('transfer-target'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.l10n.wsTransferTargetHead, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
        const SizedBox(height: AppTokens.s2),
        DangerCard(children: [
          Row(children: [
            MemberAvatar(member: member, size: AppTokens.touchLg),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(member.name.isEmpty ? context.l10n.membersPageNoName : member.name, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800, h: 1.25)),
                if (member.email?.isNotEmpty ?? false) Text(member.email!, style: ts(t.ink2, AppTokens.tSm, h: 1.35)),
                const SizedBox(height: AppTokens.s1),
                RoleChip(role: member.role),
              ]),
            ),
          ]),
        ]),
      ]),
    );
  }
}

import '../../core/widgets/late_toast.dart';
import '../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/role_l10n.dart';
import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/repositories/members_repository.dart';
import '../../data/rules/workspace_rules.dart';
import '../../data/sync/connectivity_states.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/role_sheet.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import '../../l10n/member_name_l10n.dart';

/// SCR-WS-MEMBER-DETAIL — chi tiết một thành viên: đổi vai trò (có hoàn tác), xem họ làm được gì, xóa khỏi không gian.
/// Đổi vai trò và xóa cần mạng; quyền kiểm bằng [canChangeRole] / [checkRemoveMember] (không có quyền thì nút tắt kèm lý do), Security Rules mới là chốt chặn thật.
class WsMemberDetailPage extends ConsumerWidget {
  const WsMemberDetailPage({super.key, required this.memberId});
  final String memberId;

  void _toast(BuildContext c, String m, {SnackBarAction? action}) => showAppSnackBar(ScaffoldMessenger.of(c)..hideCurrentSnackBar(), m, action: action);

  Future<void> _change(BuildContext context, WidgetRef ref, Member m) async {
    if (ref.read(offlineProvider)) return _toast(context, context.l10n.wsAdminNeedNet);
    final picked = await showRoleSheet(context, member: m, actor: ref.read(currentRoleProvider));
    if (picked == null || !context.mounted) return;
    final gone = LateToast(context);
    try {
      final old = await ref.read(membersProvider.notifier).setRole(m.id, picked);
      if (!context.mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      final late = LateToast(context);
      _toast(context, '${context.l10n.withMember(m.name, context.l10n.wsAdminRoleOf)}: ${context.l10n.roleName(picked)}', action: SnackBarAction(label: context.l10n.wsAdminUndo, onPressed: () => _undo(context, container, late, m.id, old, picked)));
    } on MemberException catch (e) {
      context.mounted ? _toast(context, context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  /// Hoàn tác chỉ khi vai trò vẫn là [applied]; đã bị người khác đổi thì báo xung đột, không đè.
  Future<void> _undo(BuildContext context, ProviderContainer container, LateToast gone, String id, WorkspaceRole old, WorkspaceRole applied) async {
    try {
      await container.read(membersProvider.notifier).setRole(id, old, expected: applied);
    } on MemberException catch (e) {
      context.mounted ? _toast(context, context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Member m) async {
    if (ref.read(offlineProvider)) return _toast(context, context.l10n.wsAdminNeedNet);
    final ok = await showEventSheet<bool>(context, (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: SingleChildScrollView(primary: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.withMember(m.name, context.l10n.wsAdminRemoveTitle), key: const Key('remove-title'), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.withMember(m.name, context.l10n.wsAdminRemoveText), style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s4),
            Row(children: [
              Expanded(child: PillButton(label: context.l10n.wsAdminCancel, kind: BtnKind.tonal, onTap: () => Navigator.of(ctx).pop(false))),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: KeyedSubtree(key: const Key('remove-confirm'), child: PillButton(label: context.l10n.wsAdminRemoveMember, kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true)))),
            ]),
          ])),
        ),
      );
    });
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(membersProvider.notifier).remove(m.id);
      if (!context.mounted) return;
      _toast(context, context.l10n.withMember(m.name, context.l10n.wsAdminRemoved));
      if (isOnTop(context)) context.canPop() ? context.pop() : context.go('/settings/members');
    } on MemberException catch (e) {
      // Người dùng đã rời màn giữa chừng thì vẫn phải biết là chưa gỡ được.
      messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final actor = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final meId = ref.watch(meIdProvider);
    final members = ref.watch(membersProvider);
    final all = members.asData?.value ?? const <Member>[];
    final m = all.where((x) => x.id == memberId).firstOrNull;
    // Vai trò của mình lấy từ currentRoleProvider (nguồn chung của app); không tự xóa mình, không đụng chủ sở hữu (đã có ghi chú riêng).
    final removeCheck = m == null || m.id == meId || m.role == WorkspaceRole.owner
        ? null
        : checkRemoveMember([for (final x in all) x.id == meId ? x.copyWith(role: actor) : x], actorId: meId, targetId: m.id);
    return Material(
      type: MaterialType.transparency,
      child: SubpageScaffold(backLabel: context.l10n.wsAdminBack, fallbackRoute: '/settings/workspace', title: context.l10n.wsAdminMemberTitle, children: [
        if (members.isLoading && !members.hasValue)
          const MembersSkeleton()
        else if (m == null)
          NoteBox(key: const Key('member-gone'), tone: NoteTone.warn, icon: 'alert', text: context.l10n.wsAdminMemberGone)
        else ...[
          if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(kind: BannerKind.offline, message: context.l10n.wsAdminOfflineMember, margin: EdgeInsets.zero)),
          Row(children: [
            MemberAvatar(member: m, size: AppTokens.touchLg),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.name.isEmpty ? context.l10n.membersPageNoName : m.name, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
                if (m.email != null) Text(m.email!, key: const Key('member-email'), style: ts(t.ink3, AppTokens.tSm, h: 1.3)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.wsAdminRoleSection.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
          const SizedBox(height: AppTokens.s2),
          Row(children: [
            RoleChip(role: m.role),
            if (m.id == meId) ...[const SizedBox(width: AppTokens.s2), Text(context.l10n.wsAdminMine, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))],
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.roleDescription(m.role), style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          if (m.id == meId)
            NoteBox(icon: 'info', text: context.l10n.wsAdminYouCannotChangeSelf)
          else if (canChangeRole(actor, meId, m))
            KeyedSubtree(key: const Key('change-role'), child: PillButton(label: context.l10n.wsAdminChangeRole, kind: BtnKind.tonal, onTap: () => _change(context, ref, m)))
          else if (m.role == WorkspaceRole.owner)
            NoteBox(icon: 'crown', text: context.l10n.wsAdminLastOwnerCannot),
          if (removeCheck != null) ...[
            const SizedBox(height: AppTokens.s5),
            Text(context.l10n.wsAdminDangerZone.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.wsAdminKeepNotes, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s2),
            if (removeCheck is RuleOk)
              KeyedSubtree(key: const Key('remove-member'), child: PillButton(label: context.l10n.wsAdminRemoveMember, kind: BtnKind.dangerSoft, leading: 'trash', onTap: () => _remove(context, ref, m)))
            else ...[
              KeyedSubtree(key: const Key('remove-member-locked'), child: PillButton(label: context.l10n.wsAdminRemoveMember, kind: BtnKind.dangerSoft, leading: 'trash')),
              const SizedBox(height: AppTokens.s2),
              Text(context.l10n.errMsg((removeCheck as RuleError).message), key: const Key('remove-member-reason'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
            ],
          ],
        ],
      ]),
    );
  }
}

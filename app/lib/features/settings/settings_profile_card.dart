import 'package:flutter/material.dart';
import '../../core/state/today.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/router/guards.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/workspace_switcher_sheet.dart';
import '../../data/models/member.dart';
import '../../data/profile/account_identity.dart';
import '../../data/providers/auth_providers.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/plan_providers.dart';
import '../../data/providers/workspace_admin_providers.dart' show currentWorkspaceProvider;
import '../../data/plans/plans.dart' show PlanId;
import '../../l10n/l10n.dart';
import '../../l10n/role_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/entry_providers.dart';

/// Thẻ hồ sơ ở đầu `SCR-SET-HOME` (prototype `set-home.html`): avatar, tên, email, nhãn vai trò; hàng không gian làm việc (kèm nút chuyển),
/// hàng Gói và hàng Đồng bộ. Mỗi hàng mở màn hiện có (hồ sơ, bảng chọn không gian, gói, trạng thái đồng bộ); dùng dữ liệu có sẵn, không nguồn mới.
class SettingsProfileCard extends ConsumerWidget {
  const SettingsProfileCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final meId = ref.watch(meIdProvider);
    final me = ref.watch(membersProvider).asData?.value.where((m) => m.id == meId).firstOrNull;
    final ws = ref.watch(currentWorkspaceProvider);
    final wsName = ws?.name ?? l.settingsPrefsExportWorkspaceFallback;
    final plan = ref.watch(planProvider).asData?.value.plan ?? PlanId.free;
    // Đã đăng nhập mà hồ sơ chưa có tên: lấy từ tài khoản (Q204).
    ref.watch(sessionProvider.select((s) => s.signedIn));
    final user = ref.watch(authRepositoryProvider).currentUser;
    final name = accountDisplayName(profile: me?.name ?? '', account: user?.name ?? '', email: user?.email ?? '');
    final email = (me?.email ?? '').isNotEmpty ? me!.email! : (user?.email ?? '');
    final shown = name.isEmpty ? me : Member(id: meId, name: name, initial: initialOf(name), colorIndex: me?.colorIndex ?? 0, role: role, email: email);
    final block = ref.watch(syncBlockProvider);
    final String sync;
    if (block == SyncBlock.notRealAccount || block == SyncBlock.noServer) {
      sync = l.settingsSyncLocalOnly;
    } else if (block != SyncBlock.none) {
      sync = l.settingsSyncDisabled;
    } else if (offline) {
      final waiting = ref.watch(syncStatusProvider).asData?.value.pending ?? 0;
      sync = waiting == 0 ? l.settingsSyncOffline : l.settingsSyncOfflinePending(waiting);
    } else {
      final status = ref.watch(syncStatusProvider).asData?.value;
      sync = formatLastSynced(l, status?.lastSyncedAt, watchToday(ref), ref.watch(viewerTzProvider));
    }

    Widget row({required Key key, required String icon, required Color iconBg, required Color iconFg, required String caption, required String value, String? semantic, required VoidCallback onTap, Widget? trailing}) => Semantics(
          button: true,
          label: semantic ?? '$caption: $value',
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            key: key,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
                child: Row(children: [
                  Container(width: AppTokens.d36, height: AppTokens.d36, alignment: Alignment.center, decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(AppTokens.rSm)), child: AppIcon.sm(icon, color: iconFg)),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(caption, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w600)),
                      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                    ]),
                  ),
                  trailing ?? AppIcon.sm('chevron_r', color: t.ink3),
                ]),
              ),
            ),
          ),
        );

    final divider = Divider(height: 1, color: t.line);
    return Container(
      key: const Key('prof-card'),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: t.line)),
      child: Column(children: [
        _MeRow(member: shown, role: role, onTap: () => context.push('/settings/profile')),
        divider,
        row(
          key: const Key('prof-workspace'),
          icon: 'folder',
          iconBg: t.primarySoft,
          iconFg: t.primary,
          caption: l.settingsProfileWorkspace,
          value: wsName,
          onTap: () => showWorkspaceSwitcher(context),
          trailing: Semantics(
            button: true,
            label: l.settingsProfileSwitch,
            excludeSemantics: true, onTap: () => showWorkspaceSwitcher(context),
            child: GestureDetector(key: const Key('prof-switch'), behavior: HitTestBehavior.opaque, onTap: () => showWorkspaceSwitcher(context), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('refresh', color: t.ink2)))),
          ),
        ),
        divider,
        if (ref.watch(entryAvailableProvider(Entry.plan))) ...[
          row(key: const Key('prof-plan'), icon: 'star', iconBg: t.accentSoft, iconFg: t.accent, caption: l.settingsProfilePlan, value: plan == PlanId.team ? l.planTeam : l.planFree, onTap: () => context.push('/settings/plan')),
          divider,
        ],
        row(key: const Key('prof-sync'), icon: offline ? 'cloud_off' : 'cloud_sync', iconBg: offline ? t.warnSoft : t.infoSoft, iconFg: offline ? t.warn : t.info, caption: l.settingsSyncTitle, value: sync, onTap: () => context.push('/notes/sync')),
      ]),
    );
  }
}

class _MeRow extends StatelessWidget {
  const _MeRow({required this.member, required this.role, required this.onTap});
  final Member? member;
  final WorkspaceRole role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = member?.name ?? '';
    final email = member?.email ?? '';
    return Semantics(
      button: true,
      label: [if (name.isNotEmpty) name, if (email.isNotEmpty) email, context.l10n.roleName(role)].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        key: const Key('prof-me'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Row(children: [
            KeyedSubtree(key: const Key('prof-avatar'), child: member == null ? _Placeholder(color: t.surface3) : MemberAvatar(member: member!, size: AppTokens.d52)),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)),
                if (email.isNotEmpty) Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tSm)),
                const SizedBox(height: AppTokens.s1h),
                RoleChip(role: role),
              ]),
            ),
            AppIcon.sm('chevron_r', color: t.ink3),
          ]),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(width: AppTokens.d52, height: AppTokens.d52, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

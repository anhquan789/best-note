import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/repositories/workspace_admin_repository.dart';
import '../../data/sync/connectivity_states.dart';
import '../../data/workspace/workspace_policy.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../core/widgets/workspace_switcher_sheet.dart';
import '../../l10n/l10n.dart';
import '../../l10n/admin_l10n.dart';
import '../../l10n/role_l10n.dart';
import '../../core/models/workspace_role.dart';
import '../../data/providers/entry_providers.dart';

/// SCR-WS-SETTINGS — tên và màu không gian (chỉ Chủ sở hữu/Quản trị viên sửa), lối vào Thành viên / Vai trò và quyền,
/// khu "Quyền sở hữu" (chuyển quyền, rời, xóa: chỉ Chủ sở hữu, sẽ làm ở bước sau) và trạng thái lỗi "không có chủ sở hữu".
class WsSettingsPage extends ConsumerStatefulWidget {
  const WsSettingsPage({super.key});

  @override
  ConsumerState<WsSettingsPage> createState() => _WsSettingsPageState();
}

class _WsSettingsPageState extends ConsumerState<WsSettingsPage> {
  final _name = TextEditingController();
  String? _seededFor;
  int? _color;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _save(WorkspaceSummary w) async {
    final gone = LateToast(context);
    setState(() => _busy = true);
    try {
      await ref.read(workspacesProvider.notifier).updateInfo(name: _name.text, colorIndex: _color ?? w.colorIndex);
      if (!mounted) return;
      _toast(context.l10n.wsAdminSaved);
    } on WorkspaceAdminException catch (e) {
      mounted ? _toast(context.l10n.wsAdminErrorText(e.error)) : gone.show(gone.l10n.wsAdminErrorText(e.error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final ws = ref.watch(workspacesProvider);
    final w = ref.watch(currentWorkspaceProvider);
    final members = ref.watch(membersProvider).asData?.value ?? const <Member>[];
    final noOwner = ref.watch(membersProvider).hasValue && hasNoOwner(members);
    final canEdit = canEditWorkspaceInfo(role);
    if (w != null && _seededFor != w.id) {
      _seededFor = w.id;
      _name.text = w.name;
      _color = w.colorIndex;
    }
    final dirty = w != null && (_name.text.trim() != w.name || (_color ?? w.colorIndex) != w.colorIndex);
    final palette = t.eventColors;

    Widget group(String title, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(title.toUpperCase(), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6)))),
          ...rows,
        ]);

    Widget row(String id, String icon, String title, String sub, {VoidCallback? onTap, bool danger = false}) => Semantics(
          button: true,
          label: '$title, $sub',
          excludeSemantics: true, onTap: onTap,
          child: GestureDetector(
            key: Key('row-$id'),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
                constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                alignment: Alignment.centerLeft,
                margin: const EdgeInsets.only(bottom: AppTokens.s2),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
                child: Row(children: [
                  AppIcon(icon, color: danger ? t.danger : t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: ts(danger ? t.danger : t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.3)),
                      Text(sub, style: ts(t.ink3, AppTokens.tXs, h: 1.3)),
                    ]),
                  ),
                  AppIcon.sm('chevron_r', color: t.ink3),
                ]),
              ),
          ),
        );

    final Widget header;
    if (ws.isLoading && !ws.hasValue) {
      header = const Padding(padding: EdgeInsets.all(AppTokens.s5), child: Center(child: CircularProgressIndicator()));
    } else if (w == null) {
      header = NoteBox(key: const Key('ws-error'), tone: NoteTone.warn, icon: 'alert', text: ws.error is WorkspaceAdminException ? context.l10n.wsAdminErrorText((ws.error! as WorkspaceAdminException).error) : context.l10n.wsAdminLoadErrorTitle);
    } else {
      final color = palette[(_color ?? w.colorIndex) % palette.length];
      header = Container(
        key: const Key('ws-header-card'),
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            key: const Key('ws-avatar'),
            width: AppTokens.d56,
            height: AppTokens.d56,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Text(w.name.trim().isEmpty ? '' : w.name.trim().characters.first.toUpperCase(), style: ts(t.onColor, AppTokens.tXl, w: FontWeight.w800)),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KeyedSubtree(key: const Key('ws-header-name'), child: Semantics(header: true, child: Text(w.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800, h: 1.25)))),
              const SizedBox(height: AppTokens.s1),
              Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Container(
                  key: const Key('ws-header-role'),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.d1p5),
                  decoration: BoxDecoration(color: role == WorkspaceRole.owner ? t.accentSoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (role == WorkspaceRole.owner) ...[AppIcon.sm('crown', color: t.warn), const SizedBox(width: AppTokens.s1)],
                    Text(context.l10n.roleName(role), style: ts(role == WorkspaceRole.owner ? t.warn : t.ink2, AppTokens.tXs, w: FontWeight.w700)),
                  ]),
                ),
                KeyedSubtree(key: const Key('ws-header-members'), child: Text(context.l10n.wsfMemberCount(members.length), style: ts(t.ink3, AppTokens.tXs))),
              ]),
            ]),
          ),
          Semantics(
            button: true,
            label: context.l10n.wsAdminSwitchWs,
            excludeSemantics: true, onTap: () => showWorkspaceSwitcher(context),
            child: GestureDetector(
              key: const Key('open-switcher'),
              behavior: HitTestBehavior.opaque,
              onTap: () => showWorkspaceSwitcher(context),
              child: SizedBox(width: AppTokens.touchMin, height: AppTokens.touchMin, child: Center(child: AppIcon('refresh', color: t.ink2))),
            ),
          ),
        ]),
        const SizedBox(height: AppTokens.s4),
        Text(context.l10n.wsAdminNameLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          decoration: BoxDecoration(color: canEdit ? t.surface : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.strokeStrong)),
          child: TextField(key: const Key('ws-name'), controller: _name, enabled: canEdit, readOnly: _busy, style: ts(t.ink, AppTokens.tBody), decoration: InputDecoration.collapsed(hintText: context.l10n.wsAdminNameLabel)),
        ),
        const SizedBox(height: AppTokens.s3),
        Text(context.l10n.wsAdminColorLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (var i = 0; i < palette.length; i++)
            Semantics(
              button: true,
              selected: (_color ?? w.colorIndex) == i,
              label: '${context.l10n.wsAdminColorLabel} ${i + 1}',
              excludeSemantics: true, enabled: canEdit, onTap: canEdit ? () => setState(() => _color = i) : null,
              child: GestureDetector(
                key: Key('color-$i'),
                behavior: HitTestBehavior.opaque,
                onTap: canEdit ? () => setState(() => _color = i) : null,
                child: Container(
                  width: AppTokens.touchMin,
                  height: AppTokens.touchMin,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: palette[i], shape: BoxShape.circle, border: Border.all(color: (_color ?? w.colorIndex) == i ? t.ink : t.line, width: (_color ?? w.colorIndex) == i ? AppTokens.strokeStrong : AppTokens.stroke)),
                  child: (_color ?? w.colorIndex) == i ? AppIcon.sm('check', color: t.onColor) : null,
                ),
              ),
            ),
        ]),
        const SizedBox(height: AppTokens.s3),
        if (!canEdit)
          NoteBox(key: Key('read-only'), icon: 'lock', text: context.l10n.wsAdminOnlyAdminEdits)
        else
          Row(children: [
            Expanded(child: PillButton(label: context.l10n.wsAdminCancel, kind: BtnKind.tonal, onTap: dirty && !_busy ? () => setState(() {
                      _name.text = w.name;
                      _color = w.colorIndex;
                    }) : null)),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: KeyedSubtree(key: const Key('ws-save'), child: PillButton(label: context.l10n.wsAdminSave, onTap: dirty && !_busy ? () => _save(w) : null))),
          ]),
      ]),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: SubpageScaffold(backLabel: context.l10n.wsAdminBack, fallbackRoute: '/settings/workspace', title: context.l10n.wsAdminSettingsTitle, children: [BusyLock(busy: _busy, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(kind: BannerKind.offline, message: context.l10n.wsAdminOfflineSettings, margin: EdgeInsets.zero)),
        if (noOwner) ...[
          Container(
            key: const Key('no-owner'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [AppIcon('alert', color: t.danger), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.wsAdminNoOwnerTitle, style: ts(t.danger, AppTokens.tBody, w: FontWeight.w800, h: 1.3)))]),
              const SizedBox(height: AppTokens.s2),
              Text(context.l10n.wsAdminNoOwnerText, style: ts(t.ink, AppTokens.tSm, h: 1.45)),
              const SizedBox(height: AppTokens.s3),
              PillButton(label: context.l10n.wsAdminContactSupport, kind: BtnKind.danger, onTap: () => context.push('/settings/help')),
              const SizedBox(height: AppTokens.s2),
              PillButton(label: context.l10n.wsAdminViewMembersReadOnly, kind: BtnKind.tonal, onTap: () => context.push('/settings/members')),
            ]),
          ),
          const SizedBox(height: AppTokens.s3),
        ],
        header,
        group(context.l10n.wsAdminPeople, [
          row('members', 'users', context.l10n.wsAdminMembers, '${members.length}', onTap: () => context.push('/settings/members')),
          if (canEdit && ref.watch(entryAvailableProvider(Entry.inviteLink))) row('invite-links', 'link', context.l10n.wsAdminInviteLinks, context.l10n.wsAdminInviteLinksSub, onTap: () => context.push('/settings/members/invite')),
          row('roles', 'shield', context.l10n.wsAdminRolesRow, context.l10n.wsAdminRolesSub, onTap: () => context.push('/settings/members/roles')),
        ]),
        group(context.l10n.wsAdminData, [row('export', 'download', context.l10n.wsAdminExport, context.l10n.wsAdminExportSub, onTap: () => context.push('/settings/export'))]),
        group(context.l10n.wsAdminOwnership, [
          if (canTransferOwnership(role)) ...[
            row('transfer', 'crown', context.l10n.wsAdminTransfer, context.l10n.wsAdminTransferSub, onTap: () => context.push('/settings/workspace/transfer')),
            row('delete', 'trash', context.l10n.wsAdminDeleteWs, context.l10n.wsAdminDeleteSub, danger: true, onTap: () => context.push('/settings/workspace/delete')),
          ] else
            Text(context.l10n.wsAdminNoOwnerRows, key: const Key('owner-only-note'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
          row('leave', 'logout', context.l10n.wsAdminLeave, canTransferOwnership(role) ? context.l10n.wsAdminLeaveSub : context.l10n.wsAdminLeaveMemberSub, danger: true, onTap: () => context.push('/settings/workspace/leave')),
        ]),
      ]))]),
    );
  }
}

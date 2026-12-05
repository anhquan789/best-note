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
import '../../core/widgets/ws_admin_strings.dart';
import '../../core/widgets/workspace_switcher_sheet.dart';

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
    setState(() => _busy = true);
    try {
      await ref.read(workspacesProvider.notifier).updateInfo(name: _name.text, colorIndex: _color ?? w.colorIndex);
      if (!mounted) return;
      _toast(WsAdminStrings.saved);
    } on WorkspaceAdminException catch (e) {
      if (mounted) _toast(WsAdminStrings.error(e.error));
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

    Widget row(String id, String icon, String title, String sub, {VoidCallback? onTap, bool danger = false, bool disabled = false}) => Semantics(
          button: true,
          enabled: !disabled,
          label: '$title, $sub',
          excludeSemantics: true,
          child: GestureDetector(
            key: Key('row-$id'),
            behavior: HitTestBehavior.opaque,
            onTap: disabled ? () => _toast(WsAdminStrings.soon) : onTap,
            child: Opacity(
              opacity: disabled ? .6 : 1,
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
          ),
        );

    final Widget header;
    if (ws.isLoading && !ws.hasValue) {
      header = const Padding(padding: EdgeInsets.all(AppTokens.s5), child: Center(child: CircularProgressIndicator()));
    } else if (w == null) {
      header = NoteBox(key: const Key('ws-error'), tone: NoteTone.warn, icon: 'alert', text: ws.error is WorkspaceAdminException ? WsAdminStrings.error((ws.error! as WorkspaceAdminException).error) : WsAdminStrings.loadErrorTitle);
    } else {
      header = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          button: true,
          label: WsAdminStrings.switchWs,
          child: GestureDetector(
            key: const Key('open-switcher'),
            behavior: HitTestBehavior.opaque,
            onTap: () => showWorkspaceSwitcher(context),
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(children: [
                Container(width: AppTokens.touchMin - AppTokens.s3, height: AppTokens.touchMin - AppTokens.s3, alignment: Alignment.center, decoration: BoxDecoration(color: palette[(_color ?? w.colorIndex) % palette.length], borderRadius: BorderRadius.circular(AppTokens.rMd)), child: Text(initialOf(_name.text.isEmpty ? w.name : _name.text), style: ts(t.onColor, AppTokens.tBody, w: FontWeight.w800, h: 1))),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(w.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                AppIcon.sm('chevron_d', color: t.ink),
              ]),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.s4),
        Text(WsAdminStrings.nameLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s1),
        Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          decoration: BoxDecoration(color: canEdit ? t.surface : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line, width: AppTokens.strokeStrong)),
          child: TextField(key: const Key('ws-name'), controller: _name, enabled: canEdit && !_busy, style: ts(t.ink, AppTokens.tBody), decoration: const InputDecoration.collapsed(hintText: WsAdminStrings.nameLabel)),
        ),
        const SizedBox(height: AppTokens.s3),
        Text(WsAdminStrings.colorLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (var i = 0; i < palette.length; i++)
            Semantics(
              button: true,
              selected: (_color ?? w.colorIndex) == i,
              label: '${WsAdminStrings.colorLabel} ${i + 1}',
              excludeSemantics: true,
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
          const NoteBox(key: Key('read-only'), icon: 'lock', text: WsAdminStrings.onlyAdminEdits)
        else
          Row(children: [
            Expanded(child: PillButton(label: WsAdminStrings.cancel, kind: BtnKind.tonal, onTap: dirty && !_busy ? () => setState(() {
                      _name.text = w.name;
                      _color = w.colorIndex;
                    }) : null)),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: KeyedSubtree(key: const Key('ws-save'), child: PillButton(label: WsAdminStrings.save, onTap: dirty && !_busy ? () => _save(w) : null))),
          ]),
      ]);
    }

    return Material(
      type: MaterialType.transparency,
      child: SubpageScaffold(backLabel: WsAdminStrings.back, fallbackRoute: '/settings/workspace', title: WsAdminStrings.settingsTitle, children: [
        if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: ConnectivityBanner(kind: BannerKind.offline, message: WsAdminStrings.offlineSettings, margin: EdgeInsets.zero)),
        if (noOwner) ...[
          Container(
            key: const Key('no-owner'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [AppIcon('alert', color: t.danger), const SizedBox(width: AppTokens.s2), Expanded(child: Text(WsAdminStrings.noOwnerTitle, style: ts(t.danger, AppTokens.tBody, w: FontWeight.w800, h: 1.3)))]),
              const SizedBox(height: AppTokens.s2),
              Text(WsAdminStrings.noOwnerText, style: ts(t.ink, AppTokens.tSm, h: 1.45)),
              const SizedBox(height: AppTokens.s3),
              PillButton(label: WsAdminStrings.contactSupport, kind: BtnKind.danger, onTap: () => _toast(WsAdminStrings.soon)),
              const SizedBox(height: AppTokens.s2),
              PillButton(label: WsAdminStrings.viewMembersReadOnly, kind: BtnKind.tonal, onTap: () => context.push('/settings/members')),
            ]),
          ),
          const SizedBox(height: AppTokens.s3),
        ],
        header,
        group(WsAdminStrings.people, [
          row('members', 'users', WsAdminStrings.members, '${members.length}', onTap: () => context.push('/settings/members')),
          if (canEdit) row('invite-links', 'link', WsAdminStrings.inviteLinks, WsAdminStrings.inviteLinksSub, disabled: true),
          row('roles', 'shield', WsAdminStrings.rolesRow, WsAdminStrings.rolesSub, onTap: () => context.push('/settings/members/roles')),
        ]),
        group(WsAdminStrings.data, [row('export', 'download', WsAdminStrings.export, WsAdminStrings.exportSub, disabled: true)]),
        group(WsAdminStrings.ownership, [
          if (canTransferOwnership(role)) ...[
            row('transfer', 'crown', WsAdminStrings.transfer, WsAdminStrings.transferSub, onTap: () => context.push('/settings/workspace/transfer')),
            row('delete', 'trash', WsAdminStrings.deleteWs, WsAdminStrings.deleteSub, danger: true, onTap: () => context.push('/settings/workspace/delete')),
          ] else
            Text(WsAdminStrings.noOwnerRows, key: const Key('owner-only-note'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
          row('leave', 'logout', WsAdminStrings.leave, canTransferOwnership(role) ? WsAdminStrings.leaveSub : WsAdminStrings.leaveMemberSub, danger: true, onTap: () => context.push('/settings/workspace/leave')),
        ]),
      ]),
    );
  }
}

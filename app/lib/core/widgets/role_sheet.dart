import 'package:flutter/material.dart';

import '../../l10n/role_l10n.dart';
import '../../core/models/workspace_role.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/member.dart';
import '../../data/providers/members_providers.dart';
import '../../l10n/l10n.dart';
import '../../l10n/member_name_l10n.dart';
import 'sheet_parts.dart';

/// Sheet đổi vai trò: chọn một vai trò (vai trò bị khóa báo lý do), xem trước quyền, cảnh báo khi hạ xuống Người xem.
/// Trả về vai trò đã lưu, hoặc null nếu hủy.
Future<WorkspaceRole?> showRoleSheet(BuildContext context, {required Member member, required WorkspaceRole actor}) {
  return showModalBottomSheet<WorkspaceRole>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
    builder: (_) => _RoleSheet(member: member, actor: actor),
  );
}

class _RoleSheet extends StatefulWidget {
  const _RoleSheet({required this.member, required this.actor});
  final Member member;
  final WorkspaceRole actor;

  @override
  State<_RoleSheet> createState() => _RoleSheetState();
}

class _RoleSheetState extends State<_RoleSheet> {
  late WorkspaceRole _pick = widget.member.role;

  String? _lockWhy(WorkspaceRole r) {
    if (r == WorkspaceRole.owner) return context.l10n.membersPageLockOwner;
    if (!canAssign(widget.actor, widget.member.role, r) && r != widget.member.role) return context.l10n.membersPageLockAdmin;
    return null;
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final m = widget.member;
    final level = WorkspaceRole.values.length - 1 - _pick.index; // viewer=0 … owner=4
    final caps = [(context.l10n.membersPageCapView, 0), (context.l10n.membersPageCapComment, 1), (context.l10n.membersPageCapEdit, 2), (context.l10n.membersPageCapManage, 3)];
    final warn = _pick == WorkspaceRole.viewer && m.role != WorkspaceRole.viewer;
    final canSave = _pick != m.role;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SheetGrabber(),
        const SizedBox(height: AppTokens.s3),
        Semantics(header: true, child: Text(context.l10n.withMember(m.name, context.l10n.membersPageRoleFor), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s3),
        for (final r in WorkspaceRole.values) ...[
          _Option(
            key: Key('role-${r.name}'),
            role: r,
            selected: r == _pick,
            locked: _lockWhy(r) != null,
            onTap: () {
              final why = _lockWhy(r);
              if (why != null) return _toast(why);
              setState(() => _pick = r);
            },
          ),
          const SizedBox(height: AppTokens.s2),
        ],
        const SizedBox(height: AppTokens.s1),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (label, need) in caps)
            Builder(builder: (_) {
              final yes = need == 0 || level >= need;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1),
                decoration: BoxDecoration(color: yes ? t.successSoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Text(yes ? '✓ $label' : label, style: ts(yes ? t.success : t.ink3, AppTokens.tXs, w: FontWeight.w700).copyWith(decoration: yes ? null : TextDecoration.lineThrough)),
              );
            }),
        ]),
        if (warn) ...[const SizedBox(height: AppTokens.s3), NoteBox(tone: NoteTone.warn, icon: 'alert', text: context.l10n.withMember(m.name, context.l10n.membersPageViewerWarn))],
        const SizedBox(height: AppTokens.s4),
        Row(children: [
          Expanded(child: PillButton(label: context.l10n.membersPageCancel, kind: BtnKind.outline, onTap: () => Navigator.of(context).pop())),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: PillButton(label: context.l10n.membersPageSaveRole, onTap: canSave ? () => Navigator.of(context).pop(_pick) : null)),
        ]),
      ]),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({super.key, required this.role, required this.selected, required this.locked, required this.onTap});
  final WorkspaceRole role;
  final bool selected, locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: !locked,
      label: '${context.l10n.roleName(role)}. ${context.l10n.roleDescription(role)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: locked ? .55 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: selected ? t.primary : t.line, width: selected ? 2 : 1.5)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: AppTokens.sHalf),
                child: Container(
                  width: AppTokens.d20,
                  height: AppTokens.d20,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? t.primary : t.ink3, width: 2)),
                  child: selected ? Center(child: Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle))) : null,
                ),
              ),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.l10n.roleName(role), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                  Text(context.l10n.roleDescription(role), style: ts(t.ink3, AppTokens.tXs, h: 1.35)),
                ]),
              ),
              if (locked) Padding(padding: const EdgeInsets.only(left: AppTokens.s2, top: AppTokens.sHalf), child: AppIcon.sm('lock', color: t.ink3)),
            ]),
          ),
        ),
      ),
    );
  }
}

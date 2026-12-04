import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/workspace/workspace_policy.dart';
import '../../core/widgets/member_widgets.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../core/widgets/ws_admin_strings.dart';

/// SCR-WS-ROLES — ma trận quyền tương tác: chọn một vai trò, mỗi dòng cho biết Có / Có điều kiện / Không.
/// Dữ liệu từ [permRows], được test đối chiếu với `firebase/permissions.json`.
class WsRolesPage extends ConsumerStatefulWidget {
  const WsRolesPage({super.key});

  @override
  ConsumerState<WsRolesPage> createState() => _WsRolesPageState();
}

class _WsRolesPageState extends ConsumerState<WsRolesPage> {
  WorkspaceRole? _picked;
  String? _openNote;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final mine = ref.watch(currentRoleProvider);
    final role = _picked ?? mine;
    return Material(
      type: MaterialType.transparency,
      child: SubpageScaffold(backLabel: WsAdminStrings.back, fallbackRoute: '/settings/workspace', title: WsAdminStrings.rolesTitle, children: [
        Text(WsAdminStrings.rolesIntro, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s3),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final r in WorkspaceRole.values)
            KeyedSubtree(
              key: Key('role-${r.name}'),
              child: RoleFilterChip(label: r == mine ? '${r.label} · ${WsAdminStrings.mine}' : r.label, selected: r == role, onTap: () => setState(() {
                    _picked = r;
                    _openNote = null;
                  })),
            ),
        ]),
        const SizedBox(height: AppTokens.s3),
        Text(role.description, key: const Key('role-desc'), style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s3),
        for (final row in permRows) _Row(row: row, role: role, open: _openNote == row.id, onTap: () => setState(() => _openNote = _openNote == row.id ? null : row.id)),
        const SizedBox(height: AppTokens.s2),
        Text(WsAdminStrings.legend, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row, required this.role, required this.open, required this.onTap});
  final PermRow row;
  final WorkspaceRole role;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cell = permCell(row, role);
    final (icon, color, bg, text) = switch (cell) {
      PermCell.yes => ('check', t.success, t.successSoft, WsAdminStrings.yes),
      PermCell.conditional => ('info', t.warn, t.warnSoft, WsAdminStrings.conditional),
      PermCell.no => ('x', t.ink3, t.surface2, WsAdminStrings.no),
    };
    final tappable = cell == PermCell.conditional && row.note != null;
    return Semantics(
      button: tappable,
      label: '${row.label}: $text',
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('perm-${row.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: tappable ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          alignment: Alignment.centerLeft,
          margin: const EdgeInsets.only(bottom: AppTokens.s2),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(row.label, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.3))),
              const SizedBox(width: AppTokens.s2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: color), const SizedBox(width: AppTokens.s1), Text(text, style: ts(color, AppTokens.tXs, w: FontWeight.w700))]),
              ),
            ]),
            if (open && row.note != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(row.note!, key: Key('note-${row.id}'), style: ts(t.ink2, AppTokens.tSm, h: 1.45))),
          ]),
        ),
      ),
    );
  }
}

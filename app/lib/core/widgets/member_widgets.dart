import 'package:flutter/material.dart';

import '../../l10n/role_l10n.dart';
import '../../core/models/workspace_role.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/member.dart';
import '../../l10n/l10n.dart';
import '../../l10n/member_name_l10n.dart';
import '../../l10n/admin_l10n.dart';

/// Màu nền/chữ/nền thanh của từng vai trò (ws-rchip, mb-bar).
({Color bg, Color fg, Color bar}) roleColors(AppTokens t, WorkspaceRole r) => switch (r) {
      WorkspaceRole.owner => (bg: t.accentSoft, fg: t.warn, bar: t.accent),
      WorkspaceRole.admin => (bg: t.infoSoft, fg: t.info, bar: t.info),
      WorkspaceRole.editor => (bg: t.primarySoft, fg: t.primary, bar: t.primary),
      WorkspaceRole.commenter => (bg: t.surface2, fg: t.ink2, bar: t.eventColors[3]),
      WorkspaceRole.viewer => (bg: t.surface2, fg: t.ink2, bar: t.ink3),
    };

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s4, AppTokens.s5, AppTokens.s2),
        child: Semantics(header: true, child: Text(text.toUpperCase(), style: ts(context.tokens.ink3, AppTokens.tXs, w: FontWeight.w800, ls: .6))),
      );
}

/// Thanh tỉ lệ vai trò; vai trò không được chọn mờ đi.
class RoleBar extends StatelessWidget {
  const RoleBar({super.key, required this.counts, required this.filter});
  final Map<WorkspaceRole, int> counts;
  final WorkspaceRole? filter;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ExcludeSemantics(
      child: Container(
        height: AppTokens.s3,
        margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.d6),
          child: Row(children: [
            for (final r in WorkspaceRole.values)
              if (counts[r]! > 0)
                Expanded(
                  flex: counts[r]!,
                  child: Container(
                    margin: const EdgeInsets.only(right: AppTokens.sHalf),
                    decoration: BoxDecoration(color: roleColors(t, r).bar.withValues(alpha: filter == null || filter == r ? 1 : .25), borderRadius: BorderRadius.circular(AppTokens.d3)),
                  ),
                ),
          ]),
        ),
      ),
    );
  }
}

class RoleFilterChip extends StatelessWidget {
  const RoleFilterChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: selected ? Border.all(color: t.primary) : null),
          child: Center(widthFactor: 1, child: Text(label, style: ts(selected ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600))),
        ),
      ),
    );
  }
}

/// Avatar tròn chữ cái; [online] thêm chấm xanh.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.member, this.size = 40});
  final Member member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: palette[member.colorIndex % palette.length], shape: BoxShape.circle),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(member.initial, style: ts(t.onColor, size * .42, w: FontWeight.w800, h: 1))),
        ),
        if (member.online) Positioned(right: -1, bottom: -1, child: Container(width: AppTokens.s3, height: AppTokens.s3, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle, border: Border.all(color: t.surface, width: 2)))),
      ]),
    );
  }
}

class RoleChip extends StatelessWidget {
  const RoleChip({super.key, required this.role, this.onTap, this.semanticLabel});
  final WorkspaceRole role;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = roleColors(t, role);
    final chip = Container(
      constraints: BoxConstraints(minHeight: onTap == null ? 28 : 44),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (role == WorkspaceRole.owner) ...[AppIcon.sm('crown', color: c.fg), const SizedBox(width: AppTokens.s1)],
        Flexible(child: Text(context.l10n.roleName(role), style: ts(c.fg, AppTokens.tSm, w: FontWeight.w700))),
        if (onTap != null) ...[const SizedBox(width: AppTokens.s1), AppIcon.sm('chevron_d', color: c.fg)],
      ]),
    );
    if (onTap == null) return chip;
    return Semantics(button: true, label: semanticLabel ?? context.l10n.roleName(role), child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: chip));
  }
}

/// Chữ phóng to (hơn 130%) thì huy hiệu vai trò không còn đứng cạnh tên được.
bool _chipBelow(BuildContext context) => MediaQuery.textScalerOf(context).scale(10) > 13;

class MemberRow extends StatelessWidget {
  const MemberRow({super.key, required this.member, required this.isMe, required this.canChange, required this.onChange, this.onOpen});
  final Member member;
  final bool isMe, canChange;
  final VoidCallback onChange;

  /// Mở màn chi tiết thành viên (chạm vào tên); null thì chỉ đọc.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final below = _chipBelow(context);
    final chip = RoleChip(role: member.role, onTap: canChange ? onChange : null, semanticLabel: context.l10n.withMember(member.name, context.l10n.membersPageChangeRoleOf));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s2, AppTokens.s3),
      child: Row(children: [
        MemberAvatar(member: member),
        const SizedBox(width: AppTokens.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(member.name.isEmpty ? context.l10n.membersPageNoName : member.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3))),
              if (isMe) Container(
                margin: const EdgeInsets.only(left: AppTokens.s1h),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.dPx),
                decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Text(context.l10n.membersPageMe, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700)),
              ),
            ]),
            if (member.email != null) Text(member.email!, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs, h: 1.3)),
            if (below) ...[const SizedBox(height: AppTokens.s2), chip],
          ]),
        ),
        if (!below) ...[const SizedBox(width: AppTokens.s2), chip],
      ]),),
    );
  }
}

class PendingList extends StatelessWidget {
  const PendingList({super.key, required this.items, required this.now});
  final List<PendingInvite> items;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.dPx),
        child: Column(children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
              child: Row(children: [
                Container(width: AppTokens.s10, height: AppTokens.s10, alignment: Alignment.center, decoration: BoxDecoration(color: t.surface3, shape: BoxShape.circle), child: AppIcon.sm('mail', color: t.ink2)),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(items[i].email, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                    Text(context.l10n.membersPageSentText(now.difference(items[i].sentAt)), style: ts(t.ink3, AppTokens.tXs, h: 1.3)),
                    if (_chipBelow(context)) ...[const SizedBox(height: AppTokens.s2), RoleChip(role: items[i].role)],
                  ]),
                ),
                if (!_chipBelow(context)) ...[const SizedBox(width: AppTokens.s2), RoleChip(role: items[i].role)],
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Khung xương khi đang tải.
class MembersSkeleton extends StatelessWidget {
  const MembersSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double w, double h) => Container(width: w, height: h, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.d6)));
    return Semantics(
      container: true,
      label: context.l10n.membersPageLoading,
      child: Container(
        margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(children: [
          for (var i = 0; i < 4; i++)
            Padding(
              padding: const EdgeInsets.all(AppTokens.s4),
              child: Row(children: [
                Container(width: AppTokens.s10, height: AppTokens.s10, decoration: BoxDecoration(color: t.surface3, shape: BoxShape.circle)),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(140, 16), const SizedBox(height: AppTokens.s2), bar(200, 12)])),
              ]),
            ),
        ]),
      ),
    );
  }
}

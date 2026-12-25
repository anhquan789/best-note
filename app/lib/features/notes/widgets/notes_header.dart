import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/sync_text.dart' show SyncPill, SyncPillTone;
import '../../../core/widgets/unread_badge.dart';
import '../../../data/models/folder.dart';
import '../../../data/models/tag.dart';
import '../../../l10n/l10n.dart';

const _lh = 1.45; // line-height 23.2/16 trong prototype

/// `.appbar`: cao 56, padding ngang 8; nút workspace dạng viên thuốc + 3 icon 48dp.
class NotesAppBar extends StatelessWidget {
  const NotesAppBar({super.key, required this.workspaceName, required this.workspaceInitial, required this.workspaceColor, this.onWorkspaceTap, this.unread = 0, this.unreadElsewhere = 0});
  final String workspaceName, workspaceInitial;
  final Color workspaceColor;

  /// Mở bảng chuyển không gian (SCR-WS-SWITCHER).
  final VoidCallback? onWorkspaceTap;

  /// Số thông báo chưa đọc (huy hiệu trên chuông, SCR-NOTIF-LIST) và tổng chưa đọc ở các không gian khác (huy hiệu trên nút chuyển, SCR-WS-SWITCHER).
  final int unread, unreadElsewhere;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Máy hẹp: bỏ mũi tên và khoảng hở giữa các nút để tên không gian còn đọc được.
    final narrow = MediaQuery.sizeOf(context).width < AppTokens.d360;
    final iconWidth = narrow ? AppTokens.touchMin : AppTokens.touch;
    final iconGap = narrow ? 0.0 : AppTokens.s1;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
      color: t.bg,
      child: Row(
        children: [
          Flexible(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
              button: true,
              label: unreadElsewhere > 0 ? '${context.l10n.notesSwitchWorkspace}, ${context.l10n.unreadElsewhereLabel(unreadElsewhere)}' : context.l10n.notesSwitchWorkspace,
              child: GestureDetector(
                key: const Key('workspace-chip'),
                behavior: HitTestBehavior.opaque,
                onTap: onWorkspaceTap,
                child: Stack(clipBehavior: Clip.none, children: [Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.fromLTRB(AppTokens.s1h, AppTokens.s1h, AppTokens.s3, AppTokens.s1h),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppTokens.s8,
                      height: AppTokens.s8,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: workspaceColor, borderRadius: BorderRadius.circular(AppTokens.d10)),
                      child: Text(workspaceInitial, style: TextStyle(color: t.onColor, fontSize: AppTokens.tSm, fontWeight: FontWeight.w800, height: _lh)),
                    ),
                    const SizedBox(width: AppTokens.s2),
                    Flexible(
                      child: Text(workspaceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: t.ink, fontSize: AppTokens.tBody, fontWeight: FontWeight.w600, height: _lh)),
                    ),
                    if (!narrow) ...[const SizedBox(width: AppTokens.s2), AppIcon.sm('chevron_d', color: t.ink)],
                  ],
                ),
              ),
              if (unreadElsewhere > 0) Positioned(top: -AppTokens.s1, right: -AppTokens.s1, child: UnreadBadge(key: const Key('workspace-badge'), count: unreadElsewhere)),
            ]),
            ),
            ),
            ),
          ),
          const SizedBox(width: AppTokens.s2),
          _IconBtn('search', context.l10n.notesSearch, t.ink, width: iconWidth, onTap: () => context.push('/notes/search')),
          SizedBox(width: iconGap),
          _IconBtn('bell', unread > 0 ? '${context.l10n.notesNotifications}, ${context.l10n.unreadBadgeLabel(unread)}' : context.l10n.notesNotifications, t.ink, width: iconWidth, key: const Key('bell'), badge: unread > 0 ? UnreadBadge(key: const Key('bell-badge'), count: unread) : null, onTap: () => context.push('/notifications')),
          SizedBox(width: iconGap),
          _IconBtn('more_v', context.l10n.notesMore, t.ink, width: iconWidth, onTap: () => _openMore(context)),
        ],
      ),
    );
  }
}

/// Menu "Thêm" (`#mMore`): Thư mục, Thẻ, Thùng rác, Thành viên.
/// TODO: Thành viên chưa có màn hình; hiện chỉ báo "sắp có".
Future<void> _openMore(BuildContext context) async {
  final box = context.findRenderObject() as RenderBox?;
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
  final origin = box == null ? Offset.zero : box.localToGlobal(Offset(box.size.width, box.size.height), ancestor: overlay);
  final t = context.tokens;
  final choice = await showMenu<String>(
    context: context,
    color: t.surface,
    position: RelativeRect.fromLTRB(origin.dx - 200, origin.dy, overlay.size.width - origin.dx, 0),
    items: [
      for (final (id, icon, label) in [('folders', 'folder', context.l10n.notesMenuFolders), ('tags', 'tag', context.l10n.noteViewsRuleTag), ('smart', 'filter', context.l10n.noteViewsSmartTitle), ('trash', 'trash', context.l10n.notesMenuTrash), ('members', 'users', context.l10n.notesMenuMembers)])
        PopupMenuItem<String>(
          value: id,
          height: AppTokens.touch,
          child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: AppTokens.s3), Text(label, style: TextStyle(color: t.ink, fontSize: AppTokens.tBody, fontWeight: FontWeight.w600))]),
        ),
    ],
  );
  if (!context.mounted || choice == null) return;
  if (choice == 'trash' || choice == 'folders' || choice == 'tags' || choice == 'smart') {
    context.push('/notes/$choice');
  } else {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.notesSoon)));
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn(this.icon, this.label, this.color, {super.key, required this.width, this.onTap, this.badge});
  final double width;
  final String icon, label;
  final Color color;
  final VoidCallback? onTap;

  /// Huy hiệu góc trên phải của biểu tượng (nhãn Semantics của nút đã nêu số).
  final Widget? badge;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: AppTokens.touch,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [Center(child: AppIcon(icon, color: color)), if (badge != null) Positioned(top: AppTokens.s1, right: 0, child: badge!)]),
          ),
        ),
      );
}

/// `.large-title`: 28px, w760, letter-spacing -0.02em, line-height 1.1.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s3),
        child: Text(text, style: TextStyle(color: context.tokens.ink, fontSize: AppTokens.tDisplay, fontWeight: FontWeight.w800, letterSpacing: -0.56, height: 1.1)),
      );
}

/// `.sync-row`: viên "Đã đồng bộ" + số ghi chú + nút chuyển danh sách/lưới (96dp, đẩy sang phải).
class SyncRow extends StatelessWidget {
  const SyncRow({super.key, required this.noteCount, this.pill, this.onPillTap});
  final int noteCount;

  /// Trạng thái đồng bộ; null = chưa biết, không hiện viên.
  final SyncPill? pill;
  final VoidCallback? onPillTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s3),
      child: Row(
        children: [
          Expanded(
            child: Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (pill != null) _SyncPill(pill!, onTap: onPillTap),
          Text(context.l10n.notesCount(noteCount), style: TextStyle(color: t.ink3, fontSize: AppTokens.tXs, height: _lh)),
            ]),
          ),
          const SizedBox(width: AppTokens.s2),
          Container(
            width: AppTokens.d96,
            padding: const EdgeInsets.all(AppTokens.d3),
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Row(
              children: [
                _SegBtn('list', context.l10n.noteViewsListView, on: true, t: t),
                const SizedBox(width: AppTokens.sHalf),
                _SegBtn('grid', context.l10n.notesGridView, on: false, t: t, onTap: () => context.push('/notes/gallery')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Viên trạng thái, chạm để mở trung tâm đồng bộ (vùng chạm 44, hình viên giữ cao 32).
class _SyncPill extends StatelessWidget {
  const _SyncPill(this.pill, {this.onTap});
  final SyncPill pill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (fg, bg) = switch (pill.tone) {
      SyncPillTone.ok => (t.success, t.successSoft),
      SyncPillTone.warn => (t.warn, t.warnSoft),
      SyncPillTone.danger => (t.danger, t.dangerSoft),
      SyncPillTone.busy => (t.info, t.infoSoft),
    };
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const Key('notes-sync-pill'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
          child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              constraints: const BoxConstraints(minHeight: AppTokens.s8),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: AppTokens.s2, height: AppTokens.s2, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
                const SizedBox(width: AppTokens.s1h),
                Flexible(child: Text(pill.text, style: TextStyle(color: fg, fontSize: AppTokens.tXs, fontWeight: FontWeight.w700, height: _lh))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  const _SegBtn(this.icon, this.label, {required this.on, required this.t, this.onTap});
  final String icon, label;
  final bool on;
  final AppTokens t;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: on,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
          width: AppTokens.touchMin,
          height: AppTokens.touchMin,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? t.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            boxShadow: on ? t.elev1 : null,
          ),
          child: AppIcon.sm(icon, color: on ? t.ink : t.ink2),
        ),
        ),
      );
}

/// `.scroll-x.chips-row` — Tất cả, Đã ghim, thư mục, 3 thẻ đầu.
class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.selected, required this.onSelected, this.folders = const [], this.tags = const []});
  final String selected;
  final List<Folder> folders;
  final List<Tag> tags;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final shownTags = [...tags.take(3)];
    final selectedTagId = selected.startsWith('t:') ? selected.substring(2) : null;
    Tag? extraTag;
    if (selectedTagId != null && !shownTags.any((g) => g.id == selectedTagId)) {
      for (final g in tags) {
        if (g.id == selectedTagId) extraTag = g;
      }
      if (extraTag != null) shownTags.add(extraTag);
    }
    final chips = <Widget>[
      _Chip(label: context.l10n.noteViewsGroupAll, sel: selected == 'all', onTap: () => onSelected('all')),
      _Chip(label: context.l10n.pinnedPinned, icon: 'pin', iconColor: t.ink, sel: selected == 'pin', onTap: () => onSelected('pin')),
      for (final f in folders)
        _Chip(
          label: f.name,
          icon: 'folder',
          iconColor: palette[f.colorIndex % palette.length],
          sel: selected == 'f:${f.id}',
          onTap: () => onSelected('f:${f.id}'),
        ),
      for (final g in shownTags)
        _Chip(
          label: g.name,
          tag: true,
          sel: selected == 't:${g.id}',
          onTap: () => onSelected('t:${g.id}'),
          // Thẻ đang lọc nhưng ngoài 3 chip đầu: vẫn hiện (đang chọn) kèm nút bỏ lọc để người dùng biết mình đang lọc gì.
          onClear: extraTag?.id == g.id ? () => onSelected('all') : null,
        ),
    ];
    return SizedBox(
      height: AppTokens.touchLg,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s3),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTokens.s2),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.sel, required this.onTap, this.icon, this.iconColor, this.tag = false, this.onClear});
  final String label;
  final String? icon;
  final Color? iconColor;
  final bool sel, tag;
  final VoidCallback onTap;

  /// Có thì hiện nút × bỏ lọc ở cuối chip.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = sel ? t.primary : t.ink;
    return Semantics(
      button: true,
      selected: sel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: AppTokens.touchMin,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
          decoration: BoxDecoration(
            color: sel ? t.primarySoft : t.surface2,
            borderRadius: BorderRadius.circular(AppTokens.rPill),
            border: Border.all(color: sel ? t.primary : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[AppIcon.sm(icon!, color: sel ? t.primary : iconColor), const SizedBox(width: AppTokens.s1h)],
              if (tag) Text('#', style: TextStyle(color: fg.withValues(alpha: .6), fontSize: AppTokens.tSm, fontWeight: FontWeight.w600, height: _lh)),
              Text(label, style: TextStyle(color: fg, fontSize: AppTokens.tSm, fontWeight: FontWeight.w600, height: _lh)),
              if (onClear != null)
                Semantics(
                  button: true,
                  label: context.l10n.notesClearFilter(label),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onClear,
                    child: SizedBox(width: AppTokens.d36, height: AppTokens.touchMin, child: Center(child: AppIcon.sm('x', color: fg))),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.section-h`: 12px, w700, in hoa, letter-spacing .06em.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s5, AppTokens.s4, AppTokens.s2),
        child: Text(text.toUpperCase(),
            style: TextStyle(color: context.tokens.ink3, fontSize: AppTokens.tXs, fontWeight: FontWeight.w700, letterSpacing: .72, height: _lh)),
      );
}

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../notes_data.dart';

const _lh = 1.45; // line-height 23.2/16 trong prototype

/// `.appbar`: cao 56, padding ngang 8; nút workspace dạng viên thuốc + 3 icon 48dp.
class NotesAppBar extends StatelessWidget {
  const NotesAppBar({super.key, required this.workspaceName, required this.workspaceInitial, required this.workspaceColor});
  final String workspaceName, workspaceInitial;
  final Color workspaceColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      color: t.bg,
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .62),
            child: Semantics(
              button: true,
              label: 'Chuyển không gian làm việc',
              child: Container(
                height: 44,
                padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: workspaceColor, borderRadius: BorderRadius.circular(10)),
                      child: Text(workspaceInitial, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800, height: _lh)),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(workspaceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: t.ink, fontSize: 16, fontWeight: FontWeight.w600, height: _lh)),
                    ),
                    const SizedBox(width: 8),
                    AppIcon.sm('chevron_d', color: t.ink),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          _IconBtn('search', 'Tìm kiếm', t.ink),
          const SizedBox(width: 4),
          _IconBtn('bell', 'Thông báo', t.ink),
          const SizedBox(width: 4),
          _IconBtn('more_v', 'Thêm', t.ink),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn(this.icon, this.label, this.color);
  final String icon, label;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: color))),
      );
}

/// `.large-title`: 28px, w760, letter-spacing -0.02em, line-height 1.1.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Text(text, style: TextStyle(color: context.tokens.ink, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.56, height: 1.1)),
      );
}

/// `.sync-row`: viên "Đã đồng bộ" + số ghi chú + nút chuyển danh sách/lưới (96dp, đẩy sang phải).
class SyncRow extends StatelessWidget {
  const SyncRow({super.key, required this.noteCount});
  final int noteCount;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text('Đã đồng bộ', style: TextStyle(color: t.success, fontSize: 12, fontWeight: FontWeight.w700, height: _lh)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('$noteCount ghi chú', style: TextStyle(color: t.ink3, fontSize: 12, height: _lh)),
          const Spacer(),
          Container(
            width: 96,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
            child: Row(
              children: [
                _SegBtn('list', 'Dạng danh sách', on: true, t: t),
                const SizedBox(width: 2),
                _SegBtn('grid', 'Dạng lưới', on: false, t: t),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  const _SegBtn(this.icon, this.label, {required this.on, required this.t});
  final String icon, label;
  final bool on;
  final AppTokens t;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: on,
        label: label,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? t.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: on
                ? const [
                    BoxShadow(color: Color(0x1414181C), offset: Offset(0, 1), blurRadius: 2),
                    BoxShadow(color: Color(0x0A14181C), offset: Offset(0, 1), blurRadius: 1),
                  ]
                : null,
          ),
          child: AppIcon.sm(icon, color: on ? t.ink : t.ink2),
        ),
      );
}

/// `.scroll-x.chips-row` — Tất cả, Đã ghim, thư mục, 3 thẻ đầu.
class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final chips = <Widget>[
      _Chip(label: 'Tất cả', sel: selected == 'all', onTap: () => onSelected('all')),
      _Chip(label: 'Đã ghim', icon: 'pin', iconColor: t.ink, sel: selected == 'pin', onTap: () => onSelected('pin')),
      for (final f in mockFolders)
        _Chip(
          label: f.name,
          icon: 'folder',
          iconColor: t.eventColors[f.colorIndex],
          sel: selected == 'f:${f.name}',
          onTap: () => onSelected('f:${f.name}'),
        ),
      for (final g in mockTags.take(3)) _Chip(label: g, tag: true, sel: selected == 't:$g', onTap: () => onSelected('t:$g')),
    ];
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.sel, required this.onTap, this.icon, this.iconColor, this.tag = false});
  final String label;
  final String? icon;
  final Color? iconColor;
  final bool sel, tag;
  final VoidCallback onTap;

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
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: sel ? t.primarySoft : t.surface2,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: sel ? t.primary : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[AppIcon.sm(icon!, color: sel ? t.primary : iconColor), const SizedBox(width: 6)],
              if (tag) Text('#', style: TextStyle(color: fg.withValues(alpha: .6), fontSize: 14, fontWeight: FontWeight.w600, height: _lh)),
              Text(label, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600, height: _lh)),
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
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(text.toUpperCase(),
            style: TextStyle(color: context.tokens.ink3, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .72, height: _lh)),
      );
}

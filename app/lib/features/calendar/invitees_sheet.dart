import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/text_fold.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/event_fields.dart';
import '../../data/models/member.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';

/// SCR-CAL-INVITEES — chọn người tham gia, chỉ trong [members]. Trả về mã theo thứ tự chọn (người tổ chức [meId] luôn đứng đầu); null khi hủy.
/// Chưa có kiểm tra lịch bận của prototype (cần lịch của từng người).
Future<List<String>?> showInviteesSheet(BuildContext context, {required List<Member> members, required List<String> selected, required String meId, required bool canEdit}) =>
    showEventSheet<List<String>>(context, (_) => InviteesSheet(members: members, selected: selected, meId: meId, canEdit: canEdit));

class InviteesSheet extends StatefulWidget {
  const InviteesSheet({super.key, required this.members, required this.selected, required this.meId, required this.canEdit});
  final List<Member> members;
  final List<String> selected;
  final String meId;
  final bool canEdit;

  @override
  State<InviteesSheet> createState() => _InviteesSheetState();
}

class _InviteesSheetState extends State<InviteesSheet> {
  final _q = TextEditingController();
  late List<String> _sel;

  Set<String> get _ids => {for (final m in widget.members) m.id};
  bool get _meIsMember => _ids.contains(widget.meId);

  @override
  void initState() {
    super.initState();
    final ids = _ids;
    final kept = normalizeAttendees(widget.selected).where(ids.contains).toList();
    _sel = [if (_meIsMember) widget.meId, ...kept.where((x) => x != widget.meId)];
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    if (!widget.canEdit || id == widget.meId) return;
    setState(() => _sel = _sel.contains(id) ? [for (final x in _sel) if (x != id) x] : [..._sel, id]);
  }

  void _all() {
    if (!widget.canEdit) return;
    setState(() {
      final all = [for (final m in widget.members) m.id];
      _sel = _sel.length >= all.length ? [if (_meIsMember) widget.meId] : [..._sel, for (final id in all) if (!_sel.contains(id)) id];
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final byId = {for (final m in widget.members) m.id: m};
    final nq = foldText(_q.text.trim()).text;
    final shown = [for (final m in widget.members) if (nq.isEmpty || foldText(m.name).text.contains(nq)) m];
    final allOn = _sel.length >= widget.members.length;

    Widget row(Member m) {
      final on = _sel.contains(m.id), me = m.id == widget.meId;
      return Semantics(
        button: true,
        checked: on,
        enabled: widget.canEdit && !me,
        label: m.name,
        child: GestureDetector(
          key: Key('inv-row-${m.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _toggle(m.id),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Row(children: [
              _Avatar(member: m),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                  if (me) Text(context.l10n.calInviteesOrganizer, style: ts(t.ink3, AppTokens.tXs)),
                ]),
              ),
              if (on)
                Container(
                  key: Key('inv-check-${m.id}'),
                  width: AppTokens.s6,
                  height: AppTokens.s6,
                  decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
                  child: Center(child: AppIcon.sm('check', color: t.primaryInk)),
                )
              else
                Container(width: AppTokens.s6, height: AppTokens.s6, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.ink3, width: 2))),
            ]),
          ),
        ),
      );
    }

    Widget pill(String id) {
      final m = byId[id]!;
      final removable = widget.canEdit && id != widget.meId;
      return Container(
        key: Key('inv-pill-$id'),
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        padding: EdgeInsets.only(left: AppTokens.s2, right: removable ? 0 : AppTokens.s3),
        decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _Avatar(member: m, size: 28),
          const SizedBox(width: AppTokens.s2),
          Flexible(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 140), child: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700)))),
          if (removable)
            Semantics(
              button: true,
              label: context.l10n.calInviteeRemove(m.name),
              child: GestureDetector(
                key: Key('inv-rm-$id'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _toggle(id),
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.primary))),
              ),
            ),
        ]),
      );
    }

    return SheetFrame(
      title: context.l10n.calInviteesTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!widget.canEdit) ...[NoteBox(icon: 'lock', text: context.l10n.calInviteesLocked), const SizedBox(height: AppTokens.s3)],
        if (_sel.isNotEmpty) ...[
          Wrap(spacing: 8, runSpacing: 8, children: [for (final id in _sel) pill(id)]),
          const SizedBox(height: AppTokens.s3),
        ],
        SheetField(fieldKey: const Key('inv-search'), controller: _q, hint: context.l10n.calInviteesSearch, icon: 'search', label: context.l10n.calInviteesSearch, onChanged: (_) => setState(() {})),
        if (widget.canEdit)
          Align(
            alignment: Alignment.centerRight,
            child: Semantics(
              button: true,
              child: GestureDetector(
                key: const Key('inv-all'),
                behavior: HitTestBehavior.opaque,
                onTap: _all,
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                  child: Text(allOn ? context.l10n.calInviteesNone : context.l10n.calInviteesAll, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700)),
                ),
              ),
            ),
          ),
        if (shown.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s6), child: Text(context.l10n.calInviteesEmpty, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)))
        else
          for (final m in shown) row(m),
      ]),
      actions: SheetActions(prefix: 'inv', canEdit: widget.canEdit, onDone: () => Navigator.of(context).pop(List<String>.of(_sel))),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.member, this.size = 40});
  final Member member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: palette[member.colorIndex % palette.length], shape: BoxShape.circle),
      child: Text(member.initial, style: ts(t.onColor, size * .42, w: FontWeight.w800)),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/reminders/event_reminders.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';

/// SCR-NOTIF-REMINDER — sheet chọn các lời nhắc "trước N phút" của sự kiện. Trả về danh sách chuẩn hóa (tăng dần); null khi hủy/đóng.
/// [startUtc]: giờ bắt đầu của lần xảy ra dùng để xem trước giờ nhắc; [now] để đánh dấu lần đã qua.
/// Mặc định cho sự kiện mới chọn ở Cài đặt › Lịch (Q269).
Future<List<int>?> showReminderSheet(
  BuildContext context, {
  required List<int> initial,
  required bool canEdit,
  required DateTime startUtc,
  required String viewerTz,
  required DateTime now,
  CalendarLabels labels = const CalendarLabels(Locale('vi')),
}) =>
    showEventSheet<List<int>>(context, (_) => ReminderSheet(initial: initial, canEdit: canEdit, startUtc: startUtc, viewerTz: viewerTz, now: now, labels: labels));

const _presets = [0, 5, 10, 30, 60, 1440];

class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key, required this.initial, required this.canEdit, required this.startUtc, required this.viewerTz, required this.now, required this.labels});
  final List<int> initial;
  final bool canEdit;
  final DateTime startUtc, now;
  final String viewerTz;
  final CalendarLabels labels;

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late List<int> _sel = normalizeReminders(widget.initial);
  int _n = 2, _unit = 60;

  bool get _full => _sel.length >= maxRemindersPerEvent;
  int get _maxN => maxReminderMinutes ~/ _unit;

  void _toggle(int m) {
    if (!widget.canEdit) return;
    setState(() {
      if (_sel.contains(m)) {
        _sel = [for (final x in _sel) if (x != m) x];
      } else if (!_full) {
        _sel = normalizeReminders([..._sel, m]);
      }
    });
  }

  void _setUnit(int u) {
    if (!widget.canEdit) return;
    setState(() {
      _unit = u;
      _n = _n.clamp(1, _maxN);
    });
  }

  void _add() {
    final m = (_n * _unit).clamp(0, maxReminderMinutes);
    if (!widget.canEdit || _sel.contains(m) || _full) return;
    setState(() => _sel = normalizeReminders([..._sel, m]));
  }

  String _fire(int m) {
    final w = wallTime(widget.startUtc.subtract(Duration(minutes: m)), widget.viewerTz);
    return '${widget.labels.dayMonth(w)} ${widget.labels.hm(w)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final edit = widget.canEdit;

    Widget chip(String key, String label, bool on, VoidCallback f, {bool check = false, int? m}) => Semantics(
          button: true,
          selected: on,
          enabled: edit,
          label: label,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: edit ? f : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: on ? t.primary : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Center(
                widthFactor: 1,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (check && on) ...[SizedBox(key: Key('rm-chip-check-$m'), child: AppIcon.sm('check', color: t.primaryInk)), const SizedBox(width: AppTokens.s1h)],
                  Text(label, style: ts(on ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        );

    Widget stepBtn(String key, String icon, VoidCallback f, String label) => Semantics(
          button: true,
          enabled: edit,
          label: label,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: edit ? f : null,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink))),
          ),
        );

    Widget unitBtn(String key, String label, int u) {
      final on = _unit == u;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          enabled: edit,
          label: label,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: edit ? () => _setUnit(u) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? t.primary : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Text(label, style: ts(on ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700)),
            ),
          ),
        ),
      );
    }

    Widget pill(int m) => Container(
          key: Key('rm-pill-$m'),
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          padding: EdgeInsets.only(left: AppTokens.d14, right: edit ? 0 : AppTokens.d14),
          decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(reminderLabel(m, context.l10n), style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700)),
            if (edit)
              Semantics(
                button: true,
                label: '${context.l10n.calReminderRemove} ${reminderLabel(m, context.l10n)}',
                child: GestureDetector(
                  key: Key('rm-rm-$m'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggle(m),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('x', color: t.primary))),
                ),
              ),
          ]),
        );

    Widget fireRow(int m) {
      final past = !widget.startUtc.subtract(Duration(minutes: m)).isAfter(widget.now);
      return Container(
        key: Key('rm-fire-$m'),
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(children: [
          AppIcon.sm('bell', color: past ? t.ink3 : t.primary),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Text('${reminderLabel(m, context.l10n)} · ${_fire(m)}', style: ts(past ? t.ink3 : t.ink, AppTokens.tSm))),
          if (past) Text(context.l10n.calReminderPast, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
        ]),
      );
    }

    return SheetFrame(
      title: context.l10n.calReminderTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!edit) ...[NoteBox(icon: 'lock', text: context.l10n.calReminderLocked), const SizedBox(height: AppTokens.s3)],
        Text(context.l10n.calReminderBefore, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final m in _presets) chip('rm-chip-$m', reminderLabel(m, context.l10n), _sel.contains(m), () => _toggle(m), check: true, m: m)]),
        if (edit) ...[
          const SizedBox(height: AppTokens.s3),
          Container(
            padding: const EdgeInsets.all(AppTokens.s3),
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: AppTokens.s2, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                stepBtn('rm-custom-minus', 'minus', () => setState(() => _n = (_n - 1).clamp(1, _maxN)), context.l10n.calRepeatDecrease),
                ConstrainedBox(constraints: const BoxConstraints(minWidth: AppTokens.touch), child: Center(child: Text('$_n', key: const Key('rm-custom-value'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)))),
                stepBtn('rm-custom-plus', 'plus', () => setState(() => _n = (_n + 1).clamp(1, _maxN)), context.l10n.calRepeatIncrease),
                ]),
                SizedBox(
                  width: AppTokens.d96,
                  child: KeyedSubtree(key: const Key('rm-add'), child: PillButton(label: context.l10n.calReminderAdd, kind: BtnKind.tonal, small: true, onTap: _full ? null : _add)),
                ),
              ]),
              const SizedBox(height: AppTokens.s2),
              Row(children: [
                unitBtn('rm-unit-min', context.l10n.calReminderUnitMin, 1),
                const SizedBox(width: AppTokens.s2),
                unitBtn('rm-unit-hour', context.l10n.calReminderUnitHour, 60),
                const SizedBox(width: AppTokens.s2),
                unitBtn('rm-unit-day', context.l10n.calReminderUnitDay, 1440),
              ]),
            ]),
          ),
        ],
        if (_full) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(context.l10n.calReminderLimit, key: const Key('rm-limit'), style: ts(t.ink3, AppTokens.tXs))),
        if (_sel.isNotEmpty) ...[
          const SizedBox(height: AppTokens.s3),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final m in _sel) pill(m)]),
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.calReminderPreview, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
          const SizedBox(height: AppTokens.s1),
          for (final m in _sel) fireRow(m),
        ],
        const SizedBox(height: AppTokens.s3),
        Text(context.l10n.calReminderFoot, style: ts(t.ink3, AppTokens.tXs)),
      ]),
      actions: SheetActions(prefix: 'rm', canEdit: edit, onDone: () => Navigator.of(context).pop(List<int>.of(_sel))),
    );
  }
}

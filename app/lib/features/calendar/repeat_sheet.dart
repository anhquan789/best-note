import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/repeat_draft.dart';
import 'repeat_text.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sheet_parts.dart';

/// SCR-CAL-REPEAT — sheet chọn kiểu lặp. Trả về bản nháp mới khi bấm Xong, null khi hủy hoặc đóng.
/// Người chỉ xem ([canEdit] false) thấy mọi lựa chọn bị khóa và chỉ có nút Đóng.
Future<RepeatDraft?> showRepeatSheet(
  BuildContext context, {
  required RepeatDraft initial,
  required bool canEdit,
  CalendarLabels labels = const CalendarLabels(Locale('vi')),
}) =>
    showModalBottomSheet<RepeatDraft>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: context.tokens.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: (_) => RepeatSheet(initial: initial, canEdit: canEdit, labels: labels),
    );

class RepeatSheet extends StatefulWidget {
  const RepeatSheet({super.key, required this.initial, required this.canEdit, required this.labels});
  final RepeatDraft initial;
  final bool canEdit;
  final CalendarLabels labels;

  @override
  State<RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<RepeatSheet> {
  late RepeatDraft _d = widget.initial;

  void _set(RepeatDraft d) {
    if (widget.canEdit) setState(() => _d = d);
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(context: context, initialDate: _d.endDate, firstDate: _d.startDay, lastDate: pickerLastDate);
    if (picked != null) _set(_d.withEndDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final labels = widget.labels;
    final edit = widget.canEdit;
    final raw = _d.isRaw;
    final custom = !raw && _d.option == RepeatOption.custom;
    final none = _d.option == RepeatOption.none;

    Widget stepper({required String minusKey, required String plusKey, required Widget value, required VoidCallback onMinus, required VoidCallback onPlus, Widget? tail}) {
      Widget btn(String k, String icon, VoidCallback f, String label) => Semantics(
            button: true,
            enabled: edit,
            label: label,
            child: GestureDetector(
              key: Key(k),
              behavior: HitTestBehavior.opaque,
              onTap: edit ? f : null,
              child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink))),
            ),
          );
      return Row(mainAxisSize: MainAxisSize.min, children: [
        btn(minusKey, 'minus', onMinus, context.l10n.calRepeatDecrease),
        ConstrainedBox(constraints: const BoxConstraints(minWidth: AppTokens.touch), child: Center(child: value)),
        btn(plusKey, 'plus', onPlus, context.l10n.calRepeatIncrease),
        if (tail != null) ...[const SizedBox(width: AppTokens.s2), tail],
      ]);
    }

    Widget option(RepeatOption o, String key, String title, [String? hint]) {
      final on = !raw && _d.option == o;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        enabled: edit,
        label: title,
        child: GestureDetector(
          key: Key('repeat-opt-$key'),
          behavior: HitTestBehavior.opaque,
          onTap: edit ? () => _set(_d.withOption(o)) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Row(children: [
              Container(
                key: on ? const Key('repeat-radio-on') : null,
                width: AppTokens.d22,
                height: AppTokens.d22,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? t.primary : t.ink3, width: 2)),
                child: on ? Center(child: Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle))) : null,
              ),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                  if (hint != null) Text(hint, style: ts(t.ink3, AppTokens.tSm)),
                ]),
              ),
            ]),
          ),
        ),
      );
    }

    Widget chip(String key, String label, bool on, VoidCallback f) => Semantics(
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
              child: Center(widthFactor: 1, child: Text(label, style: ts(on ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700))),
            ),
          ),
        );

    final unitLabels = {RepeatUnit.daily: context.l10n.calRepeatUnitDay, RepeatUnit.weekly: context.l10n.calRepeatUnitWeek, RepeatUnit.monthly: context.l10n.calRepeatUnitMonth};
    final occ = raw ? const <DateTime>[] : _d.nextOccurrences();

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .92),
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SheetGrabber(),
            const SizedBox(height: AppTokens.s3),
            Semantics(header: true, child: Text(context.l10n.calRepeatTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s3),
            Flexible(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    key: const Key('repeat-sentence'),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
                    decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
                    child: Row(children: [
                      AppIcon.sm('repeat', color: t.primary),
                      const SizedBox(width: AppTokens.s3),
                      Expanded(child: Semantics(liveRegion: true, child: Text(repeatSentence(_d, labels), style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700)))),
                    ]),
                  ),
                  if (!edit) ...[const SizedBox(height: AppTokens.s3), NoteBox(icon: 'lock', text: context.l10n.calRepeatLocked)],
                  if (raw) ...[const SizedBox(height: AppTokens.s3), NoteBox(icon: 'info', text: context.l10n.calRepeatRawKept)],
                  const SizedBox(height: AppTokens.s2),
                  option(RepeatOption.none, 'none', context.l10n.calRepeatNone),
                  option(RepeatOption.daily, 'daily', context.l10n.calRepeatDaily),
                  option(RepeatOption.weekly, 'weekly', context.l10n.calRepeatWeekly, context.l10n.calRepeatOnWeekday(labels.dowLong(_d.startDay.weekday))),
                  option(RepeatOption.monthly, 'monthly', context.l10n.calRepeatMonthly, context.l10n.calRepeatOnDay(_d.startDay.day)),
                  option(RepeatOption.custom, 'custom', context.l10n.calRepeatCustom, context.l10n.calRepeatCustomHint),
                  if (custom)
                    Container(
                      key: const Key('repeat-custom-panel'),
                      margin: const EdgeInsets.only(top: AppTokens.s2),
                      padding: const EdgeInsets.all(AppTokens.s4),
                      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: AppTokens.s2, children: [
                          Text(context.l10n.calRepeatEvery, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                          stepper(
                            minusKey: 'repeat-interval-minus',
                            plusKey: 'repeat-interval-plus',
                            value: Text('${_d.interval}', key: const Key('repeat-interval-value'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
                            onMinus: () => _set(_d.withInterval(_d.interval - 1)),
                            onPlus: () => _set(_d.withInterval(_d.interval + 1)),
                          ),
                        ]),
                        const SizedBox(height: AppTokens.s2),
                        Row(children: [
                          for (final u in RepeatUnit.values) ...[
                            if (u != RepeatUnit.daily) const SizedBox(width: AppTokens.s2),
                            Expanded(child: _Seg(key: Key('repeat-unit-${u.name}'), label: unitLabels[u]!, on: _d.unit == u, enabled: edit, onTap: () => _set(_d.withUnit(u)))),
                          ],
                        ]),
                        if (_d.unit == RepeatUnit.weekly) ...[
                          const SizedBox(height: AppTokens.s3),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            for (var w = 1; w <= 7; w++) chip('repeat-day-$w', labels.dowShort(w), _d.days.contains(w), () => _set(_d.toggleDay(w))),
                          ]),
                        ],
                      ]),
                    ),
                  if (!raw) ...[
                    const SizedBox(height: AppTokens.s4),
                    Text(context.l10n.calRepeatEnds, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
                    const SizedBox(height: AppTokens.s2),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      chip('repeat-end-never', context.l10n.calRepeatEndNever, _d.end == RepeatEnd.never, () => _set(_d.withEnd(RepeatEnd.never))),
                      chip('repeat-end-date', context.l10n.calRepeatEndDate, _d.end == RepeatEnd.date, () => _set(_d.withEnd(RepeatEnd.date))),
                      chip('repeat-end-count', context.l10n.calRepeatEndCount, _d.end == RepeatEnd.count, () => _set(_d.withEnd(RepeatEnd.count))),
                    ]),
                    if (!none && _d.end == RepeatEnd.date) ...[
                      const SizedBox(height: AppTokens.s2),
                      Semantics(
                        button: true,
                        enabled: edit,
                        label: context.l10n.calRepeatEndDateField,
                        child: GestureDetector(
                          key: const Key('repeat-end-date-pick'),
                          behavior: HitTestBehavior.opaque,
                          onTap: edit ? _pickEndDate : null,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: AppTokens.touch),
                            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                            alignment: Alignment.centerLeft,
                            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
                            child: Text(labels.fullDate(_d.endDate), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTokens.s2),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        chip('repeat-quick-month1', context.l10n.calRepeatPlus1Month, false, () => _set(_d.withEndQuick(EndQuick.month1))),
                        chip('repeat-quick-month3', context.l10n.calRepeatPlus3Months, false, () => _set(_d.withEndQuick(EndQuick.month3))),
                        chip('repeat-quick-yearEnd', context.l10n.calRepeatYearEnd, false, () => _set(_d.withEndQuick(EndQuick.yearEnd))),
                      ]),
                    ],
                    if (!none && _d.end == RepeatEnd.count) ...[
                      const SizedBox(height: AppTokens.s2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s1),
                        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                        child: stepper(
                          minusKey: 'repeat-count-minus',
                          plusKey: 'repeat-count-plus',
                          value: Text('${_d.count}', key: const Key('repeat-count-value'), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
                          onMinus: () => _set(_d.withCount(_d.count - 1)),
                          onPlus: () => _set(_d.withCount(_d.count + 1)),
                          tail: Flexible(child: Text(context.l10n.calRepeatTimes, style: ts(t.ink3, AppTokens.tSm))),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTokens.s4),
                    Text(context.l10n.calRepeatNext, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
                    const SizedBox(height: AppTokens.s2),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        for (final (i, x) in occ.indexed)
                          Container(
                            key: Key('repeat-preview-$i'),
                            constraints: const BoxConstraints(minHeight: AppTokens.touch),
                            margin: const EdgeInsets.only(right: AppTokens.s2),
                            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1),
                            decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(labels.dowShort(x.weekday), style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700, h: 1.2)),
                              Text(labels.dayMonth(x), style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700, h: 1.2)),
                            ]),
                          ),
                      ]),
                    ),
                  ],
                ]),
              ),
            ),
            const SizedBox(height: AppTokens.s4),
            if (edit)
              Row(children: [
                Expanded(child: KeyedSubtree(key: const Key('repeat-cancel'), child: PillButton(label: context.l10n.calCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: KeyedSubtree(key: const Key('repeat-done'), child: PillButton(label: context.l10n.calRepeatDone, leading: 'check', onTap: () => Navigator.of(context).pop(_d)))),
              ])
            else
              KeyedSubtree(key: const Key('repeat-close'), child: PillButton(label: context.l10n.calClose, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop())),
          ]),
        ),
      ),
    );
  }
}

class _Seg extends StatelessWidget {
  const _Seg({super.key, required this.label, required this.on, required this.enabled, required this.onTap});
  final String label;
  final bool on, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: on ? t.primary : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Text(label, style: ts(on ? t.primaryInk : t.ink, AppTokens.tSm, w: FontWeight.w700)),
        ),
      ),
    );
  }
}

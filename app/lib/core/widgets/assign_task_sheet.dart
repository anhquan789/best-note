import '../../l10n/formats.dart';
import 'package:flutter/material.dart';

import '../../data/models/member.dart';
import '../theme/tokens.dart';
import '../utils/calendar_dates.dart';
import '../utils/calendar_labels.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import 'sheet_parts.dart';
import '../../l10n/l10n.dart';

/// Kết quả sheet giao việc: người nhận ('' = chưa giao), ngày hạn và giờ hạn (phút trong ngày; null = chỉ có ngày).
class AssignResult {
  const AssignResult({required this.assigneeId, required this.due, this.timeMinutes, this.remindMinutes, this.remindChosen = false});
  final String assigneeId;
  final DateTime due;
  final int? timeMinutes;

  /// Mức nhắc người dùng chọn (phút trước hạn; null = không nhắc). Chỉ có nghĩa khi [remindChosen] (sheet có hiện phần nhắc).
  final int? remindMinutes;
  final bool remindChosen;
}

/// SCR-DAY-ASSIGN — giao việc và đặt hạn cho một việc trong ghi chú. Trả về lựa chọn; null khi hủy/đóng.
Future<AssignResult?> showAssignTaskSheet(
  BuildContext context, {
  required String taskTitle,
  required List<Member> members,
  required String initialAssignee,
  required DateTime initialDue,
  int? initialTimeMinutes,
  required DateTime today,
  required bool canEdit,
  CalendarLabels labels = const CalendarLabels(Locale('vi')),
  bool remindAvailable = false,
  int? initialRemind,
}) =>
    showEventSheet<AssignResult>(context, (_) => AssignTaskSheet(taskTitle: taskTitle, members: members, initialAssignee: initialAssignee, initialDue: initialDue, initialTimeMinutes: initialTimeMinutes, today: today, canEdit: canEdit, labels: labels, remindAvailable: remindAvailable, initialRemind: initialRemind));

class AssignTaskSheet extends StatefulWidget {
  const AssignTaskSheet({super.key, required this.taskTitle, required this.members, required this.initialAssignee, required this.initialDue, required this.initialTimeMinutes, required this.today, required this.canEdit, required this.labels, this.remindAvailable = false, this.initialRemind});
  final String taskTitle, initialAssignee;
  final List<Member> members;
  final DateTime initialDue, today;
  final int? initialTimeMinutes;
  final bool canEdit;
  final CalendarLabels labels;

  /// Có hiện phần "Nhắc việc" không (false khi nhắc chưa khả dụng ở bản này) và mức nhắc đang có.
  final bool remindAvailable;
  final int? initialRemind;

  @override
  State<AssignTaskSheet> createState() => _AssignTaskSheetState();
}

class _AssignTaskSheetState extends State<AssignTaskSheet> {
  late String _assignee = widget.members.any((m) => m.id == widget.initialAssignee) ? widget.initialAssignee : '';
  late DateTime _due = DateTime(widget.initialDue.year, widget.initialDue.month, widget.initialDue.day);
  late int? _time = widget.initialTimeMinutes;
  late int? _remind = widget.initialRemind;

  DateTime _plus(int days) => DateTime(widget.today.year, widget.today.month, widget.today.day + days);

  Future<void> _pickDate() async {
    final p = await showDatePicker(context: context, initialDate: _due, firstDate: pickerFirstDate, lastDate: pickerLastDate);
    if (p != null) setState(() => _due = DateTime(p.year, p.month, p.day));
  }

  Future<void> _pickTime() async {
    final cur = _time ?? 540;
    final p = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60),
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (p != null) setState(() => _time = p.hour * 60 + p.minute);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final edit = widget.canEdit;

    Widget radio(bool on) => Container(
          key: on ? const Key('as-radio-on') : null,
          width: AppTokens.d22,
          height: AppTokens.d22,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? t.primary : t.ink3, width: 2)),
          child: on ? Center(child: Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle))) : null,
        );

    Widget assignee(String key, String id, String name, {Widget? leading}) {
      final on = _assignee == id;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        enabled: edit,
        label: name,
        child: GestureDetector(
          key: Key(key),
          behavior: HitTestBehavior.opaque,
          onTap: edit ? () => setState(() => _assignee = id) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Row(children: [
              ?leading,
              if (leading != null) const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
              radio(on),
            ]),
          ),
        ),
      );
    }

    Widget chip(String key, String label, VoidCallback f) => Semantics(
          button: true,
          enabled: edit,
          label: label,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: edit ? f : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Center(widthFactor: 1, child: Text(label, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700))),
            ),
          ),
        );

    Widget field(String key, String text, VoidCallback f, {String? label}) => Semantics(
          button: true,
          enabled: edit,
          label: label ?? text,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: edit ? f : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
              child: Text(text, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
            ),
          ),
        );

    Widget remindChip(String key, String label, int? minutes) {
      final on = _remind == minutes;
      return Semantics(
        button: true,
        selected: on,
        enabled: edit,
        label: label,
        excludeSemantics: true, onTap: edit ? () => setState(() => _remind = minutes) : null,
        child: GestureDetector(
          key: Key(key),
          behavior: HitTestBehavior.opaque,
          onTap: edit ? () => setState(() => _remind = minutes) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary) : null),
            child: Center(widthFactor: 1, child: Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700))),
          ),
        ),
      );
    }

    final hm = _time == null ? '' : formatClock(context.l10n.localeName, _time! ~/ 60, _time! % 60);
    return SheetFrame(
      title: context.l10n.sheetAssignTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!edit) ...[NoteBox(icon: 'lock', text: context.l10n.sheetAssignLocked), const SizedBox(height: AppTokens.s3)],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(children: [AppIcon.sm('checklist', color: t.ink2), const SizedBox(width: AppTokens.s3), Expanded(child: Text(widget.taskTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)))]),
        ),
        const SizedBox(height: AppTokens.s4),
        Text(context.l10n.sheetAssignTo, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        assignee('as-assignee-none', '', context.l10n.sheetAssignNone, leading: Container(width: AppTokens.s10, height: AppTokens.s10, decoration: BoxDecoration(color: t.surface3, shape: BoxShape.circle), child: Center(child: AppIcon.sm('user', color: t.ink2)))),
        for (final m in widget.members) assignee('as-assignee-${m.id}', m.id, m.name, leading: SheetAvatar(initial: m.initial, colorIndex: m.colorIndex)),
        const SizedBox(height: AppTokens.s3),
        Text(context.l10n.sheetAssignDue, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
        const SizedBox(height: AppTokens.s2),
        field('as-due', widget.labels.dayLabel(_due), _pickDate),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: 8, runSpacing: 8, children: [
          chip('as-quick-today', context.l10n.sheetAssignToday, () => setState(() => _due = _plus(0))),
          chip('as-quick-tomorrow', context.l10n.sheetAssignTomorrow, () => setState(() => _due = _plus(1))),
          chip('as-quick-nextweek', context.l10n.sheetAssignNextWeek, () => setState(() => _due = _plus(7))),
        ]),
        const SizedBox(height: AppTokens.s3),
        Row(children: [
          Expanded(
            child: Semantics(
              toggled: _time != null,
              enabled: edit,
              label: context.l10n.sheetAssignTime,
              child: GestureDetector(
                key: const Key('as-time-toggle'),
                behavior: HitTestBehavior.opaque,
                onTap: edit ? () => setState(() => _time = _time == null ? 540 : null) : null,
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  child: Row(children: [Expanded(child: Text(context.l10n.sheetAssignTime, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))), ExcludeSemantics(child: IgnorePointer(child: Switch(value: _time != null, onChanged: (_) {})))]),
                ),
              ),
            ),
          ),
        ]),
        if (_time != null) ...[const SizedBox(height: AppTokens.s2), field('as-time', hm, _pickTime, label: '${context.l10n.sheetAssignTime} $hm')],
        if (widget.remindAvailable) ...[
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.sheetRemindTitle, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: 8, runSpacing: 8, children: [
            remindChip('as-remind-none', context.l10n.sheetRemindNone, null),
            remindChip('as-remind-0', context.l10n.sheetRemindAtDue, 0),
            remindChip('as-remind-15', context.l10n.sheetRemind15, 15),
            remindChip('as-remind-60', context.l10n.sheetRemind60, 60),
          ]),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.sheetRemindNote, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
        ],
      ]),
      actions: SheetActions(prefix: 'as', canEdit: edit, onDone: () => Navigator.of(context).pop(AssignResult(assigneeId: _assignee, due: _due, timeMinutes: _time, remindMinutes: _remind, remindChosen: widget.remindAvailable))),
    );
  }
}

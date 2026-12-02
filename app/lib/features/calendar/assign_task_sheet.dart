import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/member.dart';
import 'calendar_strings.dart';
import 'sheet_parts.dart';

/// Kết quả sheet giao việc: người nhận ('' = chưa giao), ngày hạn và giờ hạn (phút trong ngày; null = chỉ có ngày).
class AssignResult {
  const AssignResult({required this.assigneeId, required this.due, this.timeMinutes});
  final String assigneeId;
  final DateTime due;
  final int? timeMinutes;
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
}) =>
    showEventSheet<AssignResult>(context, (_) => AssignTaskSheet(taskTitle: taskTitle, members: members, initialAssignee: initialAssignee, initialDue: initialDue, initialTimeMinutes: initialTimeMinutes, today: today, canEdit: canEdit, labels: labels));

class AssignTaskSheet extends StatefulWidget {
  const AssignTaskSheet({super.key, required this.taskTitle, required this.members, required this.initialAssignee, required this.initialDue, required this.initialTimeMinutes, required this.today, required this.canEdit, required this.labels});
  final String taskTitle, initialAssignee;
  final List<Member> members;
  final DateTime initialDue, today;
  final int? initialTimeMinutes;
  final bool canEdit;
  final CalendarLabels labels;

  @override
  State<AssignTaskSheet> createState() => _AssignTaskSheetState();
}

class _AssignTaskSheetState extends State<AssignTaskSheet> {
  late String _assignee = widget.members.any((m) => m.id == widget.initialAssignee) ? widget.initialAssignee : '';
  late DateTime _due = DateTime(widget.initialDue.year, widget.initialDue.month, widget.initialDue.day);
  late int? _time = widget.initialTimeMinutes;

  DateTime _plus(int days) => DateTime(widget.today.year, widget.today.month, widget.today.day + days);

  Future<void> _pickDate() async {
    final p = await showDatePicker(context: context, initialDate: _due, firstDate: DateTime(2000), lastDate: DateTime(2100));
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
          width: 22,
          height: 22,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? t.primary : t.ink3, width: 2)),
          child: on ? Center(child: Container(width: 10, height: 10, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle))) : null,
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
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              ?leading,
              if (leading != null) const SizedBox(width: 12),
              Expanded(child: Text(name, style: ts(t.ink, 16, w: FontWeight.w600))),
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Center(widthFactor: 1, child: Text(label, style: ts(t.ink, 14, w: FontWeight.w700))),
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
              child: Text(text, style: ts(t.ink, 16, w: FontWeight.w600)),
            ),
          ),
        );

    final hm = _time == null ? '' : '${(_time! ~/ 60).toString().padLeft(2, '0')}:${(_time! % 60).toString().padLeft(2, '0')}';
    return SheetFrame(
      title: CalendarStrings.assignTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!edit) ...[const NoteBox(icon: 'lock', text: CalendarStrings.assignLocked), const SizedBox(height: 12)],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(children: [AppIcon.sm('checklist', color: t.ink2), const SizedBox(width: 12), Expanded(child: Text(widget.taskTitle, style: ts(t.ink, 16, w: FontWeight.w700)))]),
        ),
        const SizedBox(height: 16),
        Text(CalendarStrings.assignTo, style: ts(t.ink2, 14, w: FontWeight.w600)),
        assignee('as-assignee-none', '', CalendarStrings.assignNone, leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: t.surface3, shape: BoxShape.circle), child: Center(child: AppIcon.sm('user', color: t.ink2)))),
        for (final m in widget.members) assignee('as-assignee-${m.id}', m.id, m.name, leading: SheetAvatar(initial: m.initial, colorIndex: m.colorIndex)),
        const SizedBox(height: 12),
        Text(CalendarStrings.assignDue, style: ts(t.ink2, 14, w: FontWeight.w600)),
        const SizedBox(height: 8),
        field('as-due', widget.labels.dayLabel(_due), _pickDate),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          chip('as-quick-today', CalendarStrings.assignToday, () => setState(() => _due = _plus(0))),
          chip('as-quick-tomorrow', CalendarStrings.assignTomorrow, () => setState(() => _due = _plus(1))),
          chip('as-quick-nextweek', CalendarStrings.assignNextWeek, () => setState(() => _due = _plus(7))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Semantics(
              toggled: _time != null,
              enabled: edit,
              label: CalendarStrings.assignTime,
              child: GestureDetector(
                key: const Key('as-time-toggle'),
                behavior: HitTestBehavior.opaque,
                onTap: edit ? () => setState(() => _time = _time == null ? 540 : null) : null,
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  child: Row(children: [Expanded(child: Text(CalendarStrings.assignTime, style: ts(t.ink, 16, w: FontWeight.w600))), ExcludeSemantics(child: IgnorePointer(child: Switch(value: _time != null, onChanged: (_) {})))]),
                ),
              ),
            ),
          ),
        ]),
        if (_time != null) ...[const SizedBox(height: 8), field('as-time', hm, _pickTime, label: '${CalendarStrings.assignTime} $hm')],
      ]),
      actions: SheetActions(prefix: 'as', canEdit: edit, onDone: () => Navigator.of(context).pop(AssignResult(assigneeId: _assignee, due: _due, timeMinutes: _time))),
    );
  }
}

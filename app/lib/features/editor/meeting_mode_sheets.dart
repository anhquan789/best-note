import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/models/member.dart';
import 'meeting_mode_strings.dart';

/// Ô chọn dạng chip dùng chung trong các sheet của chế độ họp và chữ thành sự kiện.
class ChoiceChipBox extends StatelessWidget {
  const ChoiceChipBox({super.key, required this.label, required this.selected, required this.onTap});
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
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
          decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: selected ? Border.all(color: t.primary) : null),
          child: Center(widthFactor: 1, child: Text(label, style: ts(selected ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600))),
        ),
      ),
    );
  }
}

/// Ô nhập nhiều dòng của sheet.
class SheetTextBox extends StatelessWidget {
  const SheetTextBox({super.key, required this.fieldKey, required this.controller, required this.hint, required this.label, this.onChanged, this.error});
  final Key fieldKey;
  final TextEditingController controller;
  final String hint, label;
  final ValueChanged<String>? onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: error == null ? t.line : t.danger, width: AppTokens.strokeStrong)),
        child: Semantics(
          label: label,
          child: TextField(key: fieldKey, controller: controller, onChanged: onChanged, minLines: 1, maxLines: 4, style: ts(t.ink, AppTokens.tBody), decoration: InputDecoration.collapsed(hintText: hint, hintStyle: ts(t.ink3, AppTokens.tBody))),
        ),
      ),
      if (error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(error!, style: ts(t.danger, AppTokens.tXs))),
    ]);
  }
}

Widget _actions(BuildContext context, {required String prefix, required String doneLabel, required VoidCallback? onDone}) => Row(children: [
      Expanded(child: KeyedSubtree(key: Key('$prefix-cancel'), child: PillButton(label: MeetingModeStrings.cancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
      const SizedBox(width: AppTokens.s2),
      Expanded(child: KeyedSubtree(key: Key('$prefix-done'), child: PillButton(label: doneLabel, leading: 'check', onTap: onDone))),
    ]);

/// Sheet ghi quyết định: trả chữ đã cắt khoảng trắng, null khi hủy.
Future<String?> showMeetingDecisionSheet(BuildContext context) => showEventSheet<String>(context, (_) => const _DecisionSheet());

class _DecisionSheet extends StatefulWidget {
  const _DecisionSheet();
  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<_DecisionSheet> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
        title: MeetingModeStrings.decisionTitle,
        body: SheetTextBox(fieldKey: const Key('meeting-decision-field'), controller: _c, hint: MeetingModeStrings.decisionHint, label: MeetingModeStrings.decisionField, onChanged: (_) => setState(() {})),
        actions: _actions(context, prefix: 'meeting-decision', doneLabel: MeetingModeStrings.record, onDone: _c.text.trim().isEmpty ? null : () => Navigator.of(context).pop(_c.text.trim())),
      );
}

class MeetingTaskInput {
  const MeetingTaskInput({required this.text, required this.assignee, required this.due});
  final String text, assignee;
  final DateTime? due;
}

/// Sheet thêm việc: nội dung, giao cho ai, hạn. [today] là ngày hôm nay (00:00).
Future<MeetingTaskInput?> showMeetingTaskSheet(BuildContext context, {required List<Member> members, required DateTime today}) => showEventSheet<MeetingTaskInput>(context, (_) => _TaskSheet(members: members, today: today));

class _TaskSheet extends StatefulWidget {
  const _TaskSheet({required this.members, required this.today});
  final List<Member> members;
  final DateTime today;
  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  final _c = TextEditingController();
  Member? _who;
  int? _dueDays;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget label(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2), child: Text(s, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)));
    final dues = [(null, MeetingModeStrings.noDue, 'none'), (0, MeetingModeStrings.today, 'today'), (1, MeetingModeStrings.tomorrow, 'tomorrow'), (7, MeetingModeStrings.inAWeek, 'week')];
    return SheetFrame(
      title: MeetingModeStrings.taskTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SheetTextBox(fieldKey: const Key('meeting-task-field'), controller: _c, hint: MeetingModeStrings.taskHint, label: MeetingModeStrings.taskField, onChanged: (_) => setState(() {})),
        label(MeetingModeStrings.assignTo),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          KeyedSubtree(key: const Key('meeting-assignee-none'), child: ChoiceChipBox(label: MeetingModeStrings.nobody, selected: _who == null, onTap: () => setState(() => _who = null))),
          for (final m in widget.members) KeyedSubtree(key: Key('meeting-assignee-${m.id}'), child: ChoiceChipBox(label: m.name, selected: _who?.id == m.id, onTap: () => setState(() => _who = m))),
        ]),
        label(MeetingModeStrings.due),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final (days, text, k) in dues) KeyedSubtree(key: Key('meeting-due-$k'), child: ChoiceChipBox(label: text, selected: _dueDays == days, onTap: () => setState(() => _dueDays = days))),
        ]),
      ]),
      actions: _actions(context,
          prefix: 'meeting-task',
          doneLabel: MeetingModeStrings.addTask,
          onDone: _c.text.trim().isEmpty ? null : () => Navigator.of(context).pop(MeetingTaskInput(text: _c.text.trim(), assignee: _who?.name ?? '', due: _dueDays == null ? null : widget.today.add(Duration(days: _dueDays!))))),
    );
  }
}

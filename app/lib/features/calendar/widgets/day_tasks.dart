import '../../../core/widgets/busy_lock.dart';
import '../../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import '../../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_state.dart';
import '../../../core/state/haptics.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/calendar_labels.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/day_task.dart';
import '../../../data/providers/tasks_providers.dart';
import '../../../data/repositories/tasks_repository.dart';
import '../../../l10n/l10n.dart';
import '../calendar_l10n.dart';
import '../../../core/widgets/sheet_parts.dart';
import '../time_sheet.dart';
import 'task_edit_sheet.dart';
import 'time_slots.dart';

/// Một dòng việc (tích xong, tên, nút đặt giờ), sheet đặt giờ và sheet thêm việc của trang ngày.
class TaskLine extends ConsumerWidget {
  const TaskLine({super.key, required this.task, required this.labels, required this.canEdit, this.overdue = false, this.compact = false});
  final DayTask task;
  final CalendarLabels labels;
  final bool canEdit, overdue, compact;

  Future<void> _run(BuildContext context, WidgetRef ref, Future<Object?> Function() op) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await op();
    } on TaskException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.isConflict ? l10n.calConflictUpdated(l10n.errMsg(e.message)) : l10n.errMsg(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final notifier = ref.read(tasksProvider.notifier);
    final tz = ref.watch(viewerTzProvider);
    final time = task.minutesIn(tz);
    final saving = ref.watch(taskSavingProvider.select((s) => s.contains(task.id)));
    return Container(
      constraints: const BoxConstraints(minHeight: AppTokens.touch),
      padding: EdgeInsets.only(right: compact ? AppTokens.s2 : 0),
      child: Row(children: [
        Semantics(
          key: Key('task-check-${task.id}'),
          button: true,
          checked: task.done,
          enabled: canEdit && !saving,
          label: '${task.done ? context.l10n.dayTaskDone(task.title) : context.l10n.dayTaskOpen(task.title)}. ${context.l10n.dayChecked(task.done)}${saving ? '. ${context.l10n.daySaving}' : ''}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canEdit && !saving
                ? () {
                    ref.read(hapticsProvider).select();
                    _run(context, ref, () => notifier.toggleDone(task.id));
                  }
                : null,
            child: SizedBox(
              width: AppTokens.touch,
              height: AppTokens.touch,
              child: Center(
                child: saving
                    ? SizedBox(key: Key('task-saving-${task.id}'), width: AppTokens.s6, height: AppTokens.s6, child: Padding(padding: const EdgeInsets.all(AppTokens.s1), child: CircularProgressIndicator(strokeWidth: AppTokens.strokeStrong, color: t.primary)))
                    : Container(
                        width: AppTokens.s6,
                        height: AppTokens.s6,
                        decoration: BoxDecoration(color: task.done ? t.primary : null, shape: BoxShape.circle, border: Border.all(color: task.done ? t.primary : t.ink3, width: 2)),
                        child: task.done ? AppIcon('check', size: 16, color: t.primaryInk) : null,
                      ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            button: canEdit,
            child: GestureDetector(
              key: canEdit ? Key('task-open-${task.id}') : null,
              behavior: HitTestBehavior.opaque,
              onTap: canEdit && !saving ? () => showTaskEditSheet(context, task) : null,
              child: Container(
                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
                alignment: Alignment.centerLeft,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(task.title, style: ts(task.done ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.3).copyWith(decoration: task.done ? TextDecoration.lineThrough : null)),
                  if (overdue) Text(labels.dayLabel(task.dayIn(tz)), style: ts(t.danger, AppTokens.tXs)),
                ]),
              ),
            ),
          ),
        ),
        // Chỉ đọc: giờ đã đặt vẫn hiện (không màu nút); chưa có giờ thì không mời đặt.
        if (time != null || (!compact && canEdit))
          Semantics(
            button: canEdit,
            label: time != null ? labels.hm(DateTime(2000, 1, 1, time ~/ 60, time % 60)) : context.l10n.daySetTime,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canEdit ? () => showTaskTimeSheet(context, task) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    AppIcon.sm('clock', color: canEdit ? t.primary : t.ink3),
                    const SizedBox(width: AppTokens.s1),
                    Text(time != null ? labels.hm(DateTime(2000, 1, 1, time ~/ 60, time % 60)) : context.l10n.daySetTime, style: ts(canEdit ? t.primary : t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

Future<void> showTaskTimeSheet(BuildContext context, DayTask task) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
    builder: (_) => UncontrolledProviderScope(container: container, child: _TimeSheet(task: task, messenger: ScaffoldMessenger.of(context))),
  );
}

class _TimeSheet extends ConsumerWidget {
  const _TimeSheet({required this.task, required this.messenger});
  final DayTask task;
  final ScaffoldMessengerState messenger;

  Future<void> _other(BuildContext context, WidgetRef ref, int? current) async {
    final tz = ref.read(viewerTzProvider);
    final m = await showClockSheet(context, initial: current ?? 9 * 60, day: task.dayIn(tz), zone: tz);
    if (m != null && context.mounted) await _pick(context, ref, m);
  }

  Future<void> _pick(BuildContext context, WidgetRef ref, int? minutes) async {
    Navigator.of(context).pop();
    final l10n = context.l10n;
    try {
      await ref.read(tasksProvider.notifier).setTime(task.id, minutes);
    } on TaskException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final cur = task.minutesIn(ref.watch(viewerTzProvider));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SheetGrabber(),
        const SizedBox(height: AppTokens.s3),
        Semantics(header: true, child: Text(context.l10n.daySetTimeTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: AppTokens.s1),
        Text(task.title, style: ts(t.ink3, AppTokens.tSm)),
        const SizedBox(height: AppTokens.s3),
        TimeSlots(current: cur, labels: labels, onPick: (m) => _pick(context, ref, m), onOther: () => _other(context, ref, cur)),
        const SizedBox(height: AppTokens.s3),
        PillButton(label: context.l10n.dayRemoveTime, kind: BtnKind.text, onTap: () => _pick(context, ref, null)),
      ]),
    );
  }
}

Future<void> showAddTask(BuildContext context, DateTime day) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
    builder: (_) => UncontrolledProviderScope(container: container, child: _AddTaskSheet(day: day)),
  );
}

class _AddTaskSheet extends ConsumerStatefulWidget {
  const _AddTaskSheet({required this.day});
  final DateTime day;

  @override
  ConsumerState<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<_AddTaskSheet> with CloseWhenShown {
  final _ctrl = TextEditingController();
  // Một mã cho mỗi lần soạn: bấm Thêm lại sau lỗi mạng gửi cùng mã nên không tạo trùng.
  late final String _id = ref.read(taskIdProvider)();
  bool _busy = false;
  String? _error;
  int? _time;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() => _error = null));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final err = validateTaskTitle(_ctrl.text);
    if (err != null) {
      setState(() => _error = context.l10n.errMsg(err));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final haptics = ref.read(hapticsProvider);
    try {
      await ref.read(tasksProvider.notifier).create(_ctrl.text, widget.day, id: _id, timeMinutes: _time);
      haptics.success();
      closeWhenShown();
    } on TaskException catch (e) {
      if (!mounted || isClosed(context)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
      } else {
        setState(() {
          _busy = false;
          _error = context.l10n.errMsg(e.message);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.paddingOf(context).bottom),
        child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SheetGrabber(),
          const SizedBox(height: AppTokens.s3),
          Semantics(header: true, child: Text(context.l10n.dayAddTaskTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s1),
          Text(context.l10n.dayAddTaskFor(labels.dayLabel(widget.day)), style: ts(t.ink3, AppTokens.tSm)),
          const SizedBox(height: AppTokens.s3),
          Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: _error == null ? t.line : t.danger, width: 1.5)),
            alignment: Alignment.centerLeft,
            child: TextField(
              controller: _ctrl,
              readOnly: _busy,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: ts(t.ink, AppTokens.tBody),
              decoration: InputDecoration.collapsed(hintText: context.l10n.dayTaskHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
            ),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(_error!, style: ts(t.danger, AppTokens.tXs))),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, crossAxisAlignment: WrapCrossAlignment.center, children: [
            PillButton(
              label: _time == null ? context.l10n.dayOtherTime : labels.hm(DateTime(2000, 1, 1, _time! ~/ 60, _time! % 60)),
              kind: BtnKind.tonal,
              leading: 'clock',
              expand: false,
              onTap: _busy
                  ? null
                  : () async {
                      final m = await showClockSheet(context, initial: _time ?? 9 * 60, day: widget.day, zone: ref.read(viewerTzProvider));
                      if (m != null && mounted) setState(() => _time = m);
                    },
            ),
            if (_time != null) PillButton(label: context.l10n.dayRemoveTime, kind: BtnKind.text, expand: false, onTap: () => setState(() => _time = null)),
          ]),
          const SizedBox(height: AppTokens.s4),
          PillButton(label: _busy ? '…' : context.l10n.dayAdd, leading: _busy ? null : 'plus', onTap: _busy ? null : _submit),
        ])),
      ),
    );
  }
}

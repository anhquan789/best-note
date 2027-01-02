import '../../../core/widgets/busy_lock.dart';
import '../../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/sheet_parts.dart';
import '../../../data/models/day_task.dart';
import '../../../data/providers/reminder_providers.dart' show remindersAvailableProvider;
import '../../../data/providers/tasks_providers.dart';
import '../../../data/repositories/tasks_repository.dart';
import '../../../l10n/error_l10n.dart';
import '../../../l10n/l10n.dart';
import '../../../core/utils/calendar_dates.dart';
import '../time_sheet.dart';
import 'time_slots.dart';

/// Sửa một việc (Q295): tên, ngày, giờ, nhắc; xóa có Hoàn tác. Việc sinh từ khối trong ghi chú thì tên sửa ở ghi chú.
Future<void> showTaskEditSheet(BuildContext context, DayTask task) {
  final container = ProviderScope.containerOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.maybeOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
    builder: (_) => UncontrolledProviderScope(container: container, child: _TaskEditSheet(task: task, messenger: messenger, openNote: router == null ? null : () => router.push('/notes/edit/${task.noteId}'))),
  );
}

class _TaskEditSheet extends ConsumerStatefulWidget {
  const _TaskEditSheet({required this.task, required this.messenger, required this.openNote});
  final DayTask task;
  final ScaffoldMessengerState messenger;
  final VoidCallback? openNote;

  @override
  ConsumerState<_TaskEditSheet> createState() => _TaskEditSheetState();
}

class _TaskEditSheetState extends ConsumerState<_TaskEditSheet> with CloseWhenShown {
  late final _ctrl = TextEditingController(text: widget.task.title);
  late final String _tz = ref.read(viewerTzProvider);
  late final DateTime _openedDay = widget.task.dayIn(_tz);
  late final int? _openedTime = widget.task.minutesIn(_tz);
  late DateTime _day = _openedDay;
  late int? _time = _openedTime;
  late int? _remind = widget.task.remindMinutes;
  bool _busy = false, _gone = false;
  String? _error;

  /// Việc sinh từ khối: nguồn còn hay mất. Chưa biết thì coi như còn (không cho sửa tên).
  TaskSource? get _source => widget.task.blockId.isEmpty ? null : ref.read(taskSourceProvider((noteId: widget.task.noteId, blockId: widget.task.blockId))).asData?.value ?? TaskSource.block;
  bool get _fromNote => _source == TaskSource.block;
  bool get _detached => _source == TaskSource.blockGone || _source == TaskSource.noteGone;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() op) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = widget.messenger;
    final l10n = context.l10n;
    try {
      await op();
      closeWhenShown();
    } on TaskException catch (e) {
      if (!mounted || isClosed(context)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
        return;
      }
      setState(() {
        _busy = false;
        _gone = e.isGone;
        _error = context.l10n.errMsg(e.message);
      });
    }
  }

  Future<void> _save() async {
    if (!_fromNote) {
      final err = validateTaskTitle(_ctrl.text);
      if (err != null) return setState(() => _error = context.l10n.errMsg(err));
    }
    // Chỉ ghi trường đã đổi: thay đổi từ nơi khác trong lúc bảng đang mở không bị đè.
    await _run(() => ref.read(tasksProvider.notifier).edit(
          widget.task.id,
          title: !_fromNote && _ctrl.text.trim() != widget.task.title ? _ctrl.text : null,
          detached: _detached,
          day: _day == _openedDay ? null : _day,
          time: _time == _openedTime ? null : (minutes: _time),
          remind: _remind == widget.task.remindMinutes ? null : (minutes: _remind),
        ));
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context);
    final messenger = widget.messenger;
    await _run(() async {
      final removed = await ref.read(tasksProvider.notifier).remove(widget.task.id);
      showAppSnackBar(messenger..hideCurrentSnackBar(), l10n.dayTaskDeleted,
          action: SnackBarAction(
            label: l10n.noteActUndo,
            onPressed: () async {
              try {
                await container.read(tasksProvider.notifier).recreate(removed);
              } on TaskException catch (e) {
                messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
              }
            },
          ));
    });
  }

  /// Việc đã bị xóa ở nơi khác: người dùng chủ động tạo lại từ nội dung trên bảng.
  Future<void> _recreate() => _run(() async {
        await ref.read(tasksProvider.notifier).recreate(
              widget.task,
              title: _fromNote ? null : _ctrl.text,
              detached: _detached,
              day: _day == _openedDay ? null : _day,
              time: _time == _openedTime ? null : (minutes: _time),
              remind: (minutes: _remind),
            );
      });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final labels = ref.watch(calendarLabelsProvider);
    if (widget.task.blockId.isNotEmpty) ref.watch(taskSourceProvider((noteId: widget.task.noteId, blockId: widget.task.blockId)));
    final source = _source;
    Widget openNote() => PillButton(
          key: const Key('task-open-note'),
          label: l.dayOpenNote,
          kind: BtnKind.text,
          leading: 'note',
          expand: false,
          onTap: () {
            Navigator.of(context).pop();
            widget.openNote!();
          },
        );
    Widget label(String text) => Padding(padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2), child: Text(text, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)));
    Widget arrow(String key, String icon, String text, int delta) => Semantics(
          button: true,
          label: text,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _day = addDays(_day, delta)),
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink))),
          ),
        );
    Widget remindChip(String key, String text, int? minutes) {
      final on = _remind == minutes;
      return Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          key: Key('task-remind-$key'),
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _remind = minutes),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
            decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: on ? Border.all(color: t.primary, width: AppTokens.d1p5) : null),
            child: Center(widthFactor: 1, child: Text(text, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700))),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4),
            child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SheetGrabber(),
          const SizedBox(height: AppTokens.s3),
          Semantics(header: true, child: Text(l.dayEditTaskTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          if (_fromNote) ...[
            const SizedBox(height: AppTokens.s3),
            Text(widget.task.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
            const SizedBox(height: AppTokens.s1),
            Text(l.dayTaskFromNote, style: ts(t.ink3, AppTokens.tSm)),
            if (widget.openNote != null) openNote(),
          ] else ...[
            if (_detached) ...[
              const SizedBox(height: AppTokens.s3),
              Text(source == TaskSource.noteGone ? l.dayTaskNoteGone : l.dayTaskBlockGone, style: ts(t.ink3, AppTokens.tSm)),
              if (source == TaskSource.blockGone && widget.openNote != null) openNote(),
            ],
            label(l.dayTaskName),
            Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line, width: AppTokens.d1p5)),
              child: TextField(key: const Key('task-title-field'), controller: _ctrl, readOnly: _busy, style: ts(t.ink, AppTokens.tBody), decoration: const InputDecoration.collapsed(hintText: '')),
            ),
          ],
          label(l.dayTaskDate),
          Row(children: [
            arrow('task-date-prev', 'chevron_l', l.dayPrevDay, -1),
            Expanded(
              child: PillButton(
                key: const Key('task-date'),
                label: labels.dayLabel(_day),
                kind: BtnKind.tonal,
                onTap: () async {
                  final picked = await showDatePicker(context: context, initialDate: _day, firstDate: pickerFirstDate, lastDate: pickerLastDate);
                  if (picked != null && mounted) setState(() => _day = dayOf(picked));
                },
              ),
            ),
            arrow('task-date-next', 'chevron_r', l.dayNextDay, 1),
          ]),
          label(l.daySetTime),
          TimeSlots(
            current: _time,
            labels: labels,
            keyPrefix: 'task-time',
            onPick: (m) => setState(() => _time = m),
            onOther: () async {
              final m = await showClockSheet(context, initial: _time ?? 9 * 60, day: _day, zone: _tz);
              if (m != null && mounted) setState(() => _time = m);
            },
          ),
          if (_time != null) PillButton(key: const Key('task-time-none'), label: l.dayRemoveTime, kind: BtnKind.text, expand: false, onTap: () => setState(() => _time = null)),
          if (ref.watch(remindersAvailableProvider)) ...[
            label(l.sheetRemindTitle),
            Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
              remindChip('none', l.sheetRemindNone, null),
              remindChip('0', l.sheetRemindAtDue, 0),
              remindChip('15', l.sheetRemind15, 15),
              remindChip('60', l.sheetRemind60, 60),
            ]),
          ],
            ])),
          ),
        ),
        // Lỗi và nút thao tác ghim ở đáy: luôn thấy dù lưới giờ dài.
        Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: t.line))),
          padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s4 + MediaQuery.paddingOf(context).bottom),
          child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: _error!)),
            if (_gone) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: PillButton(key: const Key('task-recreate'), label: l.dayRecreateTask, kind: BtnKind.tonal, leading: 'plus', onTap: _busy ? null : _recreate)),
            Row(children: [
              Expanded(child: PillButton(key: const Key('task-delete'), label: l.dayDeleteTask, kind: BtnKind.dangerSoft, onTap: _busy ? null : _delete)),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: PillButton(key: const Key('task-save'), label: l.daySaveTask, leading: 'check', onTap: _busy ? null : _save)),
            ]),
          ])),
        ),
      ]),
    );
  }
}

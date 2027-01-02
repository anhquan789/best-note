import 'package:flutter/material.dart';
import '../../core/widgets/late_toast.dart';
import '../../core/state/today.dart';
import '../../l10n/error_l10n.dart';
import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/assign_task_sheet.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/models/day_task.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/members_providers.dart';
import '../../data/providers/note_view_providers.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/providers/tasks_providers.dart';
import '../../data/reminders/reminder_permission.dart';
import '../../data/reminders/task_reminders.dart';
import '../../data/repositories/tasks_repository.dart';
import '../../data/tasks/note_tasks.dart';
import 'note_checkdue_strings.dart';
import 'note_gone.dart';

/// SCR-NOTE-CHECKDUE (Gói WP-04, lát 2) — các việc cần làm của một ghi chú kèm hạn và nhắc: chip hạn tô theo trạng thái (hôm nay, quá hạn, chưa đặt),
/// chạm một việc để đặt hạn/giờ/người nhận/mức nhắc (cùng sheet giao việc của trình soạn thảo). Việc có hạn tự hiện ở Việc đến hạn của Lịch.
/// Nhắc chỉ gửi khi đã cấp quyền thông báo: chưa cấp thì có thẻ giải thích và nút bật. Người xem/bình luận chỉ đọc.
/// Trạng thái: default, rỗng (chưa có việc), đang tải, lỗi.
class NoteCheckDuePage extends ConsumerStatefulWidget {
  const NoteCheckDuePage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteCheckDuePage> createState() => _NoteCheckDuePageState();
}

class _NoteCheckDuePageState extends ConsumerState<NoteCheckDuePage> {
  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _edit(NoteDocument doc, DocBlock b, DayTask? existing) async {
    final role = ref.read(currentRoleProvider);
    if (!canAssignTasks(role)) return _toast(context.edDue.viewOnlyToast);
    final members = await ref.read(membersProvider.future);
    if (!mounted) return;
    final tz = ref.read(viewerTzProvider);
    final today = readViewerToday(ref);
    final available = ref.read(remindersAvailableProvider);
    final r = await showAssignTaskSheet(
      context,
      taskTitle: b.text.trim().isEmpty ? context.edDue.untitled : b.text.trim(),
      members: members,
      initialAssignee: existing?.assigneeId ?? '',
      initialDue: existing?.dayIn(tz) ?? DateTime(today.year, today.month, today.day),
      initialTimeMinutes: existing?.minutesIn(tz),
      today: today,
      canEdit: true,
      labels: ref.read(calendarLabelsProvider),
      remindAvailable: available,
      initialRemind: existing?.remindMinutes,
    );
    if (r == null || !mounted) return;
    final gone = LateToast(context);
    try {
      await ref.read(tasksProvider.notifier).assignFromBlock(doc, b.id, assigneeId: r.assigneeId, due: r.due, timeMinutes: r.timeMinutes, members: {for (final m in members) m.id}, remindMinutes: r.remindMinutes, setRemind: r.remindChosen);
      if (mounted) _toast(context.edDue.saved);
    } on TaskException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    } on NoteTaskException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
    }
  }

  Future<void> _enableNotifications() async {
    await ref.read(reminderCoordinatorProvider)?.requestAfterPrimer();
    ref.invalidate(reminderGateProvider);
  }

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final docAsync = ref.watch(noteViewDocProvider(widget.noteId));
    final tasks = ref.watch(tasksProvider).asData?.value.tasks ?? const <DayTask>[];
    final role = ref.watch(currentRoleProvider);
    final Widget body = docAsync.when(
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (e, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.edDue.loadError,
        text: noteGone(e) ? context.l10n.noteStyleNotFoundText : '',
        actions: [PillButton(label: context.edDue.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(noteViewDocProvider(widget.noteId)))],
      ),
      data: (doc) {
        final blocks = [for (final b in doc.blocks) if (b.kind == DocBlockKind.task) b];
        if (blocks.isEmpty) {
          return StateBlock(
            art: AppIcon('checklist', size: AppTokens.s10, color: t.ink3),
            title: context.edDue.emptyTitle,
            text: context.edDue.emptyText,
            actions: [PillButton(label: context.edDue.back, kind: BtnKind.tonal, expand: false, onTap: _back)],
          );
        }
        final byBlock = {for (final x in tasksOfNote(tasks, doc.id)) x.blockId: x};
        return _List(doc: doc, blocks: blocks, byBlock: byBlock, role: role, onEdit: (b) => _edit(doc, b, byBlock[b.id]), onEnable: _enableNotifications);
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.edDue.title, backLabel: context.edDue.back, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.doc, required this.blocks, required this.byBlock, required this.role, required this.onEdit, required this.onEnable});
  final NoteDocument doc;
  final List<DocBlock> blocks;
  final Map<String, DayTask> byBlock;
  final WorkspaceRole role;
  final ValueChanged<DocBlock> onEdit;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final today = watchViewerToday(ref);
    final available = ref.watch(remindersAvailableProvider);
    final gate = ref.watch(reminderGateProvider).asData?.value;
    DayTask? taskOf(DocBlock b) => byBlock[b.id];
    TaskDueState stateOf(DocBlock b) {
      final x = taskOf(b);
      if (x == null) return b.done ? TaskDueState.done : TaskDueState.none;
      return taskDueState(x.copyWith(done: b.done || x.done), today: today, viewerTz: tz);
    }

    final states = [for (final b in blocks) stateOf(b)];
    final overdue = states.where((s) => s == TaskDueState.overdue).length;
    final dueToday = states.where((s) => s == TaskDueState.today).length;
    final done = states.where((s) => s == TaskDueState.done).length;
    final hasRemind = byBlock.values.any((x) => !x.done && normalizeTaskRemind(x.remindMinutes) != null);
    final canEdit = canAssignTasks(role);

    Widget pill(String text, {Color? bg, Color? fg}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: bg ?? t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Text(text, style: ts(fg ?? t.ink2, AppTokens.tXs, w: FontWeight.w700)),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
      children: [
        Text(doc.title.trim().isEmpty ? context.edDue.untitled : doc.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tDisplay, w: FontWeight.w800, h: 1.2)),
        const SizedBox(height: AppTokens.s3),
        Wrap(key: const Key('cd-summary'), spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          pill(context.edDue.total(blocks.length)),
          if (dueToday > 0) pill(context.edDue.today(dueToday), bg: t.primarySoft, fg: t.primary),
          if (overdue > 0) pill(context.edDue.overdue(overdue), bg: t.dangerSoft, fg: t.danger),
          if (done > 0) pill(context.edDue.done(done), bg: t.successSoft, fg: t.success),
        ]),
        const SizedBox(height: AppTokens.s3),
        if (!canEdit) ...[NoteBox(icon: 'lock', text: context.edDue.viewOnly), const SizedBox(height: AppTokens.s3)],
        if (!available) ...[NoteBox(icon: 'bell', text: context.edDue.remindUnavailable), const SizedBox(height: AppTokens.s3)],
        if (available && hasRemind && gate != null && gate != GateOutcome.granted) ...[
          Container(
            key: const Key('cd-gate'),
            padding: const EdgeInsets.all(AppTokens.s4),
            decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.edDue.gateTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
              const SizedBox(height: AppTokens.s1),
              Text(context.edDue.gateText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
              const SizedBox(height: AppTokens.s3),
              PillButton(key: const Key('cd-gate-enable'), label: context.edDue.gateAction, kind: BtnKind.tonal, expand: false, onTap: onEnable),
            ]),
          ),
          const SizedBox(height: AppTokens.s3),
        ],
        Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [
            for (var i = 0; i < blocks.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
              _Row(block: blocks[i], task: taskOf(blocks[i]), state: states[i], tz: tz, labels: labels, canEdit: canEdit, onTap: () => onEdit(blocks[i])),
            ],
          ]),
        ),
        const SizedBox(height: AppTokens.s4),
        Text(context.edDue.info, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.block, required this.task, required this.state, required this.tz, required this.labels, required this.canEdit, required this.onTap});
  final DocBlock block;
  final DayTask? task;
  final TaskDueState state;
  final String tz;
  final CalendarLabels labels;
  final bool canEdit;
  final VoidCallback onTap;

  String _dueText(BuildContext context) {
    final x = task;
    if (x == null) return context.edDue.noDue;
    final day = labels.dayLabel(x.dayIn(tz));
    final m = x.minutesIn(tz);
    if (m == null) return day;
    return '$day ${labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60))}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final done = state == TaskDueState.done;
    final (Color bg, Color fg, bool outline) = switch (state) {
      TaskDueState.today => (t.primarySoft, t.primary, false),
      TaskDueState.overdue => (t.dangerSoft, t.danger, false),
      TaskDueState.none => (Colors.transparent, t.ink3, true),
      _ => (t.surface2, t.ink2, false),
    };
    final remind = task != null && !task!.done ? normalizeTaskRemind(task!.remindMinutes) : null;
    final title = block.text.trim().isEmpty ? context.edDue.untitled : block.text.trim();
    final stateText = switch (state) {
      TaskDueState.done => context.edDue.stateDone,
      TaskDueState.overdue => context.edDue.stateOverdue,
      TaskDueState.today => context.edDue.stateToday,
      TaskDueState.upcoming => context.edDue.stateUpcoming,
      TaskDueState.none => context.edDue.stateNone,
    };
    return Semantics(
      button: true,
      enabled: canEdit,
      label: context.edDue.rowLabel(title: title, due: _dueText(context), state: stateText, remind: remind == null ? null : context.edDue.remindLabel(remind)),
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key('cd-row-${block.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
            child: Row(children: [
              AppIcon(done ? 'check' : 'checklist', color: done ? t.success : t.ink2),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(title, style: ts(done ? t.ink3 : t.ink, AppTokens.tBody, h: 1.4).copyWith(decoration: done ? TextDecoration.lineThrough : null))),
              const SizedBox(width: AppTokens.s2),
              Container(
                key: Key('cd-due-${block.id}'),
                constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill), border: outline ? Border.all(color: t.line) : null),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (remind != null) ...[AppIcon.sm('bell', color: fg), const SizedBox(width: AppTokens.s1)],
                  Text(_dueText(context), style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

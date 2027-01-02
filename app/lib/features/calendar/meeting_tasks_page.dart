import 'package:flutter/material.dart';
import '../../data/providers/with_loaded.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/state/today.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/haptics.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/card_segment.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/meeting/meeting_tasks.dart';
import '../../data/models/member.dart';
import '../../data/providers/meeting_providers.dart';
import '../../data/tasks/note_tasks.dart' show tasksAssignedTo;
import '../../data/providers/members_providers.dart';
import '../../data/providers/tasks_providers.dart';
import '../../data/repositories/tasks_repository.dart' show TaskException;
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-MEET-TODO (Gói WP-10, lát 2) — Việc từ cuộc họp: gom theo cuộc họp hoặc theo hạn (quá hạn, hôm nay, trong tuần, sau đó, đã xong),
/// lọc Tất cả / Của tôi, hiện/ẩn việc đã xong, tiến độ, đánh dấu xong ngay trong danh sách (editor+, có Hoàn tác).
/// Việc đã xong được đẩy vào khối việc của ghi chú họp khi mở ghi chú (cơ chế `applyLinkedTasks`).
/// Trạng thái: default, không còn việc, chưa có việc, đang tải, lỗi, ngoại tuyến, chỉ xem.
class MeetingTasksPage extends ConsumerStatefulWidget {
  const MeetingTasksPage({super.key});

  @override
  ConsumerState<MeetingTasksPage> createState() => _MeetingTasksPageState();
}

class _MeetingTasksPageState extends ConsumerState<MeetingTasksPage> {
  var _grouping = MeetingTaskGrouping.byMeeting;
  /// Người đang lọc: null = tất cả, mã của mình = "Của tôi", mã khác = một đồng đội.
  String? _who;
  var _showDone = false;

  Future<void> _toggle(MeetingTask t) async {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(tasksProvider.notifier);
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = context.l10n;
    void say(String m, {VoidCallback? undo}) => showAppSnackBar(messenger..hideCurrentSnackBar(), m, action: undo == null ? null : SnackBarAction(label: l10n.meetTasksUndo, onPressed: undo));
    if (!ref.read(currentRoleProvider).canEdit) return say(l10n.meetTasksViewOnly);
    ref.read(hapticsProvider).select();
    try {
      final saved = await notifier.toggleDone(t.task.id);
      say(saved.done ? l10n.meetTasksDoneToast(t.source.title) : l10n.meetTasksReopened, undo: () async {
        try {
          await withLoaded(container, tasksProvider, (n) => n.toggleDone(t.task.id));
        } on TaskException catch (e) {
          say(l10n.errMsg(e.message));
        }
      });
    } on TaskException catch (e) {
      say(l10n.errMsg(e.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final async = ref.watch(meetingTasksProvider);
    final me = ref.watch(meIdProvider);
    final members = {for (final m in ref.watch(membersProvider).asData?.value ?? const <Member>[]) m.id: m};
    final today = watchViewerToday(ref);
    final all = async.asData?.value;
    final who = _who;
    final mine = who != null && who == me;
    // Đồng đội có ít nhất một việc từ họp (kể cả đã xong), kèm số việc đang mở; mình đã có nút "Của tôi".
    final allTasks = [for (final x in all ?? const <MeetingTask>[]) x.task];
    final people = [
      for (final m in members.values)
        if (m.id != me && tasksAssignedTo(allTasks, m.id).isNotEmpty) m,
    ]..sort((a, b) => a.name.compareTo(b.name));
    final other = who == null || mine ? null : members[who];
    final visible = all == null ? const <MeetingTask>[] : filterMeetingTasks(all, assigneeId: who, showDone: _showDone);
    final progress = all == null ? const MeetingTaskProgress(done: 0, total: 0) : meetingTaskProgress(all, assigneeId: who);
    final groups = groupMeetingTasks(visible, _grouping);

    Widget toggle(Key k, String label, bool on, VoidCallback tap, {bool check = false}) => Semantics(
          button: true,
          selected: on,
          label: label,
          excludeSemantics: true, onTap: tap,
          child: GestureDetector(
            key: k,
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary, width: 2) : null),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (check && on) ...[AppIcon.sm('check', color: t.primary), const SizedBox(width: AppTokens.s1)],
                Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700)),
              ]),
            ),
          ),
        );

    Widget segment(Key k, String label, MeetingTaskGrouping g) {
      final on = _grouping == g;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          excludeSemantics: true, onTap: () => setState(() => _grouping = g),
          child: GestureDetector(
            key: k,
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _grouping = g),
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? t.surface : null, borderRadius: BorderRadius.circular(AppTokens.rPill), boxShadow: on ? t.elev1 : null),
              child: Text(label, style: ts(on ? t.ink : t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            ),
          ),
        ),
      );
    }

    final List<Widget> body;
    if (all == null) {
      body = [SliverToBoxAdapter(child: async.hasError
          ? StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: context.l10n.meetTasksErrorTitle,
              text: '',
              actions: [PillButton(label: context.l10n.meetTasksRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(tasksProvider))],
            )
          : const NotesSkeleton())];
    } else if (all.isEmpty) {
      body = [SliverToBoxAdapter(child: StateBlock(art: const ToneArt(icon: 'checklist', tone: NoteTone.neutral), title: context.l10n.meetTasksNoneTitle, text: context.l10n.meetTasksNoneText))];
    } else if (groups.isEmpty) {
      body = [SliverToBoxAdapter(child: StateBlock(art: const ToneArt(icon: 'check', tone: NoteTone.ok), title: other == null ? context.l10n.meetTasksEmptyTitle : context.l10n.meetTasksPersonEmpty(other.name), text: other == null ? context.l10n.meetTasksEmptyText : context.l10n.meetTasksPersonEmptyText))];
    } else {
      // Dựng lười theo từng việc: mỗi nhóm là một thẻ liền ghép từ các đoạn (tiêu đề nhóm + từng dòng việc).
      body = [
        for (final g in groups) ...[
          SliverList.builder(
            itemCount: 1 + g.tasks.length,
            itemBuilder: (context, i) => CardSegment(
              key: i == 0 ? Key(g.source != null ? 'mt-g-${g.source!.eventId}' : 'mt-g-${g.bucket!.name}') : null,
              horizontalMargin: 0,
              first: i == 0,
              last: i == g.tasks.length,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (i == 0)
                  _GroupHeader(group: g, onOpen: g.source == null ? null : () => context.push('/notes/edit/${g.source!.noteId}'))
                else ...[
                  Divider(height: 1, thickness: 1, color: t.line),
                  _TaskRow(task: g.tasks[i - 1], showSource: g.source == null, today: today, assignee: members[g.tasks[i - 1].task.assigneeId], onToggle: () => _toggle(g.tasks[i - 1])),
                ],
              ]),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppTokens.s3)),
        ],
      ];
    }


    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.meetTasksBack,
                excludeSemantics: true, onTap: () => context.canPop() ? context.pop() : context.go('/calendar/meetings'),
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => context.canPop() ? context.pop() : context.go('/calendar/meetings'), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink)))),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.meetTasksTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
            ]),
          ),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [AppIcon.sm('cloud_off', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.meetTasksOffline), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4)))]),
            ),
          Expanded(
            child: CustomScrollView(slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8),
                sliver: SliverMainAxisGroup(slivers: [
              SliverList(delegate: SliverChildListDelegate([
              Semantics(
                container: true,
                label: context.l10n.meetTasksGroupLabel,
                child: Container(
                  padding: const EdgeInsets.all(AppTokens.sHalf),
                  decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Row(children: [segment(const Key('mt-by-meeting'), context.l10n.meetTasksByMeeting, MeetingTaskGrouping.byMeeting), segment(const Key('mt-by-due'), context.l10n.meetTasksByDue, MeetingTaskGrouping.byDue)]),
                ),
              ),
              const SizedBox(height: AppTokens.s3),
              Semantics(
                container: true,
                label: context.l10n.meetTasksWhoLabel,
                child: Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                  toggle(const Key('mt-all'), context.l10n.meetTasksEveryone, who == null, () => setState(() => _who = null)),
                  toggle(const Key('mt-mine'), context.l10n.meetTasksMine, mine, () => setState(() => _who = me)),
                  for (final m in people)
                    toggle(Key('mt-who-${m.id}'), context.l10n.meetTasksPersonChip(m.name, tasksAssignedTo(allTasks, m.id).where((x) => !x.done).length), who == m.id, () => setState(() => _who = who == m.id ? null : m.id)),
                  toggle(const Key('mt-show-done'), context.l10n.meetTasksShowDone, _showDone, () => setState(() => _showDone = !_showDone), check: true),
                ]),
              ),
              const SizedBox(height: AppTokens.s3),
              if (all != null && all.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.s3),
                  child: Row(children: [
                    Text(key: const Key('mt-progress'), context.l10n.meetTasksProgress(progress.done, progress.total), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
                    const SizedBox(width: AppTokens.s3),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTokens.rSm),
                        child: LinearProgressIndicator(value: progress.fraction, minHeight: AppTokens.s2, color: t.success, backgroundColor: t.surface3),
                      ),
                    ),
                  ]),
                ),
              ])),
              ...body,
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group, required this.onOpen});
  final MeetingTaskGroup group;
  final VoidCallback? onOpen;

  static String _bucket(BuildContext context, MeetingDueBucket b) => switch (b) {
        MeetingDueBucket.overdue => context.l10n.meetTasksOverdue,
        MeetingDueBucket.today => context.l10n.meetTasksToday,
        MeetingDueBucket.week => context.l10n.meetTasksWeek,
        MeetingDueBucket.later => context.l10n.meetTasksLater,
        MeetingDueBucket.done => context.l10n.meetTasksDone,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = group.source;
    final overdue = group.bucket == MeetingDueBucket.overdue;
    final label = s != null ? context.l10n.sourceLine(s.title, s.day) : context.l10n.meetTasksGroupCount(_bucket(context, group.bucket!), group.tasks.length);
    final row = Container(
      constraints: const BoxConstraints(minHeight: AppTokens.touch),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
      color: t.surface2,
      child: Row(children: [
        Expanded(child: Semantics(header: true, child: Text(label, style: ts(overdue ? t.danger : t.ink, AppTokens.tSm, w: FontWeight.w700)))),
        if (onOpen != null) AppIcon.sm('chevron_r', color: t.ink3),
      ]),
    );
    if (onOpen == null) return row;
    return Semantics(button: true, label: context.l10n.meetTasksOpenMeeting(s!.title), excludeSemantics: true, onTap: onOpen, child: GestureDetector(key: Key('mt-open-${s.eventId}'), behavior: HitTestBehavior.opaque, onTap: onOpen, child: row));
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.showSource, required this.today, required this.assignee, required this.onToggle});
  final MeetingTask task;
  final bool showSource;
  final DateTime today;
  final Member? assignee;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final done = task.done;
    final d = task.dueDays;
    final due = DateTime(today.year, today.month, today.day + d);
    final label = d < 0 ? context.l10n.meetTasksOverdueDays(-d) : d == 0 ? context.l10n.meetTasksToday : d == 1 ? context.l10n.meetTasksTomorrow : context.l10n.dueDate(due);
    final (bg, fg) = done ? (t.surface2, t.ink3) : d < 0 ? (t.dangerSoft, t.danger) : d == 0 ? (t.primarySoft, t.primary) : (t.surface2, t.ink2);
    return Container(
      key: Key('mt-task-${task.task.id}'),
      constraints: const BoxConstraints(minHeight: AppTokens.touchLg + AppTokens.s1),
      padding: const EdgeInsets.only(right: AppTokens.s3),
      child: Row(children: [
        Semantics(
          container: true,
          button: true,
          checked: done,
          label: context.l10n.tickLabel(task.task.title, done),
          excludeSemantics: true, onTap: onToggle,
          child: GestureDetector(
            key: Key('mt-tick-${task.task.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: SizedBox(
              width: AppTokens.touch,
              height: AppTokens.touch,
              child: Center(
                child: Container(
                  width: AppTokens.s6,
                  height: AppTokens.s6,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: done ? t.success : null, border: Border.all(color: done ? t.success : t.ink3, width: 2)),
                  child: done ? Center(child: AppIcon.sm('check', color: t.onColor)) : null,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(task.task.title, style: ts(done ? t.ink3 : t.ink, AppTokens.tBody, h: 1.4).copyWith(decoration: done ? TextDecoration.lineThrough : null)),
              if (showSource) Text(context.l10n.sourceLine(task.source.title, task.source.day), style: ts(t.ink3, AppTokens.tXs)),
            ]),
          ),
        ),
        const SizedBox(width: AppTokens.s2),
        Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Text(label, style: ts(fg, AppTokens.tXs, w: FontWeight.w700)),
          ),
          if (assignee != null) ...[const SizedBox(height: AppTokens.s1), SheetAvatar(initial: assignee!.initial, colorIndex: assignee!.colorIndex, size: AppTokens.s6)],
        ]),
      ]),
    );
  }
}

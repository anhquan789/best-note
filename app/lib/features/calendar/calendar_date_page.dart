import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/haptics.dart';
import '../../core/state/now.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/fake/fake_calendar_repository.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/day_task.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/tasks_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../data/repositories/tasks_repository.dart';
import 'calendar_strings.dart';
import 'day_page_strings.dart';
import 'quick_event_sheet.dart';
import 'widgets/calendar_chrome.dart';

/// SCR-DAY-CANVAS — một ngày: dải tuần (chấm sự kiện/việc), tóm tắt, ghi chú hằng ngày, việc đến hạn (quá hạn, đặt giờ, đánh dấu xong)
/// và sự kiện theo dòng thời gian (việc có giờ xen vào, đường "bây giờ", sự kiện đã qua mờ đi, nhãn "Đang diễn ra").
/// Trạng thái: default, empty, loading, error, noaccess, ngoại tuyến, chỉ xem. [scenario] chỉ có tác dụng ở debug.
/// TODO(M4): ghi chú hằng ngày thật (SCR-DAY-DAILY), kéo thả việc vào dòng thời gian, giao việc (SCR-DAY-ASSIGN), việc có hạn (SCR-DAY-DUE),
/// xóa việc, vuốt ngang đổi ngày.
class CalendarDatePage extends StatelessWidget {
  const CalendarDatePage({super.key, required this.day, this.scenario = ''});
  final DateTime day;
  final String scenario;

  static const _scenarios = {
    'empty': FakeCalendarScenario.empty,
    'loading': FakeCalendarScenario.loading,
    'error': FakeCalendarScenario.error,
    'noaccess': FakeCalendarScenario.noAccess,
  };

  @override
  Widget build(BuildContext context) {
    final s = _scenarios[scenario];
    if (!kDebugMode || s == null) return _DateView(day: day);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _DateView(day: day));
  }
}

class _DateView extends ConsumerStatefulWidget {
  const _DateView({required this.day});
  final DateTime day;

  @override
  ConsumerState<_DateView> createState() => _DateViewState();
}

class _DateViewState extends ConsumerState<_DateView> {
  late DateTime _day = dayOf(widget.day);

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _shift(int n) => setState(() => _day = addDays(_day, n));

  Future<void> _more() async {
    final t = context.tokens;
    final choice = await showMenu<String>(
      context: context,
      color: t.surface,
      position: const RelativeRect.fromLTRB(100, 110, 8, 0),
      items: [
        for (final (id, icon, label) in const [('month', 'grid', DayPageStrings.monthView), ('list', 'list', DayPageStrings.listView)])
          PopupMenuItem<String>(value: id, height: AppTokens.touch, child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: 12), Text(label, style: ts(t.ink, 16, w: FontWeight.w600))])),
      ],
    );
    if (!mounted || choice == null) return;
    context.go(choice == 'month' ? '/calendar?d=${dateKey(_day)}' : '/calendar/list?d=${dateKey(_day)}');
  }

  Future<void> _add() async {
    final t = context.tokens;
    final choice = await showMenu<String>(
      context: context,
      color: t.surface,
      position: const RelativeRect.fromLTRB(100, 560, 16, 0),
      items: [
        for (final (id, icon, label) in const [('event', 'calendar', DayPageStrings.newEvent), ('daily', 'note', DayPageStrings.dailyNote), ('task', 'user_plus', DayPageStrings.newTask)])
          PopupMenuItem<String>(value: id, height: AppTokens.touch, child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: 12), Text(label, style: ts(t.ink, 16, w: FontWeight.w600))])),
      ],
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'event':
        await showQuickEvent(context, day: _day);
      case 'daily':
        _toast(DayPageStrings.dailySoon);
      case 'task':
        await _showAddTask(context, _day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final data = ref.watch(calendarProvider);
    final index = ref.watch(eventIndexProvider);
    final tasks = ref.watch(tasksProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final firstDay = ref.watch(firstDayProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final now = ref.watch(nowProvider);
    final today = dayOf(now);
    final isToday = sameDay(_day, today);

    Widget? state;
    if (data.isLoading && !data.hasValue) {
      state = const Padding(padding: EdgeInsets.only(top: 16), child: NotesSkeleton());
    } else if (data.hasError && !data.hasValue) {
      final e = data.error;
      state = e is CalendarException && e.noAccess
          ? StateBlock(art: const ToneArt(icon: 'lock', tone: NoteTone.warn), title: CalendarStrings.noAccessTitle, text: CalendarStrings.noAccessText)
          : StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: CalendarStrings.errorTitle,
              text: e is CalendarException ? e.message : CalendarStrings.errorFallback,
              actions: [PillButton(label: CalendarStrings.retry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(calendarProvider))],
            );
    }

    final allTasks = tasks.asData?.value ?? const <DayTask>[];
    final events = index?.on(_day) ?? const <CalendarEvent>[];
    final tz = ref.watch(viewerTzProvider);
    final dayTasks = allTasks.where((x) => sameDay(x.dayIn(tz), _day)).toList();
    final overdue = isToday ? allTasks.where((x) => x.dayIn(tz).isBefore(today) && !x.done).toList() : const <DayTask>[];
    final open = dayTasks.where((x) => !x.done).length;

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(children: [
                if (context.canPop()) _IconButton(icon: 'arrow_left', label: DayPageStrings.back, onTap: () => context.pop()),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Semantics(header: true, child: Text('${labels.dayLabel(_day)}${isToday ? ' · ${DayPageStrings.today}' : ''}', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 20, w: FontWeight.w800, h: 1.2))),
                  ),
                ),
                _IconButton(icon: 'chevron_l', label: DayPageStrings.prevDay, onTap: () => _shift(-1)),
                _IconButton(icon: 'chevron_r', label: DayPageStrings.nextDay, onTap: () => _shift(1)),
                _IconButton(icon: 'more_v', label: DayPageStrings.more, onTap: _more),
              ]),
            ),
            if (offline) CalendarOfflineBanner(onDetails: () => _toast(CalendarStrings.offlineDetailsSoon)),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              _Week(day: _day, today: today, firstDay: firstDay, labels: labels, index: index, tasks: allTasks, tz: tz, onSelect: (d) => setState(() => _day = d)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
                child: Row(children: [
                  Expanded(child: Text(DayPageStrings.summary(events.length, open, dayTasks.length), style: ts(t.ink2, 14, w: FontWeight.w600))),
                  if (!isToday) PillButton(label: DayPageStrings.today, kind: BtnKind.tonal, leading: 'calendar', expand: false, onTap: () => setState(() => _day = today)),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  child: _Main(day: _day, today: today, nowMinutes: now.hour * 60 + now.minute, labels: labels, events: events, tasks: tasks, dayTasks: dayTasks, overdue: overdue, canEdit: canEdit, onDaily: () => _toast(DayPageStrings.dailySoon)),
                ),
              ),
            ],
          ]),
          if (state == null && canEdit)
            Positioned(
              right: AppTokens.s4,
              bottom: AppTokens.s4,
              child: Semantics(
                button: true,
                label: DayPageStrings.addToDay,
                child: GestureDetector(
                  onTap: _add,
                  child: Container(width: 56, height: 56, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(18), boxShadow: t.elev2), child: AppIcon('plus', color: t.primaryInk)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(button: true, label: label, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))));
  }
}

class _Week extends StatelessWidget {
  const _Week({required this.tz, required this.day, required this.today, required this.firstDay, required this.labels, required this.index, required this.tasks, required this.onSelect});
  final DateTime day, today;
  final int firstDay;
  final CalendarLabels labels;
  final EventIndex? index;
  final List<DayTask> tasks;
  final String tz;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final start = weekStart(day, firstDay: firstDay);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
      child: Row(children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final d = addDays(start, i);
            final isToday = sameDay(d, today), isSel = sameDay(d, day);
            final ne = index?.on(d).length ?? 0, nt = tasks.where((x) => sameDay(x.dayIn(tz), d)).length;
            return Expanded(
              child: Semantics(
                button: true,
                selected: isSel,
                label: labels.dayLabel(d),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(d),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 64),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(color: isSel ? t.primarySoft : null, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(labels.dowShort(d.weekday), maxLines: 1, style: ts(isSel ? t.primary : t.ink3, 12, w: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: isToday ? t.accent : (isSel ? t.primary : null), shape: BoxShape.circle), child: Text('${d.day}', style: ts(isToday ? t.ink : (isSel ? t.primaryInk : t.ink), 16, w: FontWeight.w800, h: 1))),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 6,
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          for (var k = 0; k < (ne < 2 ? ne : 2); k++) _Dot(color: t.eventColors[0]),
                          for (var k = 0; k < (nt < 2 ? nt : 2); k++) _Dot(color: t.accent),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            );
          }),
      ]),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(children: [Expanded(child: Semantics(header: true, child: Text(title, style: ts(t.ink, 18, w: FontWeight.w800)))), ?trailing]),
    );
  }
}

class _Main extends ConsumerWidget {
  const _Main({required this.day, required this.today, required this.nowMinutes, required this.labels, required this.events, required this.tasks, required this.dayTasks, required this.overdue, required this.canEdit, required this.onDaily});
  final DateTime day, today;
  final int nowMinutes;
  final CalendarLabels labels;
  final List<CalendarEvent> events;
  final AsyncValue<List<DayTask>> tasks;
  final List<DayTask> dayTasks, overdue;
  final bool canEdit;
  final VoidCallback onDaily;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final palette = t.eventColors;
    final tz = ref.watch(viewerTzProvider);
    final isToday = sameDay(day, today);
    final untimed = dayTasks.where((x) => !x.hasTime).toList();
    final timed = dayTasks.where((x) => x.hasTime).toList();
    final doneCount = dayTasks.where((x) => x.done).length;

    Widget paper(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        );

    // Dòng thời gian: sự kiện có giờ và việc có giờ, theo phút bắt đầu.
    final allDay = events.where((e) => e.allDay).toList();
    final items = <(int, Widget)>[
      for (final e in events.where((e) => !e.allDay))
        (
          e.startIn(tz).hour * 60 + e.startIn(tz).minute,
          _TimelineEvent(event: e, tz: tz, labels: labels, past: isToday && _endMinutes(e, tz, day) <= nowMinutes, live: isToday && _startMinutes(e, tz, day) <= nowMinutes && nowMinutes < _endMinutes(e, tz, day)),
        ),
      for (final x in timed) (x.minutesIn(tz)!, _TimelineTask(task: x, labels: labels, canEdit: canEdit)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    final rows = <Widget>[];
    var nowPlaced = !isToday;
    Widget nowRow() => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ExcludeSemantics(
            child: Row(children: [
              SizedBox(width: 52, child: Text(labels.hm(DateTime(2000, 1, 1, nowMinutes ~/ 60, nowMinutes % 60)), textAlign: TextAlign.right, style: ts(t.danger, 12, w: FontWeight.w700))),
              const SizedBox(width: 8),
              Container(width: 10, height: 10, decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle)),
              Expanded(child: Container(height: 2, color: t.danger)),
            ]),
          ),
        );
    for (final (m, w) in items) {
      if (!nowPlaced && m > nowMinutes) {
        rows.add(nowRow());
        nowPlaced = true;
      }
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 52, child: Padding(padding: const EdgeInsets.only(top: 12), child: Text(labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60)), textAlign: TextAlign.right, style: ts(t.ink3, 12, w: FontWeight.w700)))),
          const SizedBox(width: 8),
          Expanded(child: w),
        ]),
      ));
    }
    if (!nowPlaced) rows.add(nowRow());

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _SectionHeader(
        title: DayPageStrings.dailyNote,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('users', color: t.ink2), const SizedBox(width: 4), Text(DayPageStrings.shared, style: ts(t.ink2, 12, w: FontWeight.w700))]),
        ),
      ),
      // TODO(M4): ghi chú hằng ngày thật; hiện luôn là trạng thái "chưa có".
      Semantics(
        button: true,
        label: DayPageStrings.dailyNone(labels.dayMonth(day)),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: canEdit ? onDaily : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line, width: 1.5)),
            child: Row(children: [AppIcon('plus', color: t.ink3), const SizedBox(width: 12), Expanded(child: Text(DayPageStrings.dailyNone(labels.dayMonth(day)), style: ts(t.ink3, 16, w: FontWeight.w700)))]),
          ),
        ),
      ),
      _SectionHeader(title: DayPageStrings.tasksDue, trailing: Text('$doneCount/${dayTasks.length}', style: ts(t.ink3, 14, w: FontWeight.w700))),
      if (tasks.hasError && !tasks.hasValue)
        StateBlock(
          art: const ToneArt(icon: 'alert', tone: NoteTone.danger, size: 72),
          title: DayPageStrings.tasksFailedTitle,
          text: tasks.error is TaskException ? (tasks.error! as TaskException).message : CalendarStrings.errorFallback,
          actions: [PillButton(label: DayPageStrings.retry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(tasksProvider))],
        )
      else if (tasks.isLoading && !tasks.hasValue)
        const NotesSkeleton()
      else
        paper([
          if (overdue.isNotEmpty) ...[
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(DayPageStrings.overdue.toUpperCase(), style: ts(t.danger, 12, w: FontWeight.w800))),
            for (final x in overdue) _TaskLine(task: x, labels: labels, canEdit: canEdit, overdue: true),
          ],
          if (dayTasks.isEmpty && overdue.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Column(children: [AppIcon('check', size: 32, color: t.ink3), const SizedBox(height: 8), Text(DayPageStrings.noTasks, textAlign: TextAlign.center, style: ts(t.ink3, 14))])),
          for (final x in untimed) _TaskLine(task: x, labels: labels, canEdit: canEdit),
        ]),
      _SectionHeader(title: DayPageStrings.events),
      if (allDay.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in allDay)
              Semantics(
                button: true,
                label: '${e.title}, ${DayPageStrings.allDay.toLowerCase()}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push('/calendar/event/${e.id}'),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: Color.alphaBlend(palette[e.colorIndex % palette.length].withValues(alpha: .22), t.surface), borderRadius: BorderRadius.circular(999)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [Text('${DayPageStrings.allDay} · ', style: ts(t.ink3, 12, w: FontWeight.w700)), Flexible(child: Text(e.title, style: ts(t.ink, 14, w: FontWeight.w700)))]),
                  ),
                ),
              ),
          ]),
        ),
      if (events.isEmpty && timed.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(DayPageStrings.noEvents, textAlign: TextAlign.center, style: ts(t.ink3, 14)))
      else
        ...rows,
    ]);
  }
}

int _startMinutes(CalendarEvent e, String tz, DateTime day) => e.startIn(tz).hour * 60 + e.startIn(tz).minute;

/// Phút kết thúc trong ngày [day]; sự kiện qua nửa đêm tính tới 24:00.
int _endMinutes(CalendarEvent e, String tz, DateTime day) {
  final en = e.endIn(tz);
  return sameDay(en, day) ? en.hour * 60 + en.minute : 1440;
}

class _TimelineEvent extends StatelessWidget {
  const _TimelineEvent({required this.event, required this.tz, required this.labels, required this.past, required this.live});
  final CalendarEvent event;
  final String tz;
  final CalendarLabels labels;
  final bool past, live;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final e = event;
    final palette = t.eventColors;
    final color = palette[e.colorIndex % palette.length];
    final range = '${labels.hm(e.startIn(tz))} – ${labels.hm(e.endIn(tz))}';
    return Opacity(
      opacity: past ? .62 : 1,
      child: Semantics(
        button: true,
        label: '${e.title}, $range${live ? ', ${DayPageStrings.live.toLowerCase()}' : ''}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push('/calendar/event/${e.id}'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: Color.alphaBlend(color.withValues(alpha: .16), t.surface), borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: color.withValues(alpha: .3))),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(width: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title, style: ts(t.ink, 16, w: FontWeight.w700, h: 1.3)),
                    const SizedBox(height: 2),
                    Wrap(spacing: 6, children: [
                      Text(range, style: ts(t.ink2, 12)),
                      if (live)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(color: t.danger, borderRadius: BorderRadius.circular(999)),
                          child: Text(DayPageStrings.live, style: ts(t.onColor, 12, w: FontWeight.w800)),
                        ),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineTask extends StatelessWidget {
  const _TimelineTask({required this.task, required this.labels, required this.canEdit});
  final DayTask task;
  final CalendarLabels labels;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line), boxShadow: t.elev1),
      child: _TaskLine(task: task, labels: labels, canEdit: canEdit, compact: true),
    );
  }
}

class _TaskLine extends ConsumerWidget {
  const _TaskLine({required this.task, required this.labels, required this.canEdit, this.overdue = false, this.compact = false});
  final DayTask task;
  final CalendarLabels labels;
  final bool canEdit, overdue, compact;

  Future<void> _run(BuildContext context, WidgetRef ref, Future<Object?> Function() op) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await op();
    } on TaskException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.isConflict ? '${e.message}. Đã cập nhật theo bản mới.' : e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final notifier = ref.read(tasksProvider.notifier);
    final tz = ref.watch(viewerTzProvider);
    final time = task.minutesIn(tz);
    return Container(
      constraints: const BoxConstraints(minHeight: AppTokens.touch),
      padding: EdgeInsets.only(right: compact ? 8 : 0),
      child: Row(children: [
        Semantics(
          button: true,
          checked: task.done,
          enabled: canEdit,
          label: '${task.done ? DayPageStrings.taskDone(task.title) : DayPageStrings.taskOpen(task.title)}. ${DayPageStrings.checked(task.done)}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canEdit
                ? () {
                    ref.read(hapticsProvider).select();
                    _run(context, ref, () => notifier.toggleDone(task.id));
                  }
                : null,
            child: SizedBox(
              width: AppTokens.touch,
              height: AppTokens.touch,
              child: Center(
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: task.done ? t.primary : null, shape: BoxShape.circle, border: Border.all(color: task.done ? t.primary : t.ink3, width: 2)),
                  child: task.done ? AppIcon('check', size: 16, color: t.primaryInk) : null,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(task.title, style: ts(task.done ? t.ink3 : t.ink, 16, w: FontWeight.w600, h: 1.3).copyWith(decoration: task.done ? TextDecoration.lineThrough : null)),
              if (overdue) Text(labels.dayLabel(task.dayIn(tz)), style: ts(t.danger, 12)),
            ]),
          ),
        ),
        if (!compact || time != null)
          Semantics(
            button: canEdit,
            label: time != null ? labels.hm(DateTime(2000, 1, 1, time ~/ 60, time % 60)) : DayPageStrings.setTime,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canEdit ? () => _showTimeSheet(context, task) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    AppIcon.sm('clock', color: t.primary),
                    const SizedBox(width: 4),
                    Text(time != null ? labels.hm(DateTime(2000, 1, 1, time ~/ 60, time % 60)) : DayPageStrings.setTime, style: ts(t.primary, 12, w: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

Future<void> _showTimeSheet(BuildContext context, DayTask task) {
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

  Future<void> _pick(BuildContext context, WidgetRef ref, int? minutes) async {
    Navigator.of(context).pop();
    try {
      await ref.read(tasksProvider.notifier).setTime(task.id, minutes);
    } on TaskException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final cur = task.minutesIn(ref.watch(viewerTzProvider));
    final slots = [for (var m = 6 * 60; m <= 21 * 60 + 30; m += 30) m];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 12),
        Semantics(header: true, child: Text(DayPageStrings.setTimeTitle, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25))),
        const SizedBox(height: 4),
        Text(task.title, style: ts(t.ink3, 14)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in slots)
            Semantics(
              button: true,
              selected: cur == m,
              label: labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60)),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _pick(context, ref, m),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48, minWidth: 76),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: cur == m ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: cur == m ? Border.all(color: t.primary, width: 2) : null),
                  child: Center(widthFactor: 1, child: Text(labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60)), style: ts(cur == m ? t.primary : t.ink, 16, w: FontWeight.w700))),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        PillButton(label: DayPageStrings.removeTime, kind: BtnKind.text, onTap: () => _pick(context, ref, null)),
      ]),
    );
  }
}

Future<void> _showAddTask(BuildContext context, DateTime day) {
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

class _AddTaskSheetState extends ConsumerState<_AddTaskSheet> {
  final _ctrl = TextEditingController();
  // Một mã cho mỗi lần soạn: bấm Thêm lại sau lỗi mạng gửi cùng mã nên không tạo trùng.
  late final String _id = ref.read(taskIdProvider)();
  bool _busy = false;
  String? _error;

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
      setState(() => _error = err);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(tasksProvider.notifier).create(_ctrl.text, widget.day, id: _id);
      ref.read(hapticsProvider).success();
      if (mounted) Navigator.of(context).pop();
    } on TaskException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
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
        padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.paddingOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 12),
          Semantics(header: true, child: Text(DayPageStrings.addTaskTitle, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: 4),
          Text(DayPageStrings.addTaskFor(labels.dayLabel(widget.day)), style: ts(t.ink3, 14)),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: _error == null ? t.line : t.danger, width: 1.5)),
            alignment: Alignment.centerLeft,
            child: TextField(
              controller: _ctrl,
              enabled: !_busy,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: ts(t.ink, 16),
              decoration: InputDecoration.collapsed(hintText: DayPageStrings.taskHint, hintStyle: ts(t.ink3, 16)),
            ),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_error!, style: ts(t.danger, 12))),
          const SizedBox(height: 16),
          PillButton(label: _busy ? '…' : DayPageStrings.add, leading: _busy ? null : 'plus', onTap: _busy ? null : _submit),
        ]),
      ),
    );
  }
}

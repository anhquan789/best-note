import 'package:flutter/foundation.dart' show kDebugMode;
import 'widgets/range_need.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/now.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/fake/fake_calendar_repository.dart';
import '../../data/daily/daily_note.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/day_task.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/daily_providers.dart';
import '../../data/providers/tasks_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../data/repositories/tasks_repository.dart';
import 'event_paths.dart';
import 'quick_event_sheet.dart';
import 'widgets/calendar_chrome.dart';
import 'widgets/day_tasks.dart';
import '../../l10n/l10n.dart';

/// SCR-DAY-CANVAS — một ngày: dải tuần (chấm sự kiện/việc), tóm tắt, ghi chú hằng ngày, việc đến hạn (quá hạn, đặt giờ, đánh dấu xong)
/// và sự kiện theo dòng thời gian (việc có giờ xen vào, đường "bây giờ", sự kiện đã qua mờ đi, nhãn "Đang diễn ra").
/// Trạng thái: default, empty, loading, error, noaccess, ngoại tuyến, chỉ xem. [scenario] chỉ có tác dụng ở debug.
/// TODO(SCR-DAY-ASSIGN): kéo thả việc vào dòng thời gian, giao việc, việc có hạn (SCR-DAY-DUE),
/// xóa việc, vuốt ngang đổi ngày.
class CalendarDatePage extends StatelessWidget {
  const CalendarDatePage({super.key, required this.day, this.scenario = '', this.jump = ''});
  final DateTime day;
  final String scenario;

  /// Đổi giá trị = một lần "nhảy tới" mới (chạm thông báo): màn đang mở chọn lại [day].
  final String jump;

  static const _scenarios = {
    'empty': FakeCalendarScenario.empty,
    'loading': FakeCalendarScenario.loading,
    'error': FakeCalendarScenario.error,
    'noaccess': FakeCalendarScenario.noAccess,
  };

  @override
  Widget build(BuildContext context) {
    final s = _scenarios[scenario];
    if (!kDebugMode || s == null) return _DateView(day: day, jump: jump);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _DateView(day: day, jump: jump));
  }
}

class _DateView extends ConsumerStatefulWidget {
  const _DateView({required this.day, required this.jump});
  final DateTime day;
  final String jump;

  @override
  ConsumerState<_DateView> createState() => _DateViewState();
}

class _DateViewState extends ConsumerState<_DateView> {
  late DateTime _day = dayOf(widget.day);

  @override
  void didUpdateWidget(_DateView old) {
    super.didUpdateWidget(old);
    if (widget.jump != old.jump || !sameDay(widget.day, old.day)) _day = dayOf(widget.day);
  }

  void _shift(int n) => setState(() => _day = addDays(_day, n));

  Future<void> _more() async {
    final t = context.tokens;
    final choice = await showMenu<String>(
      context: context,
      color: t.surface,
      position: RelativeRect.fromLTRB(100, 110, 8, 0),
      items: [
        for (final (id, icon, label) in [('month', 'grid', context.l10n.dayMonthView), ('list', 'list', context.l10n.dayListView)])
          PopupMenuItem<String>(value: id, height: AppTokens.touch, child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: AppTokens.s3), Text(label, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))])),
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
      position: RelativeRect.fromLTRB(100, 560, 16, 0),
      items: [
        for (final (id, icon, label) in [('event', 'calendar', context.l10n.dayNewEvent), ('daily', 'note', context.l10n.dayDailyNote), ('task', 'user_plus', context.l10n.dayNewTask)])
          PopupMenuItem<String>(value: id, height: AppTokens.touch, child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: AppTokens.s3), Text(label, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))])),
      ],
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'event':
        await showQuickEvent(context, day: _day);
      case 'daily':
        context.push('/calendar/daily/${dateKey(_day)}');
      case 'task':
        await showAddTask(context, _day);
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
    final now = ref.watch(viewerNowProvider);
    final today = dayOf(now);
    final isToday = sameDay(_day, today);

    Widget? state;
    if (data.isLoading && !data.hasValue) {
      state = const Padding(padding: EdgeInsets.only(top: AppTokens.s4), child: NotesSkeleton());
    } else if (data.hasError && !data.hasValue) {
      final e = data.error;
      state = e is CalendarException && e.noAccess
          ? StateBlock(art: const ToneArt(icon: 'lock', tone: NoteTone.warn), title: context.l10n.calNoAccessTitle, text: context.l10n.calNoAccessText)
          : StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: context.l10n.calErrorTitle,
              text: e is CalendarException ? context.l10n.errMsg(e.message) : context.l10n.calErrorFallback,
              actions: [PillButton(label: context.l10n.calRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(calendarProvider))],
            );
    }

    final taskIndex = ref.watch(taskIndexProvider);
    final events = index?.on(_day) ?? const <CalendarEvent>[];
    final dayTasks = taskIndex?.on(_day) ?? const <DayTask>[];
    final overdue = isToday ? (taskIndex?.overdueBefore(today) ?? const <DayTask>[]) : const <DayTask>[];
    final overdueTotal = isToday ? (taskIndex?.overdueCount(today) ?? 0) : 0;
    final open = dayTasks.where((x) => !x.done).length;

    needCalendarRange(context, ref, data.asData?.value, addDays(_day, -7), addDays(_day, 7));
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
              child: Row(children: [
                if (context.canPop()) _IconButton(icon: 'arrow_left', label: context.l10n.dayBack, onTap: () => context.pop()),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                    child: Semantics(header: true, child: Text('${labels.dayLabel(_day)}${isToday ? ' · ${context.l10n.dayToday}' : ''}', style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.2))),
                  ),
                ),
                _IconButton(icon: 'chevron_l', label: context.l10n.dayPrevDay, onTap: () => _shift(-1)),
                _IconButton(icon: 'chevron_r', label: context.l10n.dayNextDay, onTap: () => _shift(1)),
                _IconButton(icon: 'more_v', label: context.l10n.dayMore, onTap: _more),
              ]),
            ),
            if (offline) CalendarOfflineBanner(onDetails: () => context.push('/calendar/offline')),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              _Week(day: _day, today: today, firstDay: firstDay, labels: labels, index: index, taskIndex: taskIndex, onSelect: (d) => setState(() => _day = d)),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s2, AppTokens.s1),
                child: Row(children: [
                  Expanded(child: Text(context.l10n.daySummary(events.length, open, dayTasks.length), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600))),
                  if (!isToday) PillButton(label: context.l10n.dayToday, kind: BtnKind.tonal, leading: 'calendar', expand: false, onTap: () => setState(() => _day = today)),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.d96),
                  child: _Main(day: _day, today: today, nowMinutes: now.hour * 60 + now.minute, labels: labels, events: events, tasks: tasks, dayTasks: dayTasks, overdue: overdue, overdueTotal: overdueTotal, canEdit: canEdit, onDaily: () => context.push('/calendar/daily/${dateKey(_day)}')),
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
                label: context.l10n.dayAddToDay,
                child: GestureDetector(
                  onTap: _add,
                  child: Container(width: AppTokens.d56, height: AppTokens.d56, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.d18), boxShadow: t.elev2), child: AppIcon('plus', color: t.primaryInk)),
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
  const _Week({required this.taskIndex, required this.day, required this.today, required this.firstDay, required this.labels, required this.index, required this.onSelect});
  final DateTime day, today;
  final int firstDay;
  final CalendarLabels labels;
  final EventIndex? index;
  final TaskIndex? taskIndex;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final start = weekStart(day, firstDay: firstDay);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s3, AppTokens.sHalf, AppTokens.s3, AppTokens.s2),
      // Dải 7 ngày dày đặc, giống lưới tháng: chữ trong ô không phóng quá 1.3 lần (Q347).
      child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Row(children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final d = addDays(start, i);
            final isToday = sameDay(d, today), isSel = sameDay(d, day);
            final ne = index?.on(d).length ?? 0, nt = taskIndex?.on(d).length ?? 0;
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
                    margin: const EdgeInsets.symmetric(horizontal: AppTokens.sHalf),
                    decoration: BoxDecoration(color: isSel ? t.primarySoft : null, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(labels.dowShort(d.weekday), maxLines: 1, style: ts(isSel ? t.primary : t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                      const SizedBox(height: AppTokens.sHalf),
                      Container(width: AppTokens.d34, height: AppTokens.d34, alignment: Alignment.center, decoration: BoxDecoration(color: isToday ? t.accent : (isSel ? t.primary : null), shape: BoxShape.circle), child: Text('${d.day}', style: ts(isToday ? t.onAccent : (isSel ? t.primaryInk : t.ink), AppTokens.tBody, w: FontWeight.w800, h: 1))),
                      const SizedBox(height: AppTokens.sHalf),
                      SizedBox(
                        height: AppTokens.s1h,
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
      ])),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(width: AppTokens.d5, height: AppTokens.d5, margin: const EdgeInsets.symmetric(horizontal: AppTokens.d1p5), decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.s4, bottom: AppTokens.s2),
      child: Row(children: [Expanded(child: Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))), ?trailing]),
    );
  }
}

class _Main extends ConsumerWidget {
  const _Main({required this.day, required this.today, required this.nowMinutes, required this.labels, required this.events, required this.tasks, required this.dayTasks, required this.overdue, required this.overdueTotal, required this.canEdit, required this.onDaily});
  final DateTime day, today;
  final int nowMinutes;
  final CalendarLabels labels;
  final List<CalendarEvent> events;
  final AsyncValue<TasksData> tasks;
  final List<DayTask> dayTasks, overdue;
  final int overdueTotal;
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
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1),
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
          padding: const EdgeInsets.only(bottom: AppTokens.s2),
          child: ExcludeSemantics(
            child: Row(children: [
              SizedBox(width: AppTokens.d52, child: Text(labels.hm(DateTime(2000, 1, 1, nowMinutes ~/ 60, nowMinutes % 60)), textAlign: TextAlign.right, style: ts(t.danger, AppTokens.tXs, w: FontWeight.w700))),
              const SizedBox(width: AppTokens.s2),
              Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle)),
              Expanded(child: Container(height: AppTokens.sHalf, color: t.danger)),
            ]),
          ),
        );
    for (final (m, w) in items) {
      if (!nowPlaced && m > nowMinutes) {
        rows.add(nowRow());
        nowPlaced = true;
      }
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.s2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: AppTokens.d52, child: Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(labels.hm(DateTime(2000, 1, 1, m ~/ 60, m % 60)), textAlign: TextAlign.right, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)))),
          const SizedBox(width: AppTokens.s2),
          Expanded(child: w),
        ]),
      ));
    }
    if (!nowPlaced) rows.add(nowRow());

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _SectionHeader(
        title: context.l10n.dayDailyNote,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('users', color: t.ink2), const SizedBox(width: AppTokens.s1), Text(context.l10n.dayShared, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700))]),
        ),
      ),
      // Ghi chú hằng ngày thật (Q168): có chữ thì hiện dòng đầu, chưa có (hoặc còn trống) thì mời viết; chạm mở màn soạn.
      Builder(builder: (context) {
        final daily = ref.watch(dailyNoteProvider(dateKey(day))).value;
        final preview = daily == null ? '' : dailyPreview(dailyNoteText(daily));
        // Chỉ đọc mà chưa có chữ thì không có gì để mở: không mời viết, không phải nút.
        final opens = canEdit || preview.isNotEmpty;
        final none = canEdit ? context.l10n.dayDailyNone(labels.dayMonth(day)) : context.l10n.dayDailyNoneReadOnly(labels.dayMonth(day));
        return Semantics(
          button: opens,
          label: preview.isEmpty ? none : preview,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: opens ? onDaily : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.d64),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line, width: AppTokens.d1p5)),
              child: Row(children: [
                AppIcon(preview.isEmpty && canEdit ? 'plus' : 'note', color: t.ink3),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(preview.isEmpty ? none : preview, style: ts(preview.isEmpty ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w700))),
              ]),
            ),
          ),
        );
      }),
      _SectionHeader(title: context.l10n.dayTasksDue, trailing: Text('$doneCount/${dayTasks.length}', style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700))),
      if (tasks.hasError && !tasks.hasValue)
        StateBlock(
          art: const ToneArt(icon: 'alert', tone: NoteTone.danger, size: 72),
          title: context.l10n.dayTasksFailedTitle,
          text: tasks.error is TaskException ? context.l10n.errMsg((tasks.error! as TaskException).message) : context.l10n.calErrorFallback,
          actions: [PillButton(label: context.l10n.dayRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(tasksProvider))],
        )
      else if (tasks.isLoading && !tasks.hasValue)
        const NotesSkeleton()
      else
        paper([
          if (overdue.isNotEmpty) ...[
            Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(context.l10n.dayOverdue.toUpperCase(), style: ts(t.danger, AppTokens.tXs, w: FontWeight.w800))),
            for (final x in overdue) TaskLine(task: x, labels: labels, canEdit: canEdit, overdue: true),
            if (overdueTotal > overdue.length) Padding(padding: const EdgeInsets.only(left: AppTokens.s3, bottom: AppTokens.s2), child: Text(context.l10n.dayOverdueMore(overdueTotal - overdue.length), style: ts(t.danger, AppTokens.tXs))),
          ],
          if (dayTasks.isEmpty && overdue.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s6), child: Column(children: [AppIcon('check', size: 32, color: t.ink3), const SizedBox(height: AppTokens.s2), Text(context.l10n.dayNoTasks, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm))])),
          for (final x in untimed) TaskLine(task: x, labels: labels, canEdit: canEdit),
        ]),
      _SectionHeader(title: context.l10n.dayEvents),
      if (allDay.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.s2),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in allDay)
              Semantics(
                button: true,
                label: '${e.title}, ${context.l10n.dayAllDay.toLowerCase()}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push(eventPathOf(e)),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                    decoration: BoxDecoration(color: Color.alphaBlend(palette[e.colorIndex % palette.length].withValues(alpha: .22), t.surface), borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [Text('${context.l10n.dayAllDay} · ', style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)), Flexible(child: Text(e.title, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)))]),
                  ),
                ),
              ),
          ]),
        ),
      if (events.isEmpty && timed.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s6), child: Text(context.l10n.dayNoEvents, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)))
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
        label: '${e.title}, $range${live ? ', ${context.l10n.dayLive.toLowerCase()}' : ''}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push(eventPathOf(e)),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2h),
            decoration: BoxDecoration(color: Color.alphaBlend(color.withValues(alpha: .16), t.surface), borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: color.withValues(alpha: .3))),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(width: AppTokens.d4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.rGrab))),
                const SizedBox(width: AppTokens.s2h),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                    const SizedBox(height: AppTokens.sHalf),
                    Wrap(spacing: 6, children: [
                      Text(range, style: ts(t.ink2, AppTokens.tXs)),
                      if (live)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                          decoration: BoxDecoration(color: t.danger, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                          child: Text(context.l10n.dayLive, style: ts(t.onColor, AppTokens.tXs, w: FontWeight.w800)),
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
      child: TaskLine(task: task, labels: labels, canEdit: canEdit, compact: true),
    );
  }
}

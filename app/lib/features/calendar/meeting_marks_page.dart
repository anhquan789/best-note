import '../../core/widgets/busy_lock.dart';
import '../../core/widgets/route_guard.dart';
import '../../core/widgets/sheet_message.dart';
import 'package:flutter/material.dart';
import '../../core/state/today.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/meeting/meeting_marks.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/meeting_providers.dart';
import '../../data/repositories/calendar_repository.dart' show CalendarException;
import 'event_paths.dart';
import '../../l10n/l10n.dart';

/// SCR-MEET-MARKS (Gói WP-10, lát 1) — Họp và ghi chú: dải tuần với dấu ghi chú, bộ lọc Tất cả / Có ghi chú / Chưa có ghi chú,
/// xem trước ghi chú, danh sách theo ngày (±14 ngày), ghi nhanh cho cuộc họp đã qua (editor+).
/// Trạng thái: default, rỗng, không khớp bộ lọc, đang tải, lỗi, ngoại tuyến, chỉ xem. Từ đây mở Tìm trong ghi chú họp (SCR-MEET-FIND) và Việc từ cuộc họp (SCR-MEET-TODO).
class MeetingMarksPage extends ConsumerStatefulWidget {
  const MeetingMarksPage({super.key});

  @override
  ConsumerState<MeetingMarksPage> createState() => _MeetingMarksPageState();
}

class _MeetingMarksPageState extends ConsumerState<MeetingMarksPage> {
  var _filter = MeetingFilter.all;
  var _preview = true;
  final _dayKeys = <String, GlobalKey>{};

  static String _dayId(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _quick(MeetingEntry e) {
    final messenger = ScaffoldMessenger.of(context);
    return showEventSheet<void>(context, (_) => _QuickSheet(entry: e, messenger: messenger));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final async = ref.watch(meetingEntriesProvider);
    final now = watchToday(ref);
    final today = DateTime(now.year, now.month, now.day);

    Widget body;
    final all = async.asData?.value;
    if (all == null) {
      body = async.hasError
          ? StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: context.l10n.meetingErrorTitle,
              text: '',
              actions: [PillButton(label: context.l10n.meetingRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(calendarProvider))],
            )
          : const NotesSkeleton();
    } else {
      final shown = applyMeetingFilter(all, _filter);
      final counts = meetingCounts(all);
      final byDay = <DateTime, List<MeetingEntry>>{};
      for (final e in shown) {
        (byDay[e.day] ??= []).add(e);
      }
      final days = byDay.keys.toList()..sort();
      Widget chip(String k, String label, MeetingFilter f) => Semantics(
            button: true,
            selected: _filter == f,
            label: label,
            excludeSemantics: true, onTap: () => setState(() => _filter = f),
            child: GestureDetector(
              key: Key(k),
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _filter = f),
              child: _Chip(label: label, on: _filter == f),
            ),
          );
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          container: true,
          label: context.l10n.meetingWeekGroup,
          child: Row(children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: _DayCell(
                  key: Key('mk-day-${_dayId(DateTime(today.year, today.month, today.day + i))}'),
                  day: DateTime(today.year, today.month, today.day + i),
                  isToday: i == 0,
                  label: '${labels.dowLong(DateTime(today.year, today.month, today.day + i).weekday)} ${DateTime(today.year, today.month, today.day + i).day}/${DateTime(today.year, today.month, today.day + i).month}',
                  dow: labels.dowShort(DateTime(today.year, today.month, today.day + i).weekday),
                  marks: [for (final e in all) if (e.day == DateTime(today.year, today.month, today.day + i)) e.mark],
                  onTap: () {
                    final k = _dayKeys[_dayId(DateTime(today.year, today.month, today.day + i))]?.currentContext;
                    if (k == null || !byDay.containsKey(DateTime(today.year, today.month, today.day + i))) {
                      _toast(context.l10n.meetingNoMeetingThatDay);
                    } else {
                      Scrollable.ensureVisible(k, duration: context.motion.slow, curve: AppMotion.standard);
                    }
                  },
                ),
              ),
          ]),
        ),
        const SizedBox(height: AppTokens.s3),
        Semantics(
          container: true,
          label: context.l10n.meetingFilterGroup,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              chip('mk-f-all', context.l10n.meetingAll(counts.all), MeetingFilter.all),
              const SizedBox(width: AppTokens.s2),
              chip('mk-f-has', context.l10n.meetingWithNote(counts.withNote), MeetingFilter.withNote),
              const SizedBox(width: AppTokens.s2),
              chip('mk-f-miss', context.l10n.meetingWithoutNote(counts.withoutNote), MeetingFilter.withoutNote),
              const SizedBox(width: AppTokens.s2),
              Semantics(
                button: true,
                toggled: _preview,
                label: context.l10n.meetingPreview,
                excludeSemantics: true, onTap: () => setState(() => _preview = !_preview),
                child: GestureDetector(key: const Key('mk-preview'), behavior: HitTestBehavior.opaque, onTap: () => setState(() => _preview = !_preview), child: _Chip(label: context.l10n.meetingPreview, on: _preview, check: true)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: AppTokens.s3),
        if (all.isEmpty)
          StateBlock(art: const ToneArt(icon: 'calendar', tone: NoteTone.neutral), title: context.l10n.meetingEmptyTitle, text: '', actions: const [])
        else if (shown.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s8), child: Text(context.l10n.meetingNoMatch, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tBody)))
        else ...[
          for (final d in days)
            Container(
              key: _dayKeys.putIfAbsent(_dayId(d), GlobalKey.new),
              margin: const EdgeInsets.only(bottom: AppTokens.s3),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                  color: d == today ? t.accentSoft : t.surface2,
                  child: Row(children: [
                    Expanded(child: Semantics(header: true, child: Text(labels.dayLabel(d), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)))),
                    Text(d == today ? context.l10n.meetingToday : d == DateTime(today.year, today.month, today.day - 1) ? context.l10n.meetingYesterday : d == DateTime(today.year, today.month, today.day + 1) ? context.l10n.meetingTomorrow : '', style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                  ]),
                ),
                for (var i = 0; i < byDay[d]!.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  _Row(
                    entry: byDay[d]![i],
                    start: labels.hm(wallTime(byDay[d]![i].event.startUtc!, tz)),
                    end: labels.hm(wallTime(byDay[d]![i].event.endUtc!, tz)),
                    preview: _preview,
                    canQuick: canEdit,
                    onOpen: () => context.push(eventPathOf(byDay[d]![i].event)),
                    onQuick: () => _quick(byDay[d]![i]),
                  ),
                ],
              ]),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppTokens.s2),
            child: Wrap(spacing: AppTokens.s4, runSpacing: AppTokens.s2, children: [
              _Legend(mark: MeetingMark.hasNote, label: context.l10n.meetingLegendHas),
              _Legend(mark: MeetingMark.missed, label: context.l10n.meetingLegendMissed),
              _Legend(mark: MeetingMark.upcoming, label: context.l10n.meetingLegendUpcoming),
            ]),
          ),
        ],
      ]);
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
                label: context.l10n.meetingBack,
                excludeSemantics: true, onTap: () => context.canPop() ? context.pop() : context.go('/calendar'),
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => context.canPop() ? context.pop() : context.go('/calendar'), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink)))),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.meetingTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
              Semantics(
                button: true,
                label: context.l10n.meetingFindEntry,
                excludeSemantics: true, onTap: () => context.push('/calendar/meetings/find'),
                child: GestureDetector(key: const Key('mk-find'), behavior: HitTestBehavior.opaque, onTap: () => context.push('/calendar/meetings/find'), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('search', color: t.ink)))),
              ),
              Semantics(
                button: true,
                label: context.l10n.meetingTasksEntry,
                excludeSemantics: true, onTap: () => context.push('/calendar/meetings/tasks'),
                child: GestureDetector(key: const Key('mk-tasks'), behavior: HitTestBehavior.opaque, onTap: () => context.push('/calendar/meetings/tasks'), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('checklist', color: t.ink)))),
              ),
            ]),
          ),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s2),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [AppIcon.sm('cloud_off', color: t.warn), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.meetingOffline, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4)))]),
            ),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [body])),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, this.check = false});
  final String label;
  final bool on, check;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary, width: 2) : null),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (check && on) ...[AppIcon.sm('check', color: t.primary), const SizedBox(width: AppTokens.s1)],
        Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700)),
      ]),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.mark);
  final MeetingMark mark;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: AppTokens.s1h,
      height: AppTokens.s1h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (mark) { MeetingMark.hasNote => t.primary, MeetingMark.missed => Colors.transparent, MeetingMark.upcoming => t.surface3 },
        border: mark == MeetingMark.missed ? Border.all(color: t.ink3, width: 1.5) : null,
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({super.key, required this.day, required this.isToday, required this.label, required this.dow, required this.marks, required this.onTap});
  final DateTime day;
  final bool isToday;
  final String label, dow;
  final List<MeetingMark> marks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          margin: const EdgeInsets.symmetric(horizontal: AppTokens.sHalf),
          decoration: BoxDecoration(color: isToday ? t.accentSoft : null, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(dow, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700)),
            Text('${day.day}', style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s1),
            SizedBox(height: AppTokens.s2, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final m in marks.take(3)) Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.sHalf), child: _Dot(m))])),
          ]),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.mark, required this.label});
  final MeetingMark mark;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(mainAxisSize: MainAxisSize.min, children: [_Dot(mark), const SizedBox(width: AppTokens.s2), Text(label, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w600))]);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.start, required this.end, required this.preview, required this.canQuick, required this.onOpen, required this.onQuick});
  final MeetingEntry entry;
  final String start, end;
  final bool preview, canQuick;
  final VoidCallback onOpen, onQuick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final e = entry.event;
    Widget pill(String icon, String text, Color fg, Color bg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: fg), const SizedBox(width: AppTokens.s1), Text(text, style: ts(fg, AppTokens.tXs, w: FontWeight.w700))]),
        );
    return Container(
      key: ValueKey('mk-row-${e.id}-${e.startUtc!.millisecondsSinceEpoch}'),
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: AppTokens.s1, decoration: BoxDecoration(color: t.eventColors[e.colorIndex % t.eventColors.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
          const SizedBox(width: AppTokens.s3),
          SizedBox(width: AppTokens.touchLg + AppTokens.s4, child: Text('$start\n$end', style: ts(t.ink3, AppTokens.tXs, h: 1.5))),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(
                button: true,
                label: e.title,
                excludeSemantics: true, onTap: onOpen,
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onOpen, child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touchMin), child: Align(alignment: Alignment.centerLeft, child: Text(e.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.35))))),
              ),
              Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s1, children: [
                if (entry.mark == MeetingMark.hasNote) pill('note', context.l10n.meetingNote, t.primary, t.primarySoft),
                if (entry.mark == MeetingMark.hasNote && entry.openTasks > 0) pill('checklist', context.l10n.meetingOpenTasks(entry.openTasks), t.warn, t.warnSoft),
                if (entry.mark == MeetingMark.missed) pill('note', context.l10n.meetingNoNote, t.ink2, t.surface3),
              ]),
              if (preview && entry.preview.isNotEmpty) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(entry.preview, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
              if (canQuick && entry.mark == MeetingMark.missed)
                Padding(
                  padding: const EdgeInsets.only(top: AppTokens.s2),
                  child: KeyedSubtree(key: ValueKey('mk-quick-${e.id}-${e.startUtc!.millisecondsSinceEpoch}'), child: PillButton(label: context.l10n.meetingQuick, kind: BtnKind.tonal, leading: 'edit', expand: false, small: true, height: AppTokens.touch, onTap: onQuick)),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _QuickSheet extends ConsumerStatefulWidget {
  const _QuickSheet({required this.entry, required this.messenger});
  final MeetingEntry entry;
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_QuickSheet> createState() => _QuickSheetState();
}

class _QuickSheetState extends ConsumerState<_QuickSheet> with CloseWhenShown {
  final _text = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n; // bảng có thể đóng trước khi lưu xong
    try {
      await ref.read(meetingQuickNoteProvider)(widget.entry, _text.text);
      if (mounted) closeWhenShown();
      widget.messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.meetingSaved(widget.entry.event.title))));
    } on CalendarException catch (e) {
      if (!mounted || isClosed(context)) {
        widget.messenger // bảng đã đóng: báo ở trang phía dưới
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
        return;
      }
      setState(() => _busy = false);
      showSheetMessage(context, l10n.errMsg(e.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    final e = widget.entry.event;
    final s = wallTime(e.startUtc!, tz);
    return SheetFrame(
      title: context.l10n.meetingQuickTitle,
      body: BusyLock(busy: _busy, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${e.title} · ${labels.dayLabel(s)} ${labels.hm(s)}', style: ts(t.ink2, AppTokens.tSm)),
        const SizedBox(height: AppTokens.s3),
        Semantics(
          label: context.l10n.meetingQuickField,
          textField: true,
          child: TextField(
            key: const Key('mk-quick-text'),
            readOnly: _busy,
            controller: _text,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            style: ts(t.ink, AppTokens.tBody, h: 1.5),
            decoration: InputDecoration(
              hintText: context.l10n.meetingQuickHint,
              hintStyle: ts(t.ink3, AppTokens.tBody),
              filled: true,
              fillColor: t.surface2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTokens.rMd), borderSide: BorderSide.none),
            ),
          ),
        ),
      ])),
      actions: Row(children: [
        Expanded(child: PillButton(label: context.l10n.meetingLater, kind: BtnKind.outline, onTap: _busy ? null : () => Navigator.of(context).pop())),
        const SizedBox(width: AppTokens.s2),
        Expanded(flex: 2, child: KeyedSubtree(key: const Key('mk-quick-save'), child: PillButton(label: _busy ? context.l10n.meetingSaving : context.l10n.meetingSave, onTap: _busy ? null : _save))),
      ]),
    );
  }
}

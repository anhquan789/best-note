import 'package:flutter/foundation.dart' show kDebugMode;
import 'widgets/range_need.dart';
import '../../data/providers/calendar_range_providers.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/now.dart';
import '../../core/state/prefs.dart' show workingHoursProvider;
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/fake/fake_calendar_repository.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import 'quick_event_sheet.dart';
import 'widgets/calendar_chrome.dart';
import 'widgets/hour_grid.dart';
import '../../core/widgets/swipe_navigator.dart';
import 'event_change.dart';
import 'event_paths.dart';
import '../../l10n/l10n.dart';

/// SCR-CAL-DAY — lịch ngày: dải tuần, tóm tắt, lưới giờ có đường "bây giờ", sự kiện cả ngày ở trên cùng.
/// Trạng thái: default, empty, loading, error, noaccess, ngoại tuyến, chỉ xem, ngày chưa tải về máy.
/// [scenario] chỉ có tác dụng ở debug (prototype `?state=`).
/// TODO(chờ chủ dự án): panel bên (máy tính bảng), việc đến hạn.
class CalendarDayPage extends StatelessWidget {
  const CalendarDayPage({super.key, this.scenario = '', this.initialDay, this.jump = ''});
  final String scenario;
  final DateTime? initialDay;

  /// Đổi giá trị = một lần "nhảy tới" mới (chạm thông báo): màn đang mở chọn lại [initialDay], trống thì hôm nay.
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
    if (!kDebugMode || s == null) return _DayView(initialDay: initialDay, jump: jump);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _DayView(initialDay: initialDay, jump: jump));
  }
}

class _DayView extends ConsumerStatefulWidget {
  const _DayView({this.initialDay, this.jump = ''});
  final DateTime? initialDay;
  final String jump;

  @override
  ConsumerState<_DayView> createState() => _DayViewState();
}

class _DayViewState extends ConsumerState<_DayView> {
  late DateTime _selected;
  late final ScrollController _scroll;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _selected = dayOf(widget.initialDay ?? ref.read(viewerNowProvider));
    _scroll = ScrollController();
  }

  @override
  void didUpdateWidget(_DayView old) {
    super.didUpdateWidget(old);
    if (widget.jump == old.jump && widget.initialDay == old.initialDay) return;
    _selected = dayOf(widget.initialDay ?? ref.read(viewerNowProvider));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _shift(int n) => setState(() => _selected = addDays(_selected, n));

  /// "Hôm nay" và "bây giờ" lấy từ [viewerNowProvider] (cập nhật mỗi phút, qua nửa đêm đổi ngày).
  DateTime get _today => dayOf(ref.read(viewerNowProvider));

  int _nowMinutes() {
    final n = ref.read(viewerNowProvider);
    return n.hour * 60 + n.minute;
  }

  /// Lần đầu có lưới: hôm nay cuộn tới trước "bây giờ" 100 phút, ngày khác cuộn tới 07:30 (như prototype).
  void _scrollOnce() {
    if (_scrolled) return;
    _scrolled = true;
    final mins = sameDay(_selected, _today) ? _nowMinutes() - 100 : 450;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo((mins / 60 * AppTokens.calHourH).clamp(0.0, _scroll.position.maxScrollExtent));
    });
  }

  void _onSwitch(int i) {
    switch (i) {
      case 1:
        context.go('/calendar/week?d=${dateKey(_selected)}');
      case 2:
        context.go('/calendar?d=${dateKey(_selected)}');
      case 3:
        context.go('/calendar/list?d=${dateKey(_selected)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    ref.watch(viewerNowProvider);
    // Qua nửa đêm: nếu đang xem đúng "hôm nay" cũ thì theo sang ngày mới; đang xem ngày khác thì giữ nguyên.
    ref.listen(viewerNowProvider, (prev, next) {
      if (prev != null && !sameDay(prev, next) && sameDay(_selected, prev)) setState(() => _selected = dayOf(next));
    });
    final data = ref.watch(calendarProvider);
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final firstDay = ref.watch(firstDayProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final calendar = data.asData?.value;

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

    needCalendarRange(context, ref, calendar, addDays(_selected, -7), addDays(_selected, 7));
    final covered = calendar?.loaded(_selected) ?? false;
    final loaded = covered || (calendar?.local ?? false);
    final events = covered ? calendar!.on(_selected, tz: tz) : const <CalendarEvent>[];
    final waiting = (calendar?.local ?? false) && events.isEmpty && ref.watch(firstPullPendingProvider);
    if (state == null && loaded) _scrollOnce();

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            CalendarHeader(canEdit: canEdit, onSearch: () => openCalendarSearch(context), onMore: () => showCalendarMore(context)),
            if (offline) CalendarOfflineBanner(onDetails: () => context.push('/calendar/offline')),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              CalendarSwitch(active: 0, onSelect: _onSwitch),
              CalendarTitleRow(
                onNewEvent: canEdit ? () => showQuickEvent(context, day: _selected) : null,
                title: labels.dayLabel(_selected),
                calm: sameDay(_selected, _today),
                onPrev: () => _shift(-1),
                onNext: () => _shift(1),
                onToday: () => setState(() => _selected = _today),
              ),
              _Strip(selected: _selected, today: _today, firstDay: firstDay, labels: labels, onSelect: (d) => setState(() => _selected = d)),
              _Summary(day: _selected, today: _today, events: events, loaded: loaded && !waiting, isEmpty: calendar!.events.isEmpty, tz: tz, labels: labels, nowMinutes: _nowMinutes()),
              Expanded(
                child: loaded
                    ? SwipeNavigator(onStep: _shift, child: HourGrid(workingHours: ref.watch(workingHoursProvider), onTapEvent: (e) => context.push(eventPathOf(e)), onCreateRange: canEdit ? (d, s, e) => showQuickEvent(context, day: d, startMinutes: s, durationMinutes: e - s) : null, onChangeEvent: canEdit ? (ev, d, s, e) => saveDraggedTimes(context, ref, ev, d, s, e) : null, controller: _scroll, days: [_selected], events: [events], tz: tz, labels: labels, today: _today, nowMinutes: _nowMinutes()))
                    : const SizedBox.shrink(),
              ),
            ],
          ]),
          if (state == null && canEdit)
            Positioned(
              right: AppTokens.s4,
              bottom: AppTokens.s4,
              child: Semantics(
                button: true,
                label: context.l10n.calCreateEvent,
                child: GestureDetector(
                  onTap: () => showQuickEvent(context, day: _selected),
                  child: Container(width: AppTokens.touchLg, height: AppTokens.touchLg, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.d18), boxShadow: t.elev2), child: AppIcon('plus', color: t.primaryInk)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.selected, required this.today, required this.firstDay, required this.labels, required this.onSelect});
  final DateTime selected, today;
  final int firstDay;
  final CalendarLabels labels;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final start = weekStart(selected, firstDay: firstDay);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s2, 0, AppTokens.s2, AppTokens.s2),
      // Dải 7 ngày dày đặc: chữ trong ô không phóng quá 1.3 lần (Q347).
      child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Row(children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final d = addDays(start, i);
            final isToday = sameDay(d, today), isSel = sameDay(d, selected);
            final bg = isToday ? t.accent : (isSel ? t.primary : null);
            final fg = isToday ? t.onAccent : (isSel ? t.primaryInk : t.ink);
            return Expanded(
              child: Semantics(
                button: true,
                selected: isSel,
                label: labels.dayLabel(d),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(d),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(labels.dowShort(d.weekday), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w600)),
                      const SizedBox(height: AppTokens.sHalf),
                      Container(width: AppTokens.s8, height: AppTokens.s8, alignment: Alignment.center, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: FittedBox(fit: BoxFit.scaleDown, child: Text('${d.day}', style: ts(fg, AppTokens.tSm, w: FontWeight.w600, h: 1)))),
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

class _Summary extends StatelessWidget {
  const _Summary({required this.day, required this.today, required this.events, required this.loaded, required this.isEmpty, required this.tz, required this.labels, required this.nowMinutes});
  final DateTime day, today;
  final List<CalendarEvent> events;
  final bool loaded, isEmpty;
  final String tz;
  final CalendarLabels labels;
  final int nowMinutes;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget note(String icon, String text) => Container(
          margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(children: [AppIcon.sm(icon, color: t.ink2), const SizedBox(width: AppTokens.s2), Expanded(child: Text(text, style: ts(t.ink2, AppTokens.tSm, h: 1.4)))]),
        );
    if (!loaded) return note('cloud_off', context.l10n.calDayNotLoaded);
    if (isEmpty) return note('calendar', context.l10n.calDayEmptyHint);

    CalendarEvent? next;
    if (sameDay(day, today)) {
      for (final e in events) {
        if (e.allDay) continue;
        final s = e.startIn(tz);
        if (s.hour * 60 + s.minute > nowMinutes) {
          next = e;
          break;
        }
      }
    }
    final withNotes = events.where((e) => e.noteId.isNotEmpty).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (next != null)
        Builder(builder: (_) {
          final s = next!.startIn(tz);
          final mins = s.hour * 60 + s.minute - nowMinutes;
          return Container(
            constraints: const BoxConstraints(minHeight: 48),
            margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
            decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
            child: Row(children: [
              Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle)),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(next.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w600))),
              const SizedBox(width: AppTokens.s2),
              Text(labels.startsIn(mins), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w600)),
            ]),
          );
        }),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
        child: Text(labels.eventCount(events.length) + (withNotes > 0 ? ' · ${labels.withNotes(withNotes)}' : ''), style: ts(t.ink3, AppTokens.tSm)),
      ),
    ]);
  }
}

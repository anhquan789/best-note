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
import 'widgets/week_drag_hint_card.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/setup_flow.dart';
import '../../core/widgets/swipe_navigator.dart';
import 'event_change.dart';
import 'event_paths.dart';
import '../../l10n/l10n.dart';

/// SCR-CAL-WEEK — lịch tuần: 7 cột có tiêu đề ngày, hàng "Cả ngày", lưới giờ, đường "bây giờ".
/// Chạm tiêu đề ngày để mở lịch ngày của ngày đó. Trạng thái: default, empty, loading, error, noaccess, ngoại tuyến, chỉ xem, tuần chưa tải về máy.
/// [scenario] chỉ có tác dụng ở debug (prototype `?state=`).
class CalendarWeekPage extends StatelessWidget {
  const CalendarWeekPage({super.key, this.scenario = '', this.initialDay});
  final String scenario;
  final DateTime? initialDay;

  static const _scenarios = {
    'empty': FakeCalendarScenario.empty,
    'loading': FakeCalendarScenario.loading,
    'error': FakeCalendarScenario.error,
    'noaccess': FakeCalendarScenario.noAccess,
  };

  @override
  Widget build(BuildContext context) {
    final s = _scenarios[scenario];
    if (!kDebugMode || s == null) return _WeekView(initialDay: initialDay);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _WeekView(initialDay: initialDay));
  }
}

class _WeekView extends ConsumerStatefulWidget {
  const _WeekView({this.initialDay});
  final DateTime? initialDay;

  @override
  ConsumerState<_WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends ConsumerState<_WeekView> {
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
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// "Hôm nay" và "bây giờ" lấy từ [viewerNowProvider] (cập nhật mỗi phút, qua nửa đêm đổi ngày).
  DateTime get _today => dayOf(ref.read(viewerNowProvider));

  int _nowMinutes() {
    final n = ref.read(viewerNowProvider);
    return n.hour * 60 + n.minute;
  }

  /// Lần đầu có lưới: tuần chứa hôm nay cuộn tới trước "bây giờ" 90 phút, tuần khác tới 07:30 (như prototype).
  void _scrollOnce(bool containsToday) {
    if (_scrolled) return;
    _scrolled = true;
    final mins = containsToday ? _nowMinutes() - 90 : 450;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo((mins / 60 * AppTokens.calHourHDense).clamp(0.0, _scroll.position.maxScrollExtent));
    });
  }

  void _onSwitch(int i) {
    switch (i) {
      case 0:
        context.go('/calendar/day?d=${dateKey(_selected)}');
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
    // Qua nửa đêm: nếu đang chọn đúng "hôm nay" cũ thì theo sang ngày mới (tuần tự đổi nếu sang tuần mới); chọn ngày khác thì giữ nguyên.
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

    final start = weekStart(_selected, firstDay: firstDay);
    final days = [for (var i = 0; i < 7; i++) addDays(start, i)];
    final sameWeek = sameDay(start, weekStart(_today, firstDay: firstDay));
    needCalendarRange(context, ref, calendar, days.first, days.last);
    final covered = calendar?.loaded(days.first) ?? false;
    final loaded = covered || (calendar?.local ?? false);
    final events = [for (final d in days) covered ? calendar!.on(d, tz: tz) : const <CalendarEvent>[]];
    final waiting = (calendar?.local ?? false) && events.every((e) => e.isEmpty) && ref.watch(firstPullPendingProvider);
    if (state == null && loaded) _scrollOnce(sameWeek);

    void markHintSeen() {
      if (ref.read(scopedSettingsProvider).valueOf(defWeekDragHintSeen) != true) ref.read(scopedSettingsProvider.notifier).set(defWeekDragHintSeen, true);
    }

    final showHint = canEdit && loaded && ref.watch(scopedSettingsProvider).valueOf(defWeekDragHintSeen) != true;

    Widget note(String icon, String text) => Container(
          margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(children: [AppIcon.sm(icon, color: t.ink2), const SizedBox(width: AppTokens.s2), Expanded(child: Text(text, style: ts(t.ink2, AppTokens.tSm, h: 1.4)))]),
        );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            CalendarHeader(canEdit: canEdit, onSearch: () => openCalendarSearch(context), onMore: () => showCalendarMore(context)),
            // Chữ lớn làm dải ngoại tuyến cao: giới hạn lại và cho cuộn để lịch còn chỗ, không tràn (Q350).
            if (offline)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .2),
                child: SingleChildScrollView(child: CalendarOfflineBanner(onDetails: () => context.push('/calendar/offline'))),
              ),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              CalendarSwitch(active: 1, onSelect: _onSwitch),
              CalendarTitleRow(
                onNewEvent: canEdit ? () => showQuickEvent(context, day: _selected) : null,
                title: labels.weekTitle(days.first, days.last),
                calm: sameWeek,
                onPrev: () => setState(() {
                  _selected = addDays(_selected, -7);
                  _scrolled = false;
                }),
                onNext: () => setState(() {
                  _selected = addDays(_selected, 7);
                  _scrolled = false;
                }),
                onToday: () => setState(() {
                  _selected = _today;
                  _scrolled = false;
                }),
              ),
              // Chữ lớn làm dải thông báo cao: giới hạn lại và cho cuộn để lưới giờ còn chỗ, không tràn (Q310).
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .25),
                child: SingleChildScrollView(
                  child: Column(children: [
                    if (!loaded || waiting) note('cloud_off', context.l10n.calWeekNotLoaded) else if (calendar!.events.isEmpty) note('calendar', context.l10n.calWeekEmpty),
                    if (showHint) WeekDragHintCard(onClose: markHintSeen),
                  ]),
                ),
              ),
              Expanded(
                child: loaded
                    ? SwipeNavigator(
                        onStep: (n) => setState(() {
                          _selected = addDays(_selected, 7 * n);
                          _scrolled = false;
                        }),
                        child: HourGrid(
                        workingHours: ref.watch(workingHoursProvider),
                        onTapEvent: (e) => context.push(eventPathOf(e)),
                        onCreateRange: canEdit
                            ? (d, s, e) {
                                markHintSeen();
                                showQuickEvent(context, day: d, startMinutes: s, durationMinutes: e - s);
                              }
                            : null,
                        onChangeEvent: canEdit ? (ev, d, s, e) => saveDraggedTimes(context, ref, ev, d, s, e) : null,
                        controller: _scroll,
                        days: days,
                        events: events,
                        tz: tz,
                        labels: labels,
                        today: _today,
                        nowMinutes: _nowMinutes(),
                        detail: false,
                        dense: true,
                        selected: _selected,
                        onSelectDay: (d) => context.go('/calendar/day?d=${dateKey(d)}'),
                      ))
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
                  child: Container(width: AppTokens.d56, height: AppTokens.d56, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(AppTokens.d18), boxShadow: t.elev2), child: AppIcon('plus', color: t.primaryInk)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

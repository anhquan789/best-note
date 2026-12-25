import 'package:flutter/foundation.dart' show kDebugMode;
import '../../core/widgets/sync_text.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/now.dart';
import '../../core/theme/app_motion.dart';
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
import 'event_paths.dart';
import 'quick_event_sheet.dart';
import 'widgets/calendar_chrome.dart';
import '../../l10n/l10n.dart';

/// SCR-CAL-AGENDA — lịch dạng danh sách: nhóm theo ngày (chỉ ngày có sự kiện, hôm nay luôn hiện), cuộn vô hạn xuống tối đa 150 ngày,
/// "Tải các ngày trước", nút nhảy về hôm nay, tiêu đề tháng đổi theo nhóm đang ở đầu.
/// Trạng thái: default, empty, loading, error, noaccess, ngoại tuyến, chỉ xem.
/// TODO(M4): tải thêm từ repository (hiện lấy trong khoảng đã tải), mở chi tiết sự kiện, ghi chú sự kiện, người tham dự.
class CalendarListPage extends StatelessWidget {
  const CalendarListPage({super.key, this.scenario = '', this.initialDay});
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
    if (!kDebugMode || s == null) return _ListView(initialDay: initialDay);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _ListView(initialDay: initialDay));
  }
}

/// Giới hạn cuộn xuống: 150 ngày kể từ hôm nay (như prototype).
const _limitDays = 150;

class _ListView extends ConsumerStatefulWidget {
  const _ListView({this.initialDay});
  final DateTime? initialDay;

  @override
  ConsumerState<_ListView> createState() => _ListViewState();
}

class _ListViewState extends ConsumerState<_ListView> {
  static const _centerKey = ValueKey('agenda-center');

  final _scroll = ScrollController();
  final _groupKeys = <String, GlobalKey>{};
  late DateTime _selected, _from, _to; // _to: loại trừ
  // Neo: nhóm đầu vùng nhìn lúc mở. Các nhóm trước neo dựng ngược lên, sau neo dựng xuống; neo không đổi khi tải thêm
  // nên chèn thêm ngày phía trên không làm nhảy vị trí đang xem (không cần chỉnh offset).
  DateTime? _anchor;
  bool _showJump = false, _todayAbove = false;
  String _topMonth = '';

  @override
  void initState() {
    super.initState();
    final today = dayOf(ref.read(nowProvider));
    _selected = dayOf(widget.initialDay ?? today);
    _from = _selected.isBefore(today) ? _selected : today;
    _to = addDays(_selected.isAfter(today) ? _selected : today, 21);
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  DateTime get _today => dayOf(ref.read(nowProvider));

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  GlobalKey _keyOf(DateTime d) => _groupKeys.putIfAbsent(dateKey(d), GlobalKey.new);

  /// Khoảng cách từ đỉnh vùng cuộn tới nhóm [d]; null nếu nhóm chưa được dựng (danh sách dựng lười).
  double? _topOf(String key) {
    final ctx = _groupKeys[key]?.currentContext;
    final scroller = _scroll.hasClients ? _scroll.position.context.storageContext.findRenderObject() as RenderBox? : null;
    if (ctx == null || scroller == null) return null;
    return (ctx.findRenderObject() as RenderBox).localToGlobal(Offset.zero, ancestor: scroller).dy;
  }

  bool _measureScheduled = false;

  /// Listener cuộn chạy TRƯỚC khi bố cục cập nhật nên đo vị trí các nhóm sau khung hình (một lần cho mỗi khung).
  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.pixels + _scroll.position.viewportDimension > _scroll.position.maxScrollExtent - 260) _more();
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (mounted) _measure();
    });
  }

  void _measure() {
    if (!_scroll.hasClients) return;
    // Chỉ các nhóm đang được dựng có vị trí; duyệt theo ngày tăng dần.
    String? cur, earliestBuilt;
    for (final k in _groupKeys.keys.toList()..sort()) {
      final top = _topOf(k);
      if (top == null) continue;
      earliestBuilt ??= k;
      if (top <= 64) cur = k;
    }
    final c = cur == null ? null : parseDateKey(cur);
    final month = c == null ? '' : '${c.year}-${c.month}';
    final todayKey = dateKey(_today);
    final todayTop = _topOf(todayKey);
    final viewport = _scroll.position.viewportDimension;
    final visible = todayTop != null && todayTop > -20 && todayTop < viewport - 20;
    // Hôm nay chưa dựng: nằm phía trên nếu sớm hơn nhóm sớm nhất đang dựng.
    final above = todayTop == null ? (earliestBuilt != null && todayKey.compareTo(earliestBuilt) < 0) : todayTop < 0;
    if (month != _topMonth || (!visible) != _showJump || above != _todayAbove) {
      setState(() {
        _topMonth = month;
        _showJump = !visible;
        _todayAbove = above;
      });
    }
  }

  /// Dữ liệu đã nằm trên máy nên thêm ngày ngay, không chờ. TODO(M4): khi cần dữ liệu ngoài khoảng đã tải thì gọi
  /// `CalendarRepository.loadRange` (Future thật, độ trễ mô phỏng đặt trong FakeCalendarRepository, không ở UI).
  void _more() {
    if (!_to.isBefore(addDays(_today, _limitDays))) return;
    setState(() => _to = addDays(_to, 14));
  }

  void _loadEarlier() => setState(() => _from = addDays(_from, -7));

  /// Đưa nhóm [d] lên đầu. Nhóm chưa dựng (ở xa) thì đặt lại neo tại đó và về đầu.
  void _toDay(DateTime d, {bool animate = false}) {
    final ctx = _groupKeys[dateKey(d)]?.currentContext;
    if (ctx != null) {
      // Đo lại khi cuộn xong: thông báo cuộn cuối có thể đến trước khi bố cục ổn định.
      Scrollable.ensureVisible(ctx, alignment: 0, duration: animate ? context.motion.slow : Duration.zero, curve: AppMotion.standard).then((_) => _measureSoon());
      return;
    }
    setState(() {
      _anchor = d;
      _from = d.isBefore(_from) ? d : _from;
      if (!_to.isAfter(d)) _to = addDays(d, 21);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    // Bố cục mới (đổi neo) chỉ ổn định sau vài khung: đo lại ở hai khung kế tiếp.
    _measureSoon();
  }

  void _measureSoon() {
    final b = WidgetsBinding.instance;
    b.addPostFrameCallback((_) {
      if (!mounted) return;
      b.addPostFrameCallback((_) {
        if (mounted) _measure();
      });
      b.scheduleFrame();
    });
    b.scheduleFrame();
  }

  void _onSwitch(int i) {
    switch (i) {
      case 0:
        context.go('/calendar/day?d=${dateKey(_selected)}');
      case 1:
        context.go('/calendar/week?d=${dateKey(_selected)}');
      case 2:
        context.go('/calendar?d=${dateKey(_selected)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Chỉ theo dõi NGÀY hôm nay (đổi một lần mỗi ngày), không theo từng phút: danh sách không dựng lại theo tick phút.
    final today = ref.watch(nowProvider.select((n) => dayOf(n)));
    final data = ref.watch(calendarProvider);
    final index = ref.watch(eventIndexProvider);
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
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
    final isEmpty = calendar != null && calendar.events.isEmpty;

    // Các ngày hiển thị (chỉ ngày có sự kiện, hôm nay luôn có), tra bằng chỉ mục nên rẻ.
    final days = <DateTime>[];
    if (index != null && !isEmpty) {
      for (var d = _from; d.isBefore(_to); d = addDays(d, 1)) {
        if (sameDay(d, today) || index.on(d).isNotEmpty) days.add(d);
      }
    }
    if (_anchor == null && days.isNotEmpty) {
      _anchor = days.firstWhere((d) => !d.isBefore(_selected), orElse: () => days.last);
    }
    final anchor = _anchor;
    final after = anchor == null ? const <DateTime>[] : days.where((d) => !d.isBefore(anchor)).toList();
    final before = anchor == null ? const <DateTime>[] : days.where((d) => d.isBefore(anchor)).toList().reversed.toList();

    Widget group(DateTime d) => _Group(onOpen: (e) => context.push(eventPathOf(e)), key: _keyOf(d), day: d, today: today, events: index?.on(d) ?? const [], tz: tz, labels: labels);

    final topDay = _topMonth.isEmpty
        ? _selected
        : (() {
            final p = _topMonth.split('-');
            return DateTime(int.parse(p[0]), int.parse(p[1]));
          })();

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            CalendarHeader(canEdit: canEdit, onSearch: () => _toast(context.l10n.calSearchSoon), onMore: () => _toast(context.l10n.calMoreSoon)),
            if (offline) CalendarOfflineBanner(onDetails: () => _toast(context.l10n.calOfflineDetailsSoon)),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              CalendarSwitch(active: 3, onSelect: _onSwitch),
              CalendarTitleRow(
                onNewEvent: canEdit ? () => showQuickEvent(context, day: _selected) : null,
                title: labels.monthTitle(topDay),
                calm: false,
                showArrows: false,
                onPrev: () {},
                onNext: () {},
                onToday: () {
                  setState(() => _selected = today);
                  _toDay(today, animate: true);
                },
              ),
              Expanded(
                child: isEmpty
                    ? SingleChildScrollView(
                        child: StateBlock(
                          art: const ToneArt(icon: 'calendar', tone: NoteTone.info),
                          title: context.l10n.calEmptyTitle,
                          text: teamCopy(ref, context.l10n.calEmptyText, solo: context.l10n.calEmptyTextSolo),
                          actions: [if (canEdit) PillButton(label: context.l10n.calCreateEvent, leading: 'plus', expand: false, onTap: () => showQuickEvent(context, day: _selected))],
                        ),
                      )
                    : CustomScrollView(
                        controller: _scroll,
                        center: _centerKey,
                        slivers: [
                          // Phía trên neo (dựng ngược lên); phần tử cuối là nút "Tải các ngày trước".
                          SliverList.builder(
                            itemCount: before.length + 1,
                            itemBuilder: (_, i) => i < before.length
                                ? group(before[i])
                                : Padding(
                                    padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
                                    child: Center(child: PillButton(label: context.l10n.calLoadEarlier, kind: BtnKind.tonal, leading: 'chevron_u', expand: false, onTap: _loadEarlier)),
                                  ),
                          ),
                          SliverList.builder(
                            key: _centerKey,
                            itemCount: after.length + 1,
                            itemBuilder: (_, i) => i < after.length
                                ? group(after[i])
                                : Column(children: [_Tail(offline: offline, upTo: addDays(_to, -1), labels: labels), const SizedBox(height: AppTokens.d96)]),
                          ),
                        ],
                      ),
              ),
            ],
          ]),
          if (state == null && !isEmpty && _showJump)
            Positioned(
              left: 0,
              right: 0,
              bottom: AppTokens.s4 + 4,
              child: Center(
                child: Semantics(
                  button: true,
                  label: context.l10n.calBackToToday,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _toDay(today, animate: true),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                      decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(AppTokens.rPill), boxShadow: t.elev2),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        RotatedBox(quarterTurns: _todayAbove ? 0 : 2, child: AppIcon.sm('arrow_up', color: t.ink)),
                        const SizedBox(width: AppTokens.s2),
                        Text(labels.relativeDay(0), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          if (state == null && canEdit && !isEmpty)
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

class _Group extends StatelessWidget {
  final ValueChanged<CalendarEvent> onOpen;
  const _Group({super.key, required this.onOpen, required this.day, required this.today, required this.events, required this.tz, required this.labels});
  final DateTime day, today;
  final List<CalendarEvent> events;
  final String tz;
  final CalendarLabels labels;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isToday = sameDay(day, today);
    final rel = labels.relativeDay(DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays);
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s3),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.stroke),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(
            header: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
              color: isToday ? t.accentSoft : t.surface2,
              child: Row(children: [
                Container(width: AppTokens.d34, height: AppTokens.d34, alignment: Alignment.center, decoration: BoxDecoration(color: isToday ? t.accent : t.surface, shape: BoxShape.circle), child: Text('${day.day}', style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1))),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(labels.agendaDay(day), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(isToday ? t.ink : t.ink2, AppTokens.tSm, w: FontWeight.w700))),
                if (rel.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: AppTokens.s2),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.sHalf),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Text(rel, style: ts(t.ink3, AppTokens.tXs)),
                  ),
              ]),
            ),
          ),
          if (events.isEmpty)
            Padding(padding: const EdgeInsets.all(AppTokens.s4), child: Text(labels.eventCount(0), style: ts(t.ink3, AppTokens.tSm)))
          else
            for (var i = 0; i < events.length; i++) _Row(onTap: () => onOpen(events[i]), event: events[i], tz: tz, labels: labels, divider: i > 0),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final VoidCallback onTap;
  const _Row({required this.onTap, required this.event, required this.tz, required this.labels, required this.divider});
  final CalendarEvent event;
  final String tz;
  final CalendarLabels labels;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final e = event;
    final start = e.allDay ? null : labels.hm(e.startIn(tz)), end = e.allDay ? null : labels.hm(e.endIn(tz));
    return Semantics(
      button: true,
      label: context.l10n.calEventLabel(e.title, e.allDay ? context.l10n.calAllDay.toLowerCase() : context.l10n.calTimeRange(start!, end!)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
        decoration: divider ? BoxDecoration(border: Border(top: BorderSide(color: t.line))) : null,
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: AppTokens.touchLg,
              child: e.allDay
                  ? Align(alignment: Alignment.centerLeft, child: Text(context.l10n.calAllDay, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, h: 1.2)))
                  : Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(start!, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700, h: 1.3)), Text(end!, style: ts(t.ink3, AppTokens.tXs, h: 1.3))]),
            ),
            const SizedBox(width: AppTokens.s3),
            Container(width: AppTokens.d4, margin: const EdgeInsets.symmetric(vertical: AppTokens.sHalf), decoration: BoxDecoration(color: palette[e.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Align(alignment: Alignment.centerLeft, child: Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)))),
          ]),
        ),
      ),
        ),
    );
  }
}

class _Tail extends StatelessWidget {
  const _Tail({required this.offline, required this.upTo, required this.labels});
  final bool offline;
  final DateTime upTo;
  final CalendarLabels labels;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.all(AppTokens.s4),
      child: Text('${offline ? context.l10n.calOfflineTail : ''}${context.l10n.calShownUpTo(labels.fullDate(upTo))}', textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs)),
    );
  }
}

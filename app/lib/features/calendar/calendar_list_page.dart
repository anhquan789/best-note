import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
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
import 'widgets/calendar_chrome.dart';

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
  final _scroll = ScrollController();
  final _groupKeys = <String, GlobalKey>{};
  late DateTime _selected, _from, _to; // _to: loại trừ
  bool _loadingMore = false, _positioned = false, _showJump = false, _todayAbove = false;
  String _topMonth = '';
  Timer? _moreTimer;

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
    _moreTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  DateTime get _today => dayOf(ref.read(nowProvider));

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  GlobalKey _keyOf(DateTime d) => _groupKeys.putIfAbsent(dateKey(d), GlobalKey.new);

  /// Vị trí (khoảng cách từ đỉnh vùng cuộn) của nhóm ngày [d]; null nếu nhóm chưa dựng.
  double? _topOf(DateTime d) {
    final ctx = _groupKeys[dateKey(d)]?.currentContext;
    final scroller = _scroll.hasClients ? _scroll.position.context.storageContext.findRenderObject() as RenderBox? : null;
    if (ctx == null || scroller == null) return null;
    final box = ctx.findRenderObject() as RenderBox;
    return box.localToGlobal(Offset.zero, ancestor: scroller).dy;
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    // Tiêu đề = tháng của nhóm đầu tiên đã chạm mép trên.
    DateTime? cur;
    for (final k in _groupKeys.keys.toList()..sort()) {
      final d = parseDateKey(k)!;
      final top = _topOf(d);
      if (top != null && top <= 64) cur = d;
    }
    final month = cur == null ? '' : '${cur.year}-${cur.month}';
    final today = _today;
    final todayTop = _topOf(today);
    final viewport = _scroll.position.viewportDimension;
    final visible = todayTop != null && todayTop > -20 && todayTop < viewport - 20;
    final above = todayTop == null ? _scroll.offset > 0 && today.isAfter(_from) : todayTop < 0;
    if (month != _topMonth || (!visible) != _showJump || above != _todayAbove) {
      setState(() {
        _topMonth = month;
        _showJump = !visible;
        _todayAbove = above;
      });
    }
    if (_scroll.offset + viewport > _scroll.position.maxScrollExtent - 260) _more();
  }

  void _more() {
    if (_loadingMore || !_to.isBefore(addDays(_today, _limitDays))) return;
    setState(() => _loadingMore = true);
    // TODO(M4): thay bằng tải thật từ repository; độ trễ này mô phỏng như prototype.
    _moreTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _to = addDays(_to, 14);
        _loadingMore = false;
      });
    });
  }

  void _loadEarlier() {
    final before = _scroll.position.maxScrollExtent;
    setState(() => _from = addDays(_from, -7));
    // Giữ nguyên vị trí đang xem sau khi chèn thêm nội dung phía trên.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.offset + _scroll.position.maxScrollExtent - before);
    });
  }

  void _toDay(DateTime d, {bool animate = false}) {
    final ctx = _groupKeys[dateKey(d)]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, alignment: 0, duration: animate ? context.motion.slow : Duration.zero, curve: AppMotion.standard);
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
    ref.watch(nowProvider);
    final data = ref.watch(calendarProvider);
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final calendar = data.asData?.value;
    final today = _today;

    Widget? state;
    if (data.isLoading && !data.hasValue) {
      state = const Padding(padding: EdgeInsets.only(top: 16), child: NotesSkeleton());
    } else if (data.hasError && !data.hasValue) {
      final e = data.error;
      state = e is CalendarException && e.noAccess
          ? StateBlock(art: const ToneArt(icon: 'lock', tone: NoteTone.warn), title: 'Bạn chưa có quyền xem lịch', text: 'Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc cấp quyền.')
          : StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: 'Chưa tải được lịch',
              text: e is CalendarException ? e.message : 'Thử lại khi có mạng.',
              actions: [PillButton(label: 'Thử lại', kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(calendarProvider))],
            );
    }
    final isEmpty = calendar != null && calendar.events.isEmpty;

    if (state == null && calendar != null && !isEmpty && !_positioned) {
      _positioned = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Nhóm đầu tiên có ngày >= ngày đang chọn (hoặc nhóm cuối).
        final keys = _groupKeys.keys.toList()..sort();
        final target = keys.firstWhere((k) => k.compareTo(dateKey(_selected)) >= 0, orElse: () => keys.isEmpty ? '' : keys.last);
        if (target.isNotEmpty) _toDay(parseDateKey(target)!);
        _onScroll();
      });
    }

    final groups = <Widget>[];
    if (calendar != null && !isEmpty) {
      for (var d = _from; d.isBefore(_to); d = addDays(d, 1)) {
        final events = calendar.loaded(d) ? calendar.on(d, tz: tz) : const <CalendarEvent>[];
        final isToday = sameDay(d, today);
        if (events.isEmpty && !isToday) continue;
        groups.add(_Group(key: _keyOf(d), day: d, today: today, events: events, tz: tz, labels: labels));
      }
    }
    final topDay = _topMonth.isEmpty ? _selected : (() {
      final p = _topMonth.split('-');
      return DateTime(int.parse(p[0]), int.parse(p[1]));
    })();

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            CalendarHeader(canEdit: canEdit, onSearch: () => _toast('Tìm sự kiện sẽ có ở bước sau'), onMore: () => _toast('Màn này sẽ có ở bước sau')),
            if (offline) CalendarOfflineBanner(onDetails: () => _toast('Màn xem khi ngoại tuyến sẽ có ở bước sau')),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              CalendarSwitch(active: 3, onSelect: _onSwitch),
              CalendarTitleRow(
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
                          title: 'Chưa có sự kiện nào',
                          text: 'Tạo cuộc họp đầu tiên — cả team sẽ thấy trên lịch.',
                          actions: [if (canEdit) PillButton(label: 'Tạo sự kiện', leading: 'plus', expand: false, onTap: () => _toast('Tạo sự kiện sẽ có ở bước sau'))],
                        ),
                      )
                    : SingleChildScrollView(
                        controller: _scroll,
                        child: Column(children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
                            child: PillButton(label: 'Tải các ngày trước', kind: BtnKind.tonal, leading: 'chevron_u', expand: false, onTap: _loadEarlier),
                          ),
                          ...groups,
                          _Tail(loading: _loadingMore, offline: offline, upTo: addDays(_to, -1), labels: labels),
                          const SizedBox(height: 96),
                        ]),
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
                  label: 'Về hôm nay',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _toDay(today, animate: true),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                      decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(999), boxShadow: t.elev2),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        RotatedBox(quarterTurns: _todayAbove ? 0 : 2, child: AppIcon.sm('arrow_up', color: t.ink)),
                        const SizedBox(width: 8),
                        Text(labels.relativeDay(0), style: ts(t.ink, 14, w: FontWeight.w700)),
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
                label: 'Tạo sự kiện',
                child: GestureDetector(
                  onTap: () => _toast('Tạo sự kiện sẽ có ở bước sau'),
                  child: Container(width: 56, height: 56, alignment: Alignment.center, decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(18), boxShadow: t.elev2), child: AppIcon('plus', color: t.primaryInk)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({super.key, required this.day, required this.today, required this.events, required this.tz, required this.labels});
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
        borderRadius: BorderRadius.circular(AppTokens.rLg - 1),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(
            header: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
              color: isToday ? t.accentSoft : t.surface2,
              child: Row(children: [
                Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: isToday ? t.accent : t.surface, shape: BoxShape.circle), child: Text('${day.day}', style: ts(t.ink, 16, w: FontWeight.w700, h: 1))),
                const SizedBox(width: 12),
                Expanded(child: Text(labels.agendaDay(day), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(isToday ? t.ink : t.ink2, 14, w: FontWeight.w700))),
                if (rel.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(999)),
                    child: Text(rel, style: ts(t.ink3, 12)),
                  ),
              ]),
            ),
          ),
          if (events.isEmpty)
            Padding(padding: const EdgeInsets.all(AppTokens.s4), child: Text(labels.eventCount(0), style: ts(t.ink3, 14)))
          else
            for (var i = 0; i < events.length; i++) _Row(event: events[i], tz: tz, labels: labels, divider: i > 0),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.event, required this.tz, required this.labels, required this.divider});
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
      label: '${e.title}, ${e.allDay ? 'cả ngày' : '$start đến $end'}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
        decoration: divider ? BoxDecoration(border: Border(top: BorderSide(color: t.line))) : null,
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 56,
              child: e.allDay
                  ? Align(alignment: Alignment.centerLeft, child: Text('Cả ngày', style: ts(t.ink3, 12, w: FontWeight.w700, h: 1.2)))
                  : Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(start!, style: ts(t.ink, 14, w: FontWeight.w700, h: 1.3)), Text(end!, style: ts(t.ink3, 12, h: 1.3))]),
            ),
            const SizedBox(width: 12),
            Container(width: 4, margin: const EdgeInsets.symmetric(vertical: 2), decoration: BoxDecoration(color: palette[e.colorIndex % palette.length], borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 12),
            Expanded(child: Align(alignment: Alignment.centerLeft, child: Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w600)))),
          ]),
        ),
      ),
    );
  }
}

class _Tail extends StatelessWidget {
  const _Tail({required this.loading, required this.offline, required this.upTo, required this.labels});
  final bool loading, offline;
  final DateTime upTo;
  final CalendarLabels labels;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (loading) return const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: NotesSkeleton());
    return Padding(
      padding: const EdgeInsets.all(AppTokens.s4),
      child: Text('${offline ? 'Chỉ hiện sự kiện đã tải trên máy · ' : ''}Đã hiện đến ${labels.fullDate(upTo)}', textAlign: TextAlign.center, style: ts(t.ink3, 12)),
    );
  }
}

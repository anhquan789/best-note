import 'dart:math' as math;
import '../../l10n/error_l10n.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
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
import '../../core/theme/app_motion.dart';
import 'quick_event_sheet.dart';
import 'widgets/calendar_chrome.dart';
import 'event_paths.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sheet_parts.dart';

/// SCR-CAL-MONTH — lịch tháng: vuốt ngang đổi tháng, chạm ngày để xem trước, nút Hôm nay.
/// Trạng thái: default, empty, loading, error (thử lại), noaccess, ngoại tuyến, chỉ xem, tháng chưa tải về máy.
/// [scenario] chỉ để thử trạng thái và chỉ có tác dụng ở debug (prototype `?state=`).
/// TODO(M4): tuần/ngày/danh sách, tạo-sửa sự kiện, lặp, múi giờ, ghi chú gắn sự kiện, lớp Google Calendar.
class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key, this.scenario = '', this.initialDay});
  final String scenario;

  /// Ngày được chọn lúc mở (từ màn Ngày); mặc định là hôm nay.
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
    if (!kDebugMode || s == null) return _CalendarView(initialDay: initialDay, openDefaultView: scenario.isEmpty && initialDay == null);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _CalendarView(initialDay: initialDay));
  }
}

const _basePage = 1200;

/// Từ cỡ chữ này trở lên (hệ số) màn tháng chuyển sang bố cục cuộn một khối.
const _largeTextScale = 1.3;

/// Chỗ dành cho hàng tên thứ và dòng "tháng chưa tải" trên lưới khi bố cục cuộn một khối.
const _monthChromeH = AppTokens.touch * 2;

/// Chiều cao vùng lưới tháng khi chữ lớn: đủ 6 hàng, mỗi hàng ≥ vùng chạm tối thiểu + khoảng hở, cộng chỗ cho tên thứ.
const _monthRows = 6;
const _monthLargeGridH = _monthRows * (AppTokens.touchMin + 2 * _cellGap) + _monthChromeH;

class _CalendarView extends ConsumerStatefulWidget {
  const _CalendarView({this.initialDay, this.openDefaultView = false});
  final DateTime? initialDay;

  /// Mở thẳng từ tab Lịch (không có ngày/kịch bản chỉ định): lần đầu mỗi lần vào app thì chuyển sang kiểu xem mặc định đã chọn.
  final bool openDefaultView;

  @override
  ConsumerState<_CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends ConsumerState<_CalendarView> {
  late final DateTime _today, _start;
  late final PageController _pages;
  late DateTime _month, _selected;

  @override
  void initState() {
    super.initState();
    _today = dayOf(ref.read(clockProvider)());
    _start = dayOf(widget.initialDay ?? _today);
    _month = firstOfMonth(_start);
    _selected = _start;
    _pages = PageController(initialPage: _basePage + (_start.year - _today.year) * 12 + _start.month - _today.month);
    if (widget.openDefaultView) {
      // Sau khung hình đầu (không đổi provider trong initState): lần đầu mỗi lần vào app thì chuyển sang kiểu xem mặc định.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !ref.read(calendarOpenedProvider.notifier).take()) return;
        final kind = ref.read(defaultCalendarViewProvider);
        if (kind != CalendarViewKind.month) context.go(kind.route);
      });
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  DateTime _monthOfPage(int page) => addMonths(firstOfMonth(_today), page - _basePage);

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _onPage(int page) {
    final m = _monthOfPage(page);
    setState(() {
      _month = m;
      // Tháng hiện tại thì chọn hôm nay; tháng khác giữ cùng ngày trong tháng (kẹp theo số ngày của tháng).
      _selected = (m.year == _today.year && m.month == _today.month) ? _today : DateTime(m.year, m.month, _selected.day.clamp(1, daysInMonth(m)));
    });
  }

  void _go(int page) => _pages.goTo(context, page);

  void _goToday() {
    if (_month.year == _today.year && _month.month == _today.month) {
      setState(() => _selected = _today);
    } else {
      _go(_basePage);
    }
  }

  void _onSwitch(int i) {
    switch (i) {
      case 0:
        context.go('/calendar/day?d=${dateKey(_selected)}');
      case 1:
        context.go('/calendar/week?d=${dateKey(_selected)}');
      case 3:
        context.go('/calendar/list?d=${dateKey(_selected)}');
    }
  }

  Future<void> _more() async {
    final t = context.tokens;
    final box = context.findRenderObject() as RenderBox?;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final origin = box == null ? Offset.zero : box.localToGlobal(Offset(box.size.width, 0), ancestor: overlay);
    final choice = await showMenu<String>(
      context: context,
      color: t.surface,
      position: RelativeRect.fromLTRB(origin.dx - 220, origin.dy + 96, overlay.size.width - origin.dx, 0),
      items: [
        for (final (id, icon, label) in [('search', 'search', context.l10n.calSearch), ('widget', 'calendar', context.l10n.calWidget), ('google', 'link', context.l10n.calGoogle), ('meetings', 'note', context.l10n.meetingTitle), ('offline', 'cloud_off', context.l10n.calOfflineView)])
          PopupMenuItem<String>(
            value: id,
            height: AppTokens.touch,
            child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: AppTokens.s3), Text(label, style: TextStyle(color: t.ink, fontSize: AppTokens.tBody, fontWeight: FontWeight.w600))]),
          ),
      ],
    );
    if (choice == 'offline' && mounted) {
      context.push('/calendar/offline');
    } else if (choice == 'meetings' && mounted) {
      context.push('/calendar/meetings');
    } else if (choice == 'google' && mounted) {
      context.push('/calendar/google');
    } else if (choice != null && mounted) {
      _toast(context.l10n.calMoreSoon);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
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

    final large = MediaQuery.textScalerOf(context).scale(1) > _largeTextScale;
    final monthPages = PageView.builder(
      controller: _pages,
      onPageChanged: _onPage,
      itemBuilder: (_, page) => _MonthPage(month: _monthOfPage(page), tz: tz, labels: labels, firstDay: firstDay, showWeekNumbers: ref.watch(showWeekNumbersProvider), today: _today, selected: _selected, calendar: calendar!, onSelect: (d) => setState(() => _selected = d)),
    );
    Widget drawer({required bool inline}) => _Drawer(inline: inline, onOpenEvent: (e) => context.push(eventPathOf(e)), day: _selected, tz: tz, labels: labels, calendar: calendar!, canEdit: canEdit, onOpenDay: () => context.push('/calendar/date/${dateKey(_selected)}'), onAdd: () => showQuickEvent(context, day: _selected));

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            CalendarHeader(canEdit: canEdit, onSearch: () => _toast(context.l10n.calSearchSoon), onMore: _more),
            if (offline) CalendarOfflineBanner(onDetails: () => context.push('/calendar/offline')),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              CalendarSwitch(active: 2, onSelect: _onSwitch),
              CalendarTitleRow(
                onNewEvent: canEdit ? () => showQuickEvent(context, day: _selected) : null,
                title: labels.monthTitle(_month),
                calm: sameDay(_selected, _today) && _month.year == _today.year && _month.month == _today.month,
                onPrev: () => _go(_pages.page!.round() - 1),
                onNext: () => _go(_pages.page!.round() + 1),
                onToday: _goToday,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.s2, 0, AppTokens.s5, AppTokens.s1),
                child: Row(children: [
                  for (final (key, icon, label, step) in [('hint-prev', 'chevron_l', context.l10n.calPrevMonth, -1), ('hint-next', 'chevron_r', context.l10n.calNextMonth, 1)])
                    Semantics(
                      button: true,
                      label: label,
                      excludeSemantics: true,
                      child: GestureDetector(
                        key: Key(key),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _go(_pages.page!.round() + step),
                        child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm(icon, color: t.ink3))),
                      ),
                    ),
                  Expanded(child: Text(context.l10n.calMonthHint, style: ts(t.ink3, AppTokens.tXs))),
                ]),
              ),
              if (large)
                // Chữ lớn: lưới đủ 6 hàng cao ≥ vùng chạm + tờ ngày cùng cuộn một khối, thay vì để tờ ngày ép lưới còn vài dp mỗi hàng.
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(children: [
                      SizedBox(height: _monthLargeGridH, child: monthPages),
                      drawer(inline: true),
                    ]),
                  ),
                )
              else ...[
                Expanded(child: monthPages),
                drawer(inline: false),
              ],
            ],
          ]),
          // Chữ lớn: nút nổi sẽ đè lên ô ngày cuộn bên dưới; việc thêm sự kiện đã có ở hàng tiêu đề và tờ ngày.
          if (state == null && canEdit && !large)
            Positioned(
              right: AppTokens.s4,
              bottom: 232,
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

/// Ngày Thứ Năm trong hàng [r] của lưới tháng.
DateTime _thursdayOfRow(List<DateTime> days, int r, int firstDay) {
  for (var col = 0; col < 7; col++) {
    if (weekdayOfColumn(col, firstDay: firstDay) == DateTime.thursday) return days[r * 7 + col];
  }
  return days[r * 7];
}

class _MonthPage extends StatelessWidget {
  const _MonthPage({required this.month, required this.tz, required this.labels, required this.firstDay, required this.showWeekNumbers, required this.today, required this.selected, required this.calendar, required this.onSelect});
  final DateTime month, today, selected;
  final String tz;
  final CalendarLabels labels;
  final int firstDay;
  final bool showWeekNumbers;
  final CalendarData calendar;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final days = monthGrid(month, firstDay: firstDay);
    final far = !calendar.loaded(firstOfMonth(month)) && !calendar.loaded(DateTime(month.year, month.month, daysInMonth(month)));
    // Lưới dày đặc nên chữ trong ô không phóng quá 1.3 lần; phần còn lại của màn vẫn theo cỡ chữ hệ thống.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(children: [
        Row(children: [
          if (showWeekNumbers) const SizedBox(width: AppTokens.s6),
          for (var i = 0; i < 7; i++)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s1h), child: Center(child: Text(labels.dowShort(weekdayOfColumn(i, firstDay: firstDay)), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700))))),
        ]),
        Expanded(
          child: LayoutBuilder(builder: (context, c) {
            // Mỗi ô ngày là vùng chạm: không thấp hơn touchMin (NFR-020). Màn thấp thì lưới cuộn được thay vì co ô.
            final rowH = math.max(c.maxHeight / 6, AppTokens.touchMin + 2 * _cellGap);
            return SingleChildScrollView(child: Column(children: [
              for (var r = 0; r < 6; r++)
                SizedBox(
                  height: rowH,
                  // stretch: ô ngày lấp đầy cả hàng nên vùng chạm bằng đúng vùng tô sáng khi chọn.
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (showWeekNumbers)
                      SizedBox(
                        width: AppTokens.s6,
                        child: Center(
                          // Số tuần ISO tính theo ngày Thứ Năm của hàng nên đúng cả khi tuần bắt đầu từ Chủ Nhật/Thứ Bảy.
                          child: Semantics(
                            label: context.l10n.calWeekNumber(isoWeekNumber(_thursdayOfRow(days, r, firstDay))),
                            excludeSemantics: true,
                            child: Text('${isoWeekNumber(_thursdayOfRow(days, r, firstDay))}', key: Key('month-weeknum-$r'), style: ts(t.ink3, AppTokens.tFine, w: FontWeight.w700)),
                          ),
                        ),
                      ),
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: _DayCell(
                          labels: labels,
                          day: days[r * 7 + col],
                          month: month,
                          today: today,
                          selected: selected,
                          events: far ? const [] : calendar.on(days[r * 7 + col], tz: tz),
                          far: far,
                          onTap: () => onSelect(days[r * 7 + col]),
                        ),
                      ),
                  ]),
                ),
            ]));
          }),
        ),
        if (far)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s1),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppIcon.sm('cloud_off', color: t.ink3),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: Text(context.l10n.calRangeNotLoaded, style: ts(t.ink3, AppTokens.tXs, h: 1.4))),
            ]),
          ),
      ]),
    );
  }
}

/// Khoảng hở quanh mỗi ô ngày trong lưới tháng; chiều cao hàng = vùng chạm + hai khoảng hở.
const _cellGap = 1.5;

class _DayCell extends StatelessWidget {
  const _DayCell({required this.labels, required this.day, required this.month, required this.today, required this.selected, required this.events, required this.far, required this.onTap});
  final CalendarLabels labels;
  final DateTime day, month, today, selected;
  final List<CalendarEvent> events;
  final bool far;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final out = day.month != month.month;
    final isToday = sameDay(day, today), isSel = sameDay(day, selected);
    final n = events.length;
    final allDay = [for (final e in events) if (e.allDay) e];
    final label = '${labels.dayLabel(day)}, ${n == 0 ? context.l10n.calNoEventsLabel : context.l10n.calEventsCount(n)}${allDay.isEmpty ? '' : ', ${context.l10n.calEventsAllDayCount(allDay.length)}'}';
    // Nền theo số sự kiện (prototype `--heat`): màu chính đậm thêm monthHeatStep mỗi sự kiện, tối đa monthHeatMax.
    final heat = math.min(n * AppTokens.monthHeatStep, AppTokens.monthHeatMax);
    return Semantics(
      button: true,
      selected: isSel,
      label: label,
      child: GestureDetector(
        key: Key('month-day-${dateKey(day)}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: Key('month-tile-${dateKey(day)}'),
          margin: const EdgeInsets.all(_cellGap),
          padding: const EdgeInsets.fromLTRB(AppTokens.sHalf, AppTokens.s1, AppTokens.sHalf, AppTokens.sHalf),
          decoration: BoxDecoration(
            color: isSel ? t.primarySoft : (n > 0 ? t.primary.withValues(alpha: heat) : Colors.transparent),
            borderRadius: BorderRadius.circular(AppTokens.rMd),
            border: isSel ? Border.all(color: t.primary, width: 1.5) : null,
          ),
          // Ô co lại thay vì tràn khi hàng thấp (màn thấp + chữ lớn).
          child: Stack(children: [
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter, child: Column(children: [
            Container(
              width: AppTokens.d28,
              height: AppTokens.d28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: isToday ? t.primary : Colors.transparent, shape: BoxShape.circle),
              child: Text('${day.day}', style: ts(isToday ? t.primaryInk : (out || far ? t.ink3 : t.ink), AppTokens.tSm, w: isToday ? FontWeight.w800 : FontWeight.w600, h: 1)),
            ),
            const SizedBox(height: AppTokens.s1),
            Wrap(alignment: WrapAlignment.center, spacing: 2, runSpacing: 2, children: [
              for (final (i, e) in events.take(3).indexed) Container(key: Key('month-dot-$i'), width: AppTokens.d6, height: AppTokens.d6, decoration: BoxDecoration(color: palette[e.colorIndex % palette.length], shape: BoxShape.circle)),
            ]),
            if (n > 3) Text('+${n - 3}', style: ts(t.ink3, AppTokens.tFine, w: FontWeight.w700, h: 1.1)),
          ])),
          // Dấu vuông ở góc trên bên phải cho sự kiện cả ngày, màu của sự kiện cả ngày đầu tiên (prototype `.ad-dot`).
          if (allDay.isNotEmpty)
            Positioned(
              top: AppTokens.d5,
              right: AppTokens.d6,
              child: Container(key: const Key('month-allday-mark'), width: AppTokens.d7, height: AppTokens.d7, decoration: BoxDecoration(color: palette[allDay.first.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Drawer extends StatelessWidget {
  const _Drawer({required this.inline, required this.onOpenEvent, required this.day, required this.tz, required this.labels, required this.calendar, required this.canEdit, required this.onOpenDay, required this.onAdd});
  /// Trong khối cuộn chung (chữ lớn): không tự giới hạn chiều cao và không tự cuộn.
  final bool inline;
  final DateTime day;
  final String tz;
  final CalendarLabels labels;
  final CalendarData calendar;
  final bool canEdit;
  final VoidCallback onOpenDay, onAdd;
  final ValueChanged<CalendarEvent> onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final loaded = calendar.loaded(day);
    final events = loaded ? calendar.on(day, tz: tz) : const <CalendarEvent>[];
    final count = events.isEmpty ? context.l10n.calNoEvents : context.l10n.calEventsCount(events.length);
    final calendarEmpty = calendar.events.isEmpty;
    Widget wrap(EdgeInsets pad, Widget child) => inline ? Padding(padding: pad, child: child) : Flexible(child: SingleChildScrollView(padding: pad, child: child));
    return Container(
      constraints: inline ? null : BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .34),
      decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line)), boxShadow: t.elev2, borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SheetGrabber(topMargin: AppTokens.s2),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s2, 0),
          child: Row(children: [
            Expanded(child: Padding(padding: const EdgeInsetsDirectional.only(end: AppTokens.s2), child: Text('${labels.dayLabel(day)} · $count', key: const Key('drawer-title'), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)))),
            Semantics(
              button: true,
              label: context.l10n.calOpenDay,
              excludeSemantics: true,
              child: GestureDetector(key: const Key('drawer-open-day'), behavior: HitTestBehavior.opaque, onTap: onOpenDay, child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch), child: Center(child: Text(context.l10n.calOpenDay, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))))),
            ),
            if (canEdit) const SizedBox(width: AppTokens.s2),
            if (canEdit)
              Semantics(
                button: true,
                label: context.l10n.calAddEvent,
                excludeSemantics: true,
                child: GestureDetector(
                  key: const Key('drawer-add'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onAdd,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppTokens.touch),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
                        decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('plus', color: t.primary), const SizedBox(width: AppTokens.s1), Text(context.l10n.dayAdd, style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700))]),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        wrap(
          const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, AppTokens.s3),
          !loaded
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [AppIcon.sm('cloud_off', color: t.ink3), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.calNoDataDay, style: ts(t.ink3, AppTokens.tSm, h: 1.4)))])
                : events.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppTokens.s3),
                        child: Text(calendarEmpty ? context.l10n.calEmptyAdd : context.l10n.calDayEmptyShort, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                      )
                    : Column(children: [
                        for (final e in events)
                          Semantics(
                            button: true,
                            label: context.l10n.calEventLabel(e.title, e.allDay ? context.l10n.calAllDay : context.l10n.calTimeRange(labels.hm(e.startIn(tz)), labels.hm(e.endIn(tz)))),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onOpenEvent(e),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppTokens.s1h),
                                  child: Row(children: [
                                    Container(width: AppTokens.d4, height: AppTokens.d36, decoration: BoxDecoration(color: palette[e.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
                                    const SizedBox(width: AppTokens.s3),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.3)),
                                        Text(e.allDay ? context.l10n.calAllDay : '${labels.hm(e.startIn(tz))} – ${labels.hm(e.endIn(tz))}', style: ts(t.ink3, AppTokens.tXs)),
                                      ]),
                                    ),
                                  ]),
                                ),
                              ),
                            ),
                          ),
                      ]),
        ),
      ]),
    );
  }
}

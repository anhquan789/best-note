import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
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

/// SCR-CAL-MONTH — lịch tháng: vuốt ngang đổi tháng, chạm ngày để xem trước, nút Hôm nay.
/// Trạng thái: default, empty, loading, error (thử lại), noaccess, ngoại tuyến, chỉ xem, tháng chưa tải về máy.
/// [scenario] chỉ để thử trạng thái và chỉ có tác dụng ở debug (prototype `?state=`).
/// TODO(M4): tuần/ngày/danh sách, tạo-sửa sự kiện, lặp, múi giờ, ghi chú gắn sự kiện, lớp Google Calendar.
class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key, this.scenario = ''});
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
    if (!kDebugMode || s == null) return const _CalendarView();
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: const _CalendarView());
  }
}

const _basePage = 1200;

class _CalendarView extends ConsumerStatefulWidget {
  const _CalendarView();

  @override
  ConsumerState<_CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends ConsumerState<_CalendarView> {
  final _pages = PageController(initialPage: _basePage);
  late final DateTime _today = dayOf(ref.read(clockProvider)());
  late DateTime _month = firstOfMonth(_today);
  late DateTime _selected = _today;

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

  void _go(int page) => _pages.animateToPage(page, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);

  void _goToday() {
    if (_month.year == _today.year && _month.month == _today.month) {
      setState(() => _selected = _today);
    } else {
      _go(_basePage);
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
        for (final (id, icon, label) in const [('search', 'search', 'Tìm sự kiện'), ('widget', 'calendar', 'Widget lịch'), ('google', 'link', 'Lịch Google'), ('offline', 'cloud_off', 'Xem khi ngoại tuyến')])
          PopupMenuItem<String>(
            value: id,
            height: AppTokens.touch,
            child: Row(children: [AppIcon(icon, color: t.ink), const SizedBox(width: 12), Text(label, style: TextStyle(color: t.ink, fontSize: 16, fontWeight: FontWeight.w600))]),
          ),
      ],
    );
    if (choice != null && mounted) _toast('Màn này sẽ có ở bước sau');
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

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            _Header(canEdit: canEdit, onSearch: () => _toast('Tìm sự kiện sẽ có ở bước sau'), onMore: _more),
            if (offline) _OfflineBanner(onDetails: () => _toast('Màn xem khi ngoại tuyến sẽ có ở bước sau')),
            if (state != null) Expanded(child: SingleChildScrollView(child: state)),
            if (state == null) ...[
              _TitleRow(
                title: labels.monthTitle(_month),
                calm: sameDay(_selected, _today) && _month.year == _today.year && _month.month == _today.month,
                onPrev: () => _go(_pages.page!.round() - 1),
                onNext: () => _go(_pages.page!.round() + 1),
                onToday: _goToday,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text('Vuốt ngang để đổi tháng · chạm ngày để xem trước', style: ts(t.ink3, 12)),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: _onPage,
                  itemBuilder: (_, page) => _MonthPage(month: _monthOfPage(page), tz: tz, labels: labels, firstDay: firstDay, today: _today, selected: _selected, calendar: calendar!, onSelect: (d) => setState(() => _selected = d)),
                ),
              ),
              _Drawer(day: _selected, tz: tz, labels: labels, calendar: calendar!, canEdit: canEdit, onOpenDay: () => _toast('Màn ngày sẽ có ở bước sau'), onAdd: () => _toast('Tạo sự kiện sẽ có ở bước sau')),
            ],
          ]),
          if (state == null && canEdit)
            Positioned(
              right: AppTokens.s4,
              bottom: 232,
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

class _Header extends StatelessWidget {
  const _Header({required this.canEdit, required this.onSearch, required this.onMore});
  final bool canEdit;
  final VoidCallback onSearch, onMore;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    Widget icon(String name, String label, VoidCallback tap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(name, color: t.ink)))),
        );
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: [
        Flexible(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(color: palette[0], borderRadius: BorderRadius.circular(10)), child: Text('H', style: ts(t.onColor, 14, w: FontWeight.w800, h: 1))),
                const SizedBox(width: 8),
                Flexible(child: Text('Studio Hoa Mai', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w600))),
                const SizedBox(width: 8),
                AppIcon.sm('chevron_d', color: t.ink),
              ]),
            ),
          ),
        ),
        if (!canEdit)
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('info', color: t.ink2), const SizedBox(width: 4), Text('Chỉ xem', style: ts(t.ink2, 12, w: FontWeight.w700))]),
          ),
        const SizedBox(width: 4),
        icon('search', 'Tìm sự kiện', onSearch),
        icon('more_v', 'Thêm', onMore),
      ]),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onDetails});
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: 8),
        Expanded(child: Text('Ngoại tuyến — xem được sự kiện đã tải', style: ts(t.warn, 14, w: FontWeight.w600, h: 1.4))),
        Semantics(
          button: true,
          label: 'Chi tiết',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetails,
            child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44, minWidth: 44), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Center(child: Text('Chi tiết', style: ts(t.warn, 14, w: FontWeight.w800))))),
          ),
        ),
      ]),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title, required this.calm, required this.onPrev, required this.onNext, required this.onToday});
  final String title;
  final bool calm;
  final VoidCallback onPrev, onNext, onToday;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget nav(String icon, String label, VoidCallback tap) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: tap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(children: [
        Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25))),
        nav('chevron_l', 'Tháng trước', onPrev),
        nav('chevron_r', 'Tháng sau', onNext),
        Semantics(
          button: true,
          label: 'Hôm nay',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToday,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: calm ? t.surface2 : t.primarySoft, borderRadius: BorderRadius.circular(999)),
                  child: Text('Hôm nay', style: ts(calm ? t.ink3 : t.primary, 14, w: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _MonthPage extends StatelessWidget {
  const _MonthPage({required this.month, required this.tz, required this.labels, required this.firstDay, required this.today, required this.selected, required this.calendar, required this.onSelect});
  final DateTime month, today, selected;
  final String tz;
  final CalendarLabels labels;
  final int firstDay;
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
          for (var i = 0; i < 7; i++)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Center(child: Text(labels.dowShort(weekdayOfColumn(i, firstDay: firstDay)), style: ts(t.ink3, 12, w: FontWeight.w700))))),
        ]),
        Expanded(
          child: LayoutBuilder(builder: (context, c) {
            final rowH = c.maxHeight / 6;
            return Column(children: [
              for (var r = 0; r < 6; r++)
                SizedBox(
                  height: rowH,
                  child: Row(children: [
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
            ]);
          }),
        ),
        if (far)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppIcon.sm('cloud_off', color: t.ink3),
              const SizedBox(width: 8),
              Expanded(child: Text('Khoảng thời gian này chưa được tải về máy. Cần mạng để xem.', style: ts(t.ink3, 12, h: 1.4))),
            ]),
          ),
      ]),
    );
  }
}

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
    final label = '${labels.dayLabel(day)}, ${n == 0 ? 'không có sự kiện' : '$n sự kiện'}';
    return Semantics(
      button: true,
      selected: isSel,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(1.5),
          padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
          decoration: BoxDecoration(
            color: isSel ? t.primarySoft : (n > 0 ? t.surface : Colors.transparent),
            borderRadius: BorderRadius.circular(AppTokens.rMd),
            border: isSel ? Border.all(color: t.primary, width: 1.5) : null,
          ),
          child: Column(children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: isToday ? t.primary : Colors.transparent, shape: BoxShape.circle),
              child: Text('${day.day}', style: ts(isToday ? t.primaryInk : (out || far ? t.ink3 : t.ink), 14, w: isToday ? FontWeight.w800 : FontWeight.w600, h: 1)),
            ),
            const SizedBox(height: 4),
            Wrap(alignment: WrapAlignment.center, spacing: 2, runSpacing: 2, children: [
              for (final e in events.take(3)) Container(width: 6, height: 6, decoration: BoxDecoration(color: palette[e.colorIndex % palette.length], shape: BoxShape.circle)),
            ]),
            if (n > 3) Text('+${n - 3}', style: ts(t.ink3, 10, w: FontWeight.w700, h: 1.1)),
          ]),
        ),
      ),
    );
  }
}

class _Drawer extends StatelessWidget {
  const _Drawer({required this.day, required this.tz, required this.labels, required this.calendar, required this.canEdit, required this.onOpenDay, required this.onAdd});
  final DateTime day;
  final String tz;
  final CalendarLabels labels;
  final CalendarData calendar;
  final bool canEdit;
  final VoidCallback onOpenDay, onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final loaded = calendar.loaded(day);
    final events = loaded ? calendar.on(day, tz: tz) : const <CalendarEvent>[];
    final count = events.isEmpty ? 'Không có sự kiện' : '${events.length} sự kiện';
    final calendarEmpty = calendar.events.isEmpty;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .34),
      decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line)), boxShadow: t.elev2, borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 8), decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(2)))),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(children: [
            Expanded(child: Text('${labels.dayLabel(day)} · $count', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w700, h: 1.3))),
            Semantics(
              button: true,
              label: 'Mở ngày',
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onOpenDay, child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touch, minWidth: AppTokens.touch), child: Center(child: Text('Mở ngày', style: ts(t.primary, 14, w: FontWeight.w700))))),
            ),
            if (canEdit)
              Semantics(
                button: true,
                label: 'Thêm sự kiện',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAdd,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppTokens.touch),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(999)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm('plus', color: t.primary), const SizedBox(width: 4), Text('Thêm', style: ts(t.primary, 14, w: FontWeight.w700))]),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: !loaded
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [AppIcon.sm('cloud_off', color: t.ink3), const SizedBox(width: 8), Expanded(child: Text('Chưa có dữ liệu ngày này trên máy.', style: ts(t.ink3, 14, h: 1.4)))])
                : events.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(calendarEmpty ? 'Lịch còn trống — chạm “Thêm” để tạo sự kiện đầu tiên.' : 'Ngày này chưa có sự kiện.', textAlign: TextAlign.center, style: ts(t.ink3, 14, h: 1.4)),
                      )
                    : Column(children: [
                        for (final e in events)
                          Semantics(
                            button: true,
                            label: '${e.title}, ${e.allDay ? 'cả ngày' : '${labels.hm(e.startIn(tz))} đến ${labels.hm(e.endIn(tz))}'}',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onOpenDay,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(children: [
                                    Container(width: 4, height: 36, decoration: BoxDecoration(color: palette[e.colorIndex % palette.length], borderRadius: BorderRadius.circular(2))),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(e.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 16, w: FontWeight.w600, h: 1.3)),
                                        Text(e.allDay ? 'Cả ngày' : '${labels.hm(e.startIn(tz))} – ${labels.hm(e.endIn(tz))}', style: ts(t.ink3, 12)),
                                      ]),
                                    ),
                                  ]),
                                ),
                              ),
                            ),
                          ),
                      ]),
          ),
        ),
      ]),
    );
  }
}

import 'package:flutter/foundation.dart' show kDebugMode;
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
import '../../data/models/calendar_event.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import 'day_layout.dart';
import 'widgets/calendar_chrome.dart';

/// SCR-CAL-DAY — lịch ngày: dải tuần, tóm tắt, lưới giờ có đường "bây giờ", sự kiện cả ngày ở trên cùng.
/// Trạng thái: default, empty, loading, error, noaccess, ngoại tuyến, chỉ xem, ngày chưa tải về máy.
/// [scenario] chỉ có tác dụng ở debug (prototype `?state=`).
/// TODO(M4): kéo để tạo / dời sự kiện, mở chi tiết sự kiện, panel bên (máy tính bảng), việc đến hạn.
class CalendarDayPage extends StatelessWidget {
  const CalendarDayPage({super.key, this.scenario = '', this.initialDay});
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
    if (!kDebugMode || s == null) return _DayView(initialDay: initialDay);
    return ProviderScope(overrides: [calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(s))], child: _DayView(initialDay: initialDay));
  }
}

class _DayView extends ConsumerStatefulWidget {
  const _DayView({this.initialDay});
  final DateTime? initialDay;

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
    _selected = dayOf(widget.initialDay ?? ref.read(nowProvider));
    _scroll = ScrollController();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _shift(int n) => setState(() => _selected = addDays(_selected, n));

  /// "Hôm nay" và "bây giờ" lấy từ [nowProvider] (cập nhật mỗi phút, qua nửa đêm đổi ngày).
  DateTime get _today => dayOf(ref.read(nowProvider));

  int _nowMinutes() {
    final n = ref.read(nowProvider);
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
    if (i == 0) return;
    if (i == 2) {
      context.go('/calendar?d=${dateKey(_selected)}');
    } else {
      _toast('Màn này sẽ có ở bước sau');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    ref.watch(nowProvider);
    // Qua nửa đêm: nếu đang xem đúng "hôm nay" cũ thì theo sang ngày mới; đang xem ngày khác thì giữ nguyên.
    ref.listen(nowProvider, (prev, next) {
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

    final loaded = calendar?.loaded(_selected) ?? false;
    final events = loaded ? calendar!.on(_selected, tz: tz) : const <CalendarEvent>[];
    if (state == null && loaded) _scrollOnce();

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
              CalendarSwitch(active: 0, onSelect: _onSwitch),
              CalendarTitleRow(
                title: labels.dayLabel(_selected),
                calm: sameDay(_selected, _today),
                onPrev: () => _shift(-1),
                onNext: () => _shift(1),
                onToday: () => setState(() => _selected = _today),
              ),
              _Strip(selected: _selected, today: _today, firstDay: firstDay, labels: labels, onSelect: (d) => setState(() => _selected = d)),
              _Summary(day: _selected, today: _today, events: events, loaded: loaded, isEmpty: calendar!.events.isEmpty, tz: tz, labels: labels, nowMinutes: _nowMinutes()),
              Expanded(
                child: loaded
                    ? _Timeline(controller: _scroll, day: _selected, today: _today, events: events, tz: tz, labels: labels, nowMinutes: _nowMinutes())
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
      child: Row(children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final d = addDays(start, i);
            final isToday = sameDay(d, today), isSel = sameDay(d, selected);
            final bg = isToday ? t.accent : (isSel ? t.primary : null);
            final fg = isToday ? t.ink : (isSel ? t.primaryInk : t.ink);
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
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(labels.dowShort(d.weekday), style: ts(t.ink3, 12, w: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Text('${d.day}', style: ts(fg, 14, w: FontWeight.w600, h: 1))),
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
          child: Row(children: [AppIcon.sm(icon, color: t.ink2), const SizedBox(width: 8), Expanded(child: Text(text, style: ts(t.ink2, 14, h: 1.4)))]),
        );
    if (!loaded) return note('cloud_off', 'Ngày này chưa được tải về máy. Cần mạng để xem.');
    if (isEmpty) return note('calendar', 'Ngày này còn trống — chạm một khung giờ hoặc nút + để tạo sự kiện.');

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
              Container(width: 10, height: 10, decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(child: Text(next.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 14, w: FontWeight.w600))),
              const SizedBox(width: 8),
              Text(labels.startsIn(mins), style: ts(t.ink, 14, w: FontWeight.w600)),
            ]),
          );
        }),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
        child: Text(labels.eventCount(events.length) + (withNotes > 0 ? ' · ${labels.withNotes(withNotes)}' : ''), style: ts(t.ink3, 14)),
      ),
    ]);
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.controller, required this.day, required this.today, required this.events, required this.tz, required this.labels, required this.nowMinutes});
  final ScrollController controller;
  final DateTime day, today;
  final List<CalendarEvent> events;
  final String tz;
  final CalendarLabels labels;
  final int nowMinutes;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    const hh = AppTokens.calHourH, gw = AppTokens.calGutterW;
    final allDay = events.where((e) => e.allDay).toList();
    final slots = layoutDay(events, day, tz: tz);
    Color mix(int c) => Color.alphaBlend(palette[c % palette.length].withValues(alpha: .22), t.surface);

    return Column(children: [
      if (allDay.isNotEmpty)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: gw, child: Padding(padding: const EdgeInsets.fromLTRB(0, 6, 6, 0), child: Text('Cả ngày', textAlign: TextAlign.right, style: ts(t.ink3, 12, h: 1.2)))),
            Expanded(
              child: Column(children: [
                for (final e in allDay)
                  Semantics(
                    label: '${e.title}, cả ngày',
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 26),
                      margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
                      decoration: BoxDecoration(color: mix(e.colorIndex), borderRadius: BorderRadius.circular(6)),
                      child: Row(children: [
                        Container(width: 3, height: 26, color: palette[e.colorIndex % palette.length]),
                        const SizedBox(width: 6),
                        Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(e.title, style: ts(t.ink, 12, w: FontWeight.w600, h: 1.25)))),
                      ]),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      Expanded(
        child: SingleChildScrollView(
          controller: controller,
          child: LayoutBuilder(builder: (context, c) {
            final colsW = c.maxWidth - gw;
            return SizedBox(
              height: 24 * hh + AppTokens.s4,
              child: Stack(children: [
                for (var h = 0; h < 24; h++) ...[
                  Positioned(left: gw, right: 0, top: h * hh, child: Container(height: 1, color: t.line)),
                  if (h > 0) Positioned(left: 0, width: gw, top: h * hh - 8, child: Padding(padding: const EdgeInsets.only(right: 6), child: Text(labels.hm(DateTime(2000, 1, 1, h)), textAlign: TextAlign.right, style: ts(t.ink3, 12, h: 1.2)))),
                ],
                Positioned(left: gw, top: 0, bottom: 0, child: Container(width: 1, color: t.line)),
                for (final s in slots)
                  Positioned(
                    left: gw + colsW * s.column / s.columns + 1,
                    width: colsW / s.columns - 2,
                    top: s.startMin / 60 * hh,
                    height: (s.endMin - s.startMin) / 60 * hh,
                    child: _EventBlock(slot: s, tz: tz, labels: labels, fill: mix(s.event.colorIndex), bar: palette[s.event.colorIndex % palette.length]),
                  ),
                if (sameDay(day, today))
                  Positioned(
                    left: gw - 5,
                    right: 0,
                    top: nowMinutes / 60 * hh - 4,
                    child: ExcludeSemantics(child: Row(key: const ValueKey('now-line'), children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle)), Expanded(child: Container(height: 2, color: t.danger))])),
                  ),
              ]),
            );
          }),
        ),
      ),
    ]);
  }
}

class _EventBlock extends StatelessWidget {
  const _EventBlock({required this.slot, required this.tz, required this.labels, required this.fill, required this.bar});
  final DaySlot slot;
  final String tz;
  final CalendarLabels labels;
  final Color fill, bar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final e = slot.event;
    final time = '${labels.hm(e.startIn(tz))} – ${labels.hm(e.endIn(tz))}';
    return Semantics(
      button: true,
      label: '${e.title}, $time',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: fill,
          child: Row(children: [
            Container(width: 3, color: bar),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 3, 6, 3),
                child: ClipRect(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: e.title, style: ts(t.ink, 12, w: FontWeight.w700, h: 1.25)),
                      if (slot.endMin - slot.startMin >= 45) TextSpan(text: '\n$time', style: ts(t.ink2, 12, h: 1.25)),
                    ]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

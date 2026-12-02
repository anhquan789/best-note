import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/utils/calendar_dates.dart';
import '../../../core/utils/calendar_labels.dart';
import '../../../data/models/calendar_event.dart';
import '../../../core/utils/drag_time.dart';
import '../day_layout.dart';

/// Lưới giờ dùng chung cho lịch ngày (1 cột, có giờ trong khối) và lịch tuần (7 cột, chỉ tiêu đề).
/// Gồm: hàng tiêu đề ngày (tuỳ chọn), hàng "Cả ngày", phần cuộn có các vạch giờ, khối sự kiện chia cột khi chồng nhau
/// và đường "bây giờ" ở cột hôm nay.
class HourGrid extends StatefulWidget {
  const HourGrid({
    super.key,
    required this.controller,
    required this.days,
    required this.events,
    required this.tz,
    required this.labels,
    required this.today,
    required this.nowMinutes,
    this.detail = true,
    this.dense = false,
    this.selected,
    this.onSelectDay,
    this.onTapEvent,
    this.onCreateRange,
    this.onChangeEvent,
  });

  final ScrollController controller;
  final List<DateTime> days;

  /// Sự kiện của từng ngày, cùng thứ tự với [days].
  final List<List<CalendarEvent>> events;
  final String tz;
  final CalendarLabels labels;
  final DateTime today;
  final int nowMinutes;

  /// Hiện giờ trong khối sự kiện (lịch ngày). Lịch tuần chỉ hiện tiêu đề vì cột hẹp.
  final bool detail;

  /// Lưới nén cho 7 cột: giờ thấp hơn và lề trái hẹp hơn.
  final bool dense;

  /// Có [onSelectDay] thì hiện hàng tiêu đề ngày và chạm vào để chọn.
  final DateTime? selected;
  final ValueChanged<DateTime>? onSelectDay;

  /// Chạm một khối sự kiện (mở chi tiết).
  final ValueChanged<CalendarEvent>? onTapEvent;

  /// Chạm ô trống (60 phút) hoặc kéo giữ lâu để tạo: ngày, phút bắt đầu, phút kết thúc (bội 15, trong [0, 1440]). null = chỉ xem.
  final void Function(DateTime day, int startMinutes, int endMinutes)? onCreateRange;

  /// Kéo giữ lâu một khối sự kiện để dời (giữa khối) hoặc đổi độ dài (mép dưới): sự kiện (lần xảy ra), ngày, phút bắt đầu, phút kết thúc mới. null = chỉ xem.
  final void Function(CalendarEvent event, DateTime day, int startMinutes, int endMinutes)? onChangeEvent;

  @override
  State<HourGrid> createState() => _HourGridState();
}

class _HourGridState extends State<HourGrid> {
  ScrollController get controller => widget.controller;
  List<DateTime> get days => widget.days;
  List<List<CalendarEvent>> get events => widget.events;
  String get tz => widget.tz;
  CalendarLabels get labels => widget.labels;
  DateTime get today => widget.today;
  int get nowMinutes => widget.nowMinutes;
  bool get detail => widget.detail;
  bool get dense => widget.dense;
  DateTime? get selected => widget.selected;
  ValueChanged<DateTime>? get onSelectDay => widget.onSelectDay;
  ValueChanged<CalendarEvent>? get onTapEvent => widget.onTapEvent;
  void Function(DateTime day, int startMinutes, int endMinutes)? get onCreateRange => widget.onCreateRange;

  // Kéo giữ lâu để tạo: cột, điểm bắt đầu và điểm hiện tại (toạ độ dọc trong lưới cuộn).
  int? _dragCol;
  double _dragStartDy = 0, _dragEndDy = 0;

  void _clearDrag() => setState(() => _dragCol = null);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final hh = dense ? AppTokens.calHourHDense : AppTokens.calHourH;
    final gw = dense ? AppTokens.calGutterWDense : AppTokens.calGutterW;
    final n = days.length;
    Color mix(int c) => Color.alphaBlend(palette[c % palette.length].withValues(alpha: .22), t.surface);
    final anyAllDay = events.any((l) => l.any((e) => e.allDay));
    final todayCol = days.indexWhere((d) => sameDay(d, today));

    Widget cols(Widget Function(int i) cell) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: gw), for (var i = 0; i < n; i++) Expanded(child: cell(i))]);

    return Column(children: [
      if (onSelectDay != null)
        Container(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
          child: cols((i) {
            final d = days[i];
            final isToday = sameDay(d, today), isSel = selected != null && sameDay(d, selected!);
            final bg = isToday ? t.accent : (isSel ? t.primary : null);
            final fg = isToday ? t.ink : (isSel ? t.primaryInk : t.ink);
            return Semantics(
              button: true,
              selected: isSel,
              label: labels.dayLabel(d),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelectDay!(d),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(labels.dowShort(d.weekday), maxLines: 1, style: ts(t.ink3, 12, w: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Text('${d.day}', style: ts(fg, 14, w: FontWeight.w600, h: 1))),
                  ]),
                ),
              ),
            );
          }),
        ),
      if (anyAllDay)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: gw, child: Padding(padding: const EdgeInsets.fromLTRB(0, 6, 6, 0), child: Text('Cả ngày', textAlign: TextAlign.right, style: ts(t.ink3, 12, h: 1.2)))),
            for (var i = 0; i < n; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Column(children: [
                    for (final e in events[i].where((e) => e.allDay))
                      Semantics(
                        label: '${e.title}, cả ngày',
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 26),
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(color: mix(e.colorIndex), borderRadius: BorderRadius.circular(6)),
                          child: Row(children: [
                            Container(width: 3, height: 26, color: palette[e.colorIndex % palette.length]),
                            const SizedBox(width: 4),
                            Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(e.title, maxLines: detail ? null : 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 12, w: FontWeight.w600, h: 1.25)))),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ),
          ]),
        ),
      Expanded(
        child: SingleChildScrollView(
          controller: controller,
          child: LayoutBuilder(builder: (context, c) {
            final colW = (c.maxWidth - gw) / n;
            int? colAt(double dx) {
              final i = ((dx - gw) / colW).floor();
              return dx < gw || i < 0 || i >= n ? null : i;
            }

            double clampDy(double dy) => dy.clamp(0, 24 * hh).toDouble();
            final create = onCreateRange;
            final ghost = _dragCol == null ? null : createRange(startDy: _dragStartDy, endDy: _dragEndDy, hourHeight: hh);
            return SizedBox(
              height: 24 * hh + AppTokens.s4,
              child: Stack(children: [
                if (todayCol >= 0) Positioned(left: gw + colW * todayCol, width: colW, top: 0, bottom: 0, child: ColoredBox(color: t.accent.withValues(alpha: .08))),
                for (var h = 0; h < 24; h++) ...[
                  Positioned(left: gw, right: 0, top: h * hh, child: Container(height: 1, color: t.line)),
                  if (h > 0) Positioned(left: 0, width: gw, top: h * hh - 8, child: Padding(padding: const EdgeInsets.only(right: 6), child: Text(labels.hm(DateTime(2000, 1, 1, h)), maxLines: 1, textAlign: TextAlign.right, style: ts(t.ink3, 12, h: 1.2)))),
                ],
                for (var i = 0; i < n; i++) Positioned(left: gw + colW * i, top: 0, bottom: 0, child: Container(width: 1, color: t.line)),
                // Lớp bắt cử chỉ nằm DƯỚI các khối sự kiện nên khối vẫn nhận chạm của nó. Chỉ có khi được phép tạo.
                if (create != null)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) {
                        final col = colAt(d.localPosition.dx);
                        if (col == null) return;
                        final dy = clampDy(d.localPosition.dy);
                        final r = createRange(startDy: dy, endDy: dy, hourHeight: hh);
                        create(days[col], r.$1, r.$2);
                      },
                      onLongPressStart: (d) {
                        final col = colAt(d.localPosition.dx);
                        if (col == null) return;
                        setState(() {
                          _dragCol = col;
                          _dragStartDy = _dragEndDy = clampDy(d.localPosition.dy);
                        });
                      },
                      onLongPressMoveUpdate: (d) {
                        if (_dragCol != null) setState(() => _dragEndDy = clampDy(d.localPosition.dy));
                      },
                      onLongPressEnd: (d) {
                        final col = _dragCol;
                        if (col == null) return;
                        final r = createRange(startDy: _dragStartDy, endDy: clampDy(d.localPosition.dy), hourHeight: hh);
                        _clearDrag();
                        create(days[col], r.$1, r.$2);
                      },
                      onLongPressCancel: () {
                        if (_dragCol != null) _clearDrag();
                      },
                    ),
                  ),
                for (var i = 0; i < n; i++)
                  for (final s in layoutDay(events[i], days[i], tz: tz))
                    Positioned(
                      left: gw + colW * i + colW * s.column / s.columns + 1,
                      width: colW / s.columns - 2,
                      top: s.startMin / 60 * hh,
                      height: (s.endMin - s.startMin) / 60 * hh,
                      child: _EventBlock(onTap: onTapEvent == null ? null : () => onTapEvent!(s.event), slot: s, tz: tz, labels: labels, detail: detail, fill: mix(s.event.colorIndex), bar: palette[s.event.colorIndex % palette.length]),
                    ),
                if (ghost != null)
                  Positioned(
                    left: gw + colW * _dragCol! + 1,
                    width: colW - 2,
                    top: ghost.$1 / 60 * hh,
                    height: (ghost.$2 - ghost.$1) / 60 * hh,
                    child: Container(
                      key: const Key('create-ghost'),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rSm), border: Border.all(color: t.primary, width: 2)),
                      child: Text('${labels.hm(DateTime(2000, 1, 1, ghost.$1 ~/ 60, ghost.$1 % 60))} – ${labels.hm(DateTime(2000, 1, 1, ghost.$2 ~/ 60 % 24, ghost.$2 % 60))}', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.primary, 12, w: FontWeight.w700, h: 1.2)),
                    ),
                  ),
                if (todayCol >= 0)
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
  const _EventBlock({required this.onTap, required this.slot, required this.tz, required this.labels, required this.detail, required this.fill, required this.bar});
  final VoidCallback? onTap;
  final DaySlot slot;
  final String tz;
  final CalendarLabels labels;
  final bool detail;
  final Color fill, bar;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final e = slot.event;
    final time = '${labels.hm(e.startIn(tz))} – ${labels.hm(e.endIn(tz))}';
    return Semantics(
      button: true,
      label: '${e.title}, $time',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: fill,
          child: Row(children: [
            Container(width: 3, color: bar),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(detail ? 6 : 3, 3, detail ? 6 : 2, 3),
                child: ClipRect(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: e.title, style: ts(t.ink, 12, w: FontWeight.w700, h: 1.25)),
                      if (detail && slot.endMin - slot.startMin >= 45) TextSpan(text: '\n$time', style: ts(t.ink2, 12, h: 1.25)),
                    ]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ]),
        ),
        ),
      ),
    );
  }
}

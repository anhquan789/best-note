import 'package:flutter/material.dart';

import '../../../core/state/prefs.dart' show WorkingHours;
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/utils/calendar_dates.dart';
import '../../../core/utils/calendar_labels.dart';
import '../../../data/models/calendar_event.dart';
import '../../../core/utils/drag_time.dart';
import '../day_layout.dart';
import '../../../l10n/l10n.dart';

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
    this.workingHours,
  });

  /// Khung giờ làm việc được tô nền ở mọi cột (giờ đồng hồ của múi giờ đang xem); null = không tô.
  final WorkingHours? workingHours;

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

/// Vùng sát mép dưới khối (điểm) dùng để đổi độ dài thay vì dời.
const _resizeZone = 18.0;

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
  void Function(CalendarEvent event, DateTime day, int startMinutes, int endMinutes)? get onChangeEvent => widget.onChangeEvent;

  // Kéo giữ lâu để tạo: cột, điểm bắt đầu và điểm hiện tại (toạ độ dọc trong lưới cuộn).
  int? _dragCol;
  double _dragStartDy = 0, _dragEndDy = 0;

  // Kéo giữ lâu một khối sự kiện để dời (giữa khối) hoặc đổi độ dài (mép dưới).
  DaySlot? _moveSlot;
  int _moveCol = 0, _origStart = 0, _origEnd = 0;
  bool _resize = false;
  double _moveDy = 0, _moveStartGlobalDy = 0;

  /// Sự kiện nằm trọn trong ngày (kết thúc không quá 24:00) mới kéo được; sự kiện qua nửa đêm chỉ có một phần trong ngày nên bỏ qua.
  int? _draggableDuration(DaySlot s, DateTime day) {
    final e = s.event;
    if (e.allDay) return null;
    final st = e.startIn(tz), en = e.endIn(tz);
    final endsToday = sameDay(en, day) || (en.hour == 0 && en.minute == 0 && sameDay(en, DateTime(day.year, day.month, day.day + 1)));
    if (!sameDay(st, day) || !endsToday) return null;
    final dur = e.endUtc!.difference(e.startUtc!).inMinutes;
    return dur < 15 ? 15 : dur;
  }

  (int, int) _movePreview(double hh) {
    return _resize ? resizeEnd(_origStart, _origEnd, deltaDy: _moveDy, hourHeight: hh) : moveRange(_origStart, _origEnd, deltaDy: _moveDy, hourHeight: hh);
  }

  void _clearMove() => setState(() => _moveSlot = null);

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
      // Chữ lớn làm hàng thứ và dải cả ngày cao: giới hạn lại và cho cuộn để lưới giờ còn chỗ, không tràn (Q350).
      ...(() {
        final head = <Widget>[
      if (onSelectDay != null)
        Container(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
          child: cols((i) {
            final d = days[i];
            final isToday = sameDay(d, today), isSel = selected != null && sameDay(d, selected!);
            final bg = isToday ? t.accent : (isSel ? t.primary : null);
            final fg = isToday ? t.onAccent : (isSel ? t.primaryInk : t.ink);
            return Semantics(
              button: true,
              selected: isSel,
              label: labels.dayLabel(d),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelectDay!(d),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Text(labels.dowShort(d.weekday), maxLines: 1, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w600))),
                    const SizedBox(height: AppTokens.sHalf),
                    Container(width: AppTokens.d32, height: AppTokens.d32, alignment: Alignment.center, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: FittedBox(fit: BoxFit.scaleDown, child: Text('${d.day}', style: ts(fg, AppTokens.tSm, w: FontWeight.w600, h: 1)))),
                  ]),
                ),
              ),
            );
          }),
        ),
      if (anyAllDay)
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.sHalf),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: gw, child: Padding(padding: const EdgeInsets.fromLTRB(0, AppTokens.s1h, AppTokens.s1h, 0), child: _allDayLabel(context, t))),
            for (var i = 0; i < n; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.dPx),
                  child: Column(children: [
                    for (final e in events[i].where((e) => e.allDay))
                      Semantics(
                        label: context.l10n.calEventLabel(e.title, context.l10n.calAllDay),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 26),
                          margin: const EdgeInsets.symmetric(vertical: AppTokens.sHalf),
                          decoration: BoxDecoration(color: mix(e.colorIndex), borderRadius: BorderRadius.circular(AppTokens.d6)),
                          child: Row(children: [
                            Container(width: AppTokens.d3, height: AppTokens.d26, color: palette[e.colorIndex % palette.length]),
                            const SizedBox(width: AppTokens.s1),
                            Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.d3), child: Text(e.title, maxLines: detail ? null : 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tXs, w: FontWeight.w600, h: 1.25)))),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ),
          ]),
        ),
        ];
        return MediaQuery.textScalerOf(context).scale(10) > 15 ? [Flexible(child: SingleChildScrollView(child: Column(children: head)))] : head;
      }()),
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
              height: AppTokens.s6 * hh + AppTokens.s4,
              child: Stack(children: [
                if (widget.workingHours case final work?)
                  for (var i = 0; i < n; i++)
                    Positioned(key: Key('work-band-$i'), left: gw + colW * i, width: colW, top: work.start / 60 * hh, height: (work.end - work.start) / 60 * hh, child: ColoredBox(color: t.primarySoft.withValues(alpha: AppTokens.workBandOpacity))),
                if (todayCol >= 0) Positioned(left: gw + colW * todayCol, width: colW, top: 0, bottom: 0, child: ColoredBox(color: t.accent.withValues(alpha: .08))),
                for (var h = 0; h < 24; h++) ...[
                  Positioned(left: gw, right: 0, top: h * hh, child: Container(height: AppTokens.dPx, color: t.line)),
                  if (h > 0) Positioned(left: 0, width: gw, top: h * hh - 8, child: Padding(padding: const EdgeInsets.only(right: AppTokens.s1h), child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: Text(labels.hm(DateTime(2000, 1, 1, h)), maxLines: 1, textAlign: TextAlign.right, style: ts(t.ink3, AppTokens.tXs, h: 1.2))))),
                ],
                for (var i = 0; i < n; i++) Positioned(left: gw + colW * i, top: 0, bottom: 0, child: Container(width: AppTokens.dPx, color: t.line)),
                // Lớp bắt cử chỉ nằm DƯỚI các khối sự kiện nên khối vẫn nhận chạm của nó. Chỉ có khi được phép tạo.
                // Cử chỉ chỉ dành cho con trỏ: với trình đọc màn hình, một vùng chạm phủ cả lưới không có ý nghĩa (đã có nút "Tạo sự kiện").
                if (create != null)
                  Positioned.fill(
                    child: ExcludeSemantics(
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
                  ),
                for (var i = 0; i < n; i++)
                  for (final s in layoutDay(events[i], days[i], tz: tz))
                    Positioned(
                      left: gw + colW * i + colW * s.column / s.columns + 1,
                      width: colW / s.columns - 2,
                      top: s.startMin / 60 * hh,
                      height: (s.endMin - s.startMin) / 60 * hh,
                      child: Builder(builder: (context) {
                        final dur = onChangeEvent == null ? null : _draggableDuration(s, days[i]);
                        final blockH = (s.endMin - s.startMin) / 60 * hh;
                        return _EventBlock(
                          onTap: onTapEvent == null ? null : () => onTapEvent!(s.event),
                          slot: s,
                          tz: tz,
                          labels: labels,
                          detail: detail,
                          fill: mix(s.event.colorIndex),
                          bar: palette[s.event.colorIndex % palette.length],
                          canDrag: dur != null,
                          onDragStart: (localDy, globalDy) => setState(() {
                            _moveSlot = s;
                            _moveCol = i;
                            _origStart = s.startMin;
                            _origEnd = s.startMin + dur!;
                            _resize = localDy >= blockH - _resizeZone;
                            _moveDy = 0;
                            _moveStartGlobalDy = globalDy;
                          }),
                          onDragUpdate: (dy) {
                            if (_moveSlot != null) setState(() => _moveDy = dy);
                          },
                          onDragEnd: (globalDy) {
                            if (_moveSlot == null) return;
                            _moveDy = globalDy - _moveStartGlobalDy;
                            final r = _movePreview(hh);
                            final changed = r.$1 != _origStart || r.$2 != _origEnd;
                            final event = s.event, day = days[i];
                            _clearMove();
                            if (changed) onChangeEvent!(event, day, r.$1, r.$2);
                          },
                          onDragCancel: () {
                            if (_moveSlot != null) _clearMove();
                          },
                        );
                      }),
                    ),
                if (_moveSlot != null)
                  Builder(builder: (context) {
                    final r = _movePreview(hh);
                    return Positioned(
                      left: gw + colW * _moveCol + 1,
                      width: colW - 2,
                      top: r.$1 / 60 * hh,
                      height: (r.$2 - r.$1) / 60 * hh,
                      child: Container(
                        key: const Key('move-ghost'),
                        padding: const EdgeInsets.all(AppTokens.s1),
                        decoration: BoxDecoration(color: t.primarySoft.withValues(alpha: .85), borderRadius: BorderRadius.circular(AppTokens.rSm), border: Border.all(color: t.primary, width: 2)),
                        child: Text('${labels.hm(DateTime(2000, 1, 1, r.$1 ~/ 60, r.$1 % 60))} – ${labels.hm(DateTime(2000, 1, 1, r.$2 ~/ 60 % 24, r.$2 % 60))}', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700, h: 1.2)),
                      ),
                    );
                  }),
                if (ghost != null)
                  Positioned(
                    left: gw + colW * _dragCol! + 1,
                    width: colW - 2,
                    top: ghost.$1 / 60 * hh,
                    height: (ghost.$2 - ghost.$1) / 60 * hh,
                    child: Container(
                      key: const Key('create-ghost'),
                      padding: const EdgeInsets.all(AppTokens.s1),
                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rSm), border: Border.all(color: t.primary, width: 2)),
                      child: Text('${labels.hm(DateTime(2000, 1, 1, ghost.$1 ~/ 60, ghost.$1 % 60))} – ${labels.hm(DateTime(2000, 1, 1, ghost.$2 ~/ 60 % 24, ghost.$2 % 60))}', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700, h: 1.2)),
                    ),
                  ),
                if (todayCol >= 0)
                  Positioned(
                    left: gw - 5,
                    right: 0,
                    top: nowMinutes / 60 * hh - 4,
                    child: ExcludeSemantics(child: Row(key: const ValueKey('now-line'), children: [Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle)), Expanded(child: Container(height: AppTokens.sHalf, color: t.danger))])),
                  ),
              ]),
            );
          }),
        ),
      ),
    ]);
  }
}

/// Nhãn "Cả ngày" ở máng giờ. Chữ lớn: mỗi từ một dòng rồi mới thu cho vừa máng, để còn đọc được (Q310); cỡ thường giữ như cũ.
Widget _allDayLabel(BuildContext context, AppTokens t) {
  final large = MediaQuery.textScalerOf(context).scale(10) > 13;
  final label = context.l10n.calAllDay;
  final text = Text(large ? label.replaceAll(' ', '\n') : label, textAlign: TextAlign.right, style: ts(t.ink3, AppTokens.tXs, h: 1.2));
  return large ? FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topRight, child: text) : text;
}

class _EventBlock extends StatelessWidget {
  const _EventBlock({required this.onTap, required this.slot, required this.tz, required this.labels, required this.detail, required this.fill, required this.bar, this.canDrag = false, this.onDragStart, this.onDragUpdate, this.onDragEnd, this.onDragCancel});
  final VoidCallback? onTap;

  /// Cho kéo giữ lâu để dời/đổi độ dài; các lệnh nhận độ lệch dọc (điểm) so với lúc bắt đầu.
  final bool canDrag;
  final void Function(double localDy, double globalDy)? onDragStart;
  final ValueChanged<double>? onDragUpdate, onDragEnd;
  final VoidCallback? onDragCancel;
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
        onLongPressStart: canDrag ? (d) => onDragStart?.call(d.localPosition.dy, d.globalPosition.dy) : null,
        onLongPressMoveUpdate: canDrag ? (d) => onDragUpdate?.call(d.offsetFromOrigin.dy) : null,
        onLongPressEnd: canDrag ? (d) => onDragEnd?.call(d.globalPosition.dy) : null,
        onLongPressCancel: canDrag ? onDragCancel : null,
        child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.rSm),
        child: ColoredBox(
          color: fill,
          child: Row(children: [
            Container(width: AppTokens.d3, color: bar),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(detail ? AppTokens.s1h : AppTokens.d3, AppTokens.d3, detail ? AppTokens.s1h : AppTokens.sHalf, AppTokens.d3),
                child: ClipRect(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: e.title, style: ts(t.ink, AppTokens.tXs, w: FontWeight.w700, h: 1.25)),
                      if (detail && slot.endMin - slot.startMin >= 45) TextSpan(text: '\n$time', style: ts(t.ink2, AppTokens.tXs, h: 1.25)),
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

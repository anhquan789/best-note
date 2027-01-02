import '../../l10n/formats.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/drag_time.dart' show snapOutOfGap;
import '../../data/calendar/event_time.dart' show WallKind, resolveWall, utcOffsetLabel;
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/calendar/time_steps.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';

String _hm(String lang, int minutes) => formatClock(lang, minutes ~/ 60, minutes % 60);

/// SCR-CAL-TIME (Gói WP-08) — bảng chọn giờ bước 15 phút: chọn giờ và phút (00/15/30/45) cho Bắt đầu hoặc Kết thúc,
/// độ dài nhanh khi đặt giờ kết thúc, báo khi giờ rơi vào khoảng nhảy của giờ mùa hè. Chỉ xem: không đổi được.
/// Trả về khoảng giờ mới (phút từ 00:00); null khi hủy.
Future<DayRange?> showTimeSheet(
  BuildContext context, {
  required DayRange range,
  required bool editEnd,
  required bool canEdit,
  required DateTime day,
  required String zone,
}) =>
    showEventSheet<DayRange>(context, (_) => TimeSheet(range: range, editEnd: editEnd, canEdit: canEdit, day: day, zone: zone));

/// Chọn MỘT giờ (hạn của việc): cùng bảng, không có giờ kết thúc và độ dài. Trả phút từ 00:00; null khi hủy.
Future<int?> showClockSheet(BuildContext context, {required int initial, required DateTime day, required String zone}) async {
  final start = initial.clamp(0, 1440 - timeStepMinutes);
  final r = await showEventSheet<DayRange>(context, (_) => TimeSheet(range: DayRange(start, start + timeStepMinutes), editEnd: false, canEdit: true, day: day, zone: zone, single: true));
  return r?.start;
}

class TimeSheet extends StatefulWidget {
  const TimeSheet({super.key, required this.range, required this.editEnd, required this.canEdit, required this.day, required this.zone, this.single = false});
  final bool single;
  final DayRange range;
  final bool editEnd, canEdit;
  final DateTime day;
  final String zone;

  @override
  State<TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<TimeSheet> {
  late DayRange _r = DayRange(snapToStep(widget.range.start), snapToStep(widget.range.end));
  late bool _end = widget.editEnd;

  int get _cur => _end ? _r.end : _r.start;

  void _set(int minutes) {
    if (!widget.canEdit) return;
    setState(() => _r = _end ? retimeEnd(_r, minutes) : retimeStart(_r, minutes));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final h = _cur ~/ 60, m = _cur % 60;
    // Giờ rơi vào khoảng nhảy của giờ mùa hè được đẩy tới ngay sau khoảng nhảy (snapOutOfGap); "Xong" trả về giờ đã đẩy.
    final eff = DayRange(snapOutOfGap(widget.day, _r.start, widget.zone), snapOutOfGap(widget.day, _r.end, widget.zone));
    String? dst;
    for (final (picked, actual) in [(_r.start, eff.start), if (!widget.single) (_r.end, eff.end)]) {
      if (actual != picked) {
        dst = context.l10n.timeSheetDstGap(_hm(context.l10n.localeName, picked), _hm(context.l10n.localeName, actual));
        break;
      }
    }
    // Ngày đồng hồ lùi: giờ xảy ra hai lần. Không đổi giờ trả về; chỉ nói rõ lần nào được lưu (resolveWall chọn lần ĐẦU).
    if (dst == null) {
      for (final picked in [_r.start, if (!widget.single) _r.end]) {
        final res = resolveWall(DateTime(widget.day.year, widget.day.month, widget.day.day, picked ~/ 60, picked % 60), widget.zone);
        if (res.kind == WallKind.ambiguous) {
          dst = context.l10n.timeSheetAmbiguous(_hm(context.l10n.localeName, picked), utcOffsetLabel(widget.zone, res.utc));
          break;
        }
      }
    }
    return SheetFrame(
      title: context.l10n.timeSheetTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.s3),
          child: Row(children: [AppIcon.sm('clock', color: t.ink3), const SizedBox(width: AppTokens.s2), Text(context.l10n.timeSheetStep, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700))]),
        ),
        if (!widget.single) Row(children: [
          Expanded(child: _Which(k: 'time-which-start', label: context.l10n.calStarts, value: _hm(context.l10n.localeName, _r.start), on: !_end, onTap: () => setState(() => _end = false))),
          const SizedBox(width: AppTokens.s2),
          Expanded(child: _Which(k: 'time-which-end', label: context.l10n.calEnds, value: _hm(context.l10n.localeName, _r.end), on: _end, onTap: () => setState(() => _end = true))),
        ]),
        const SizedBox(height: AppTokens.s3),
        Semantics(
          container: true,
          label: context.l10n.timeSheetHourGroup,
          child: Row(children: [
            Expanded(child: _Wheel(label: context.l10n.timeSheetHour, prefix: 'hour', items: [for (var i = 0; i < 24; i++) i.toString().padLeft(2, '0')], selected: h, enabled: widget.canEdit, onPick: (i) => _set(i * 60 + m))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2), child: Text(':', style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800))),
            Expanded(child: _Wheel(label: context.l10n.timeSheetMinute, prefix: 'min', items: const ['00', '15', '30', '45'], selected: (m / timeStepMinutes).round().clamp(0, 3), enabled: widget.canEdit, onPick: (i) => _set(h * 60 + i * timeStepMinutes))),
          ]),
        ),
        if (_end && widget.canEdit) ...[
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.timeSheetEndsAfter, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            for (final d in timeSheetDurations)
              _Chip(k: 'dur-$d', label: context.l10n.timeDuration(d), on: _r.duration == d, onTap: () => setState(() => _r = DayRange(_r.start, (_r.start + d).clamp(0, 1440)))),
          ]),
        ],
        const SizedBox(height: AppTokens.s3),
        if (!widget.single) Semantics(
          liveRegion: true,
          child: Text(
            _r.valid ? context.l10n.timeSummary(_hm(context.l10n.localeName, _r.start), _hm(context.l10n.localeName, _r.end), _r.duration) : context.l10n.calEndAfterStart,
            style: ts(_r.valid ? t.ink2 : t.danger, AppTokens.tSm, w: FontWeight.w600, h: 1.4),
          ),
        ),
        if (dst != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Semantics(liveRegion: true, child: Text(dst, style: ts(t.warn, AppTokens.tXs, h: 1.45)))),
      ]),
      actions: SheetActions(prefix: 'time', canEdit: widget.canEdit, doneEnabled: widget.single || (_r.valid && eff.valid), onDone: () => Navigator.of(context).pop(eff)),
    );
  }
}

class _Which extends StatelessWidget {
  const _Which({required this.k, required this.label, required this.value, required this.on, required this.onTap});
  final String k, label, value;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      label: '$label $value',
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key(k),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: on ? Border.all(color: t.primary, width: 2) : null),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w600)),
            Text(value, style: ts(on ? t.primary : t.ink, AppTokens.tXl, w: FontWeight.w800)),
          ]),
        ),
      ),
    );
  }
}

/// Cột chọn một giá trị (giờ hoặc phút): chạm một mục để chọn, cuộn tự đưa mục đang chọn vào giữa.
class _Wheel extends StatefulWidget {
  const _Wheel({required this.label, required this.prefix, required this.items, required this.selected, required this.enabled, required this.onPick});
  final String label, prefix;
  final List<String> items;
  final int selected;
  final bool enabled;
  final ValueChanged<int> onPick;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  static const _row = AppTokens.touch;
  static const _visible = 5;
  late final ScrollController _c = ScrollController(initialScrollOffset: _offset(widget.selected));

  double _offset(int i) => (i * _row - _row * (_visible ~/ 2)).clamp(0, double.infinity).toDouble();

  @override
  void didUpdateWidget(_Wheel old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected && _c.hasClients) {
      final target = _offset(widget.selected).clamp(0, _c.position.maxScrollExtent).toDouble();
      final d = context.motion.base;
      // Giảm chuyển động (thời lượng 0): nhảy thẳng, vì animateTo không nhận thời lượng 0.
      if (d == Duration.zero) {
        _c.jumpTo(target);
      } else {
        _c.animateTo(target, duration: d, curve: AppMotion.standard);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: widget.label,
      container: true,
      child: Container(
        height: _row * _visible,
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
        child: SingleChildScrollView(
          controller: _c,
          child: Column(children: [
            for (var i = 0; i < widget.items.length; i++)
              Semantics(
                button: true,
                selected: i == widget.selected,
                enabled: widget.enabled,
                label: '${widget.label} ${widget.items[i]}',
                excludeSemantics: true, onTap: widget.enabled ? () => widget.onPick(i) : null,
                child: GestureDetector(
                  key: Key('${widget.prefix}-${widget.items[i]}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.enabled ? () => widget.onPick(i) : null,
                  child: SizedBox(
                    height: _row,
                    child: Center(child: Text(widget.items[i], style: ts(i == widget.selected ? t.primary : t.ink3, i == widget.selected ? AppTokens.tTitle : AppTokens.tLg, w: i == widget.selected ? FontWeight.w800 : FontWeight.w600))),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.k, required this.label, required this.on, required this.onTap});
  final String k, label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key(k),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: on ? t.primary : t.line)),
          child: Text(label, style: ts(on ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600)),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/event_time.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';

/// SCR-CAL-TZ — chọn múi giờ của sự kiện; thẻ quy đổi giờ của [atUtc] giữa múi giờ người xem [viewerTz] và múi giờ đang chọn. Trả về mã IANA; null khi hủy.
/// Chưa có thanh kéo quy đổi giờ của prototype (hiện quy đổi đúng thời điểm của sự kiện).
Future<String?> showTimeZoneSheet(
  BuildContext context, {
  required String current,
  required String viewerTz,
  required DateTime atUtc,
  required bool canEdit,
  CalendarLabels labels = const CalendarLabels(Locale('vi')),
}) =>
    showEventSheet<String>(context, (_) => TimeZoneSheet(current: current, viewerTz: viewerTz, atUtc: atUtc, canEdit: canEdit, labels: labels));

class TimeZoneSheet extends StatefulWidget {
  const TimeZoneSheet({super.key, required this.current, required this.viewerTz, required this.atUtc, required this.canEdit, required this.labels});
  final String current, viewerTz;
  final DateTime atUtc;
  final bool canEdit;
  final CalendarLabels labels;

  @override
  State<TimeZoneSheet> createState() => _TimeZoneSheetState();
}

class _TimeZoneSheetState extends State<TimeZoneSheet> {
  final _q = TextEditingController();
  late String _tz = widget.current;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  String _name(TimeZoneInfo z) => switch (widget.labels.locale.languageCode) {
        'en' => z.en,
        'ja' => z.ja,
        _ => z.vi,
      };

  String _hm(String tz) {
    final w = wallTime(widget.atUtc, tz);
    return widget.labels.hm(w);
  }

  String _dayNote(String tz) {
    final a = wallTime(widget.atUtc, widget.viewerTz), b = wallTime(widget.atUtc, tz);
    final d = DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
    return d > 0 ? context.l10n.calTzNextDay : (d < 0 ? context.l10n.calTzPrevDay : context.l10n.calTzSameDay);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final list = searchTimeZones(_q.text);
    final cur = kTimeZones.where((z) => z.id == _tz).firstOrNull;
    final diff = offsetMinutes(_tz, widget.atUtc) - offsetMinutes(widget.viewerTz, widget.atUtc);
    final me = kTimeZones.where((z) => z.id == widget.viewerTz).firstOrNull;

    Widget side(String caption, String time, {bool end = false}) => Expanded(
          child: Column(crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            Text(caption, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w600), textAlign: end ? TextAlign.end : TextAlign.start),
            Text(time, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
          ]),
        );

    Widget row(TimeZoneInfo z) {
      final on = z.id == _tz;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        enabled: widget.canEdit,
        label: _name(z),
        child: GestureDetector(
          key: Key('tz-row-${z.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.canEdit ? () => setState(() => _tz = z.id) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2, horizontal: AppTokens.s2),
            decoration: BoxDecoration(color: on ? t.primarySoft : null, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Row(children: [
              Container(
                key: on ? const Key('tz-radio-on') : null,
                width: AppTokens.d22,
                height: AppTokens.d22,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? t.primary : t.ink3, width: 2)),
                child: on ? Center(child: Container(width: AppTokens.d10, height: AppTokens.d10, decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle))) : null,
              ),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                    Text(_name(z), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                    if (observesDst(z.id, widget.atUtc.year))
                      Container(
                        key: Key('tz-dst-${z.id}'),
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                        decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                        child: Text(context.l10n.calTzDst, style: ts(t.warn, AppTokens.tXs, w: FontWeight.w700)),
                      ),
                  ]),
                  Text('${z.abbr} · ${utcOffsetLabel(z.id, widget.atUtc)}', style: ts(t.ink3, AppTokens.tXs)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(_hm(z.id), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
                Text(_dayNote(z.id), style: ts(t.ink3, AppTokens.tXs)),
              ]),
            ]),
          ),
        ),
      );
    }

    return SheetFrame(
      title: context.l10n.calTzTitle,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!widget.canEdit) ...[NoteBox(icon: 'lock', text: context.l10n.calTzLocked), const SizedBox(height: AppTokens.s3)],
        Container(
          key: const Key('tz-card'),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            side('${me == null ? offsetZoneLabel(widget.viewerTz) ?? widget.viewerTz : _name(me)} · ${context.l10n.calTzYourTime}', _hm(widget.viewerTz)),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm('globe', color: t.info),
                const SizedBox(width: AppTokens.s1h),
                Text(context.l10n.tzDiff(diff), style: ts(t.info, AppTokens.tSm, w: FontWeight.w700)),
              ]),
            ),
            side(cur == null ? offsetZoneLabel(_tz) ?? _tz : '${_name(cur)} · ${cur.abbr}', _hm(_tz), end: true),
          ]),
        ),
        const SizedBox(height: AppTokens.s3),
        SheetField(fieldKey: const Key('tz-search'), controller: _q, hint: context.l10n.calTzSearch, icon: 'search', label: context.l10n.calTzTitle, onChanged: (_) => setState(() {})),
        const SizedBox(height: AppTokens.s2),
        if (list.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: AppTokens.s6), child: Text(context.l10n.calTzEmpty, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)))
        else
          for (final z in list) row(z),
      ]),
      actions: SheetActions(prefix: 'tz', canEdit: widget.canEdit, onDone: () => Navigator.of(context).pop(_tz)),
    );
  }
}

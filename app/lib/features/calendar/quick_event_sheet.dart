import '../../core/widgets/busy_lock.dart';
import '../../core/widgets/route_guard.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/haptics.dart';
import '../../core/state/now.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/ids.dart';
import '../../core/utils/quick_parse.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/calendar/time_steps.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';
import 'time_sheet.dart';
import 'timezone_sheet.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-CAL-QUICK — sheet tạo sự kiện nhanh: gõ tự nhiên ("Họp 3pm mai"), app hiểu ngày và giờ, chọn thời lượng rồi Lưu.
/// [day] là ngày đang xem (mặc định khi câu gõ không nói ngày). Người chỉ xem thấy thông báo không có quyền.
/// Chạm giờ/múi giờ mở bảng chọn (SCR-CAL-TIME/TZ); "Thêm chi tiết" mang bản nháp sang SCR-CAL-EDIT.
Future<void> showQuickEvent(BuildContext context, {required DateTime day, int? startMinutes, int? durationMinutes}) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: context.tokens.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
    // Sheet nằm ngoài cây của trang nên mang theo container (kể cả ProviderScope lồng nhau của kịch bản debug).
    builder: (_) => UncontrolledProviderScope(container: container, child: QuickEventSheet(day: day, startMinutes: startMinutes, durationMinutes: durationMinutes, messenger: ScaffoldMessenger.of(context))),
  );
}

class QuickEventSheet extends ConsumerStatefulWidget {
  const QuickEventSheet({super.key, required this.day, required this.messenger, this.startMinutes, this.durationMinutes});
  final DateTime day;

  /// Khoảng giờ đã chọn (kéo/chạm trên lưới giờ); null = tự đoán như trước.
  final int? startMinutes, durationMinutes;
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<QuickEventSheet> createState() => _QuickEventSheetState();
}

String _repeatCaption(AppLocalizations l, String rrule) => rrule.contains('DAILY') ? l.calQuickRepeatDaily : rrule.contains('MONTHLY') ? l.calQuickRepeatMonthly : rrule.contains('YEARLY') ? l.calQuickRepeatYearly : l.calQuickRepeatWeekly;

class _QuickEventSheetState extends ConsumerState<QuickEventSheet> with CloseWhenShown {
  static const _baseDurations = [15, 30, 60, 120];
  late final List<int> _durations;

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  late DateTime _baseDay;
  late final int _baseStart;
  int _duration = 60;
  // Một mã cho mỗi lần soạn: bấm Lưu lại sau lỗi mạng gửi cùng mã nên không tạo trùng (repository.createEvent idempotent).
  final _eventId = newUuid();
  bool _dayOverride = false, _busy = false;
  String? _error;

  /// Giờ chọn ở bảng chọn giờ (thắng giờ trong câu gõ) và múi giờ chọn cho sự kiện (null = múi giờ người xem).
  DayRange? _time;
  String? _eventTz;

  @override
  void initState() {
    super.initState();
    _baseDay = dayOf(widget.day);
    final now = ref.read(viewerNowProvider);
    // Giờ tròn nửa tiếng kế tiếp nếu đang xem hôm nay, ngược lại 09:00.
    _duration = widget.durationMinutes ?? ref.read(defaultEventDurationProvider);
    // Thời lượng mặc định (vd 45, 90) không nằm trong dãy chip cơ bản thì thêm vào để chip đang chọn luôn hiện.
    _durations = ([..._baseDurations, if (!_baseDurations.contains(_duration)) _duration]..sort());
    _baseStart = widget.startMinutes ?? (sameDay(_baseDay, now) ? (((now.hour * 60 + now.minute) / 30).ceil() * 30).clamp(0, 23 * 60 + 30) : 9 * 60);
    _ctrl.addListener(() => setState(() => _error = null));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Từ khóa được hiểu theo ngôn ngữ ứng dụng đang chọn (ngôn ngữ lạ thì hiểu cả ba như trước).
  QuickParse get _parsed => parseQuick(_ctrl.text, lang: QuickLang.fromCode(context.l10n.localeName), today: dayOf(ref.read(viewerNowProvider)));

  DateTime get _date {
    final p = _parsed;
    final today = dayOf(ref.read(viewerNowProvider));
    if (!_dayOverride) {
      if (p.dayOffset != null) return addDays(today, p.dayOffset!);
      if (p.weekday != null) return addDays(today, p.weekOffset > 0 ? (8 - today.weekday) + (p.weekday! - 1) : daysUntilWeekday(today, p.weekday!));
    }
    return _baseDay;
  }

  int get _start => _time?.start ?? _parsed.startMinutes ?? _baseStart;
  int get _dur {
    final t = _time;
    final d = t != null ? t.end - t.start : (_parsed.durationMinutes ?? _duration);
    return (_start + d > 1440) ? 1440 - _start : d;
  }

  /// Thời lượng để tô chip: đã chỉnh giờ ở bảng chọn thì theo khoảng giờ đó.
  int get _shownDuration => _time == null ? _duration : _dur;

  /// Chạm chip ngày: chuyển lần lượt các ngày kế tiếp trong 7 ngày (như prototype), ghi đè ngày trong câu gõ.
  void _cycleDay() {
    final today = dayOf(ref.read(viewerNowProvider));
    var n = _date.difference(today).inDays + 1;
    if (n > 6 || n < 0) n = 0;
    setState(() {
      _baseDay = addDays(today, n);
      _dayOverride = true;
    });
  }

  /// Thời điểm bắt đầu theo giờ tường của người xem.
  DateTime _startUtc(String viewerTz) {
    final d = _date;
    return utcFromWall(DateTime(d.year, d.month, d.day, _start ~/ 60, _start % 60), viewerTz);
  }

  Future<void> _pickTime() async {
    final input = DayRange(_start, _start + _dur);
    final r = await showTimeSheet(context, range: input, editEnd: false, canEdit: true, day: _date, zone: ref.read(viewerTzProvider));
    if (r != null && mounted) setState(() => _time = r);
  }

  /// Đổi múi giờ của sự kiện: giữ nguyên thời điểm, như màn sửa sự kiện.
  Future<void> _pickZone() async {
    final viewer = ref.read(viewerTzProvider);
    final v = await showTimeZoneSheet(context, current: _eventTz ?? viewer, viewerTz: viewer, atUtc: _startUtc(viewer), canEdit: true, labels: ref.read(calendarLabelsProvider));
    if (v != null && mounted) setState(() => _eventTz = v);
  }

  /// Mang bản đang soạn sang màn sửa đầy đủ; chưa lưu gì cho tới khi bấm Lưu ở đó.
  void _moreDetails() {
    final viewer = ref.read(viewerTzProvider);
    final p = _parsed, startUtc = _startUtc(viewer);
    final draft = CalendarEvent.timed(id: _eventId, title: p.title, startUtc: startUtc, endUtc: startUtc.add(Duration(minutes: _dur)), tz: _eventTz ?? viewer, rrule: p.rrule, reminders: [?ref.read(defaultTimedReminderProvider)]);
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/calendar/new', extra: draft);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final p = _parsed;
    final err = validateEventTitle(p.title);
    if (err != null) {
      setState(() => _error = l10n.errMsg(err));
      return;
    }
    final tz = ref.read(viewerTzProvider);
    final startUtc = _startUtc(tz);
    final offline = ref.read(offlineProvider);
    final typing = _focus.hasFocus;
    setState(() {
      _busy = true;
      _error = null;
    });
    final haptics = ref.read(hapticsProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final saved = await ref.read(calendarProvider.notifier).createTimed(id: _eventId, title: p.title, startUtc: startUtc, endUtc: startUtc.add(Duration(minutes: _dur)), tz: _eventTz ?? tz, rrule: p.rrule);
      haptics.success();
      widget.messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(offline ? offlineCopy(l10n, container.read(syncBlockProvider), l10n.calQuickSavedOffline, saved: true) : l10n.calQuickCreated(saved.title))));
      closeWhenShown();
    } on CalendarException catch (e) {
      if (!mounted || isClosed(context)) {
        widget.messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
      } else {
        setState(() {
          _busy = false;
          _error = context.l10n.errMsg(e.message);
        });
        if (typing) WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _focus.requestFocus(); }); // ô bị tắt lúc lưu nên mất con trỏ: trả lại
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final today = dayOf(ref.watch(viewerNowProvider.select(dayOf)));
    final p = _parsed;
    final date = _date;
    final rel = labels.relativeDay(date.difference(today).inDays);
    final end = _start + _dur;
    Widget chip(String icon, String text, VoidCallback onTap, {bool parsed = false, String? label}) => Semantics(
          button: true,
          label: label ?? text,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
              decoration: BoxDecoration(color: parsed ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: parsed ? Border.all(color: t.primary) : null),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm(icon, color: parsed ? t.primary : t.ink2),
                const SizedBox(width: AppTokens.s1h),
                Flexible(child: Text(text, style: ts(parsed ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600))),
              ]),
            ),
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s4 + MediaQuery.paddingOf(context).bottom),
        child: BusyLock(busy: _busy, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SheetGrabber(),
          const SizedBox(height: AppTokens.s3),
          Text(context.l10n.calQuickTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s3),
          if (offline) ...[NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.calQuickOffline)), const SizedBox(height: AppTokens.s3)],
          if (!canEdit)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(children: [AppIcon.sm('lock', color: t.ink2), const SizedBox(width: AppTokens.s3), Expanded(child: Text(context.l10n.calQuickLocked, style: ts(t.ink2, AppTokens.tSm, h: 1.4)))]),
            )
          else ...[
            Text(context.l10n.calQuickField, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
            const SizedBox(height: AppTokens.s2),
            Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: _error == null ? t.line : t.danger, width: 1.5)),
              alignment: Alignment.centerLeft,
              child: TextField(
                controller: _ctrl,
                enabled: !_busy,
                focusNode: _focus,
                autofocus: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                style: ts(t.ink, AppTokens.tBody),
                decoration: InputDecoration.collapsed(hintText: context.l10n.calQuickHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
              ),
            ),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(_error!, style: ts(t.danger, AppTokens.tXs))),
            if (p.rrule != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(_repeatCaption(context.l10n, p.rrule!), key: const Key('quick-repeat'), style: ts(t.ink2, AppTokens.tXs))),
            SizedBox(height: AppTokens.s2),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(context.l10n.calQuickTry, style: ts(t.ink3, AppTokens.tXs)),
              for (final ex in [context.l10n.calQuickExample1, context.l10n.calQuickExample2])
                Semantics(
                  button: true,
                  label: ex,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _ctrl.text = ex,
                    child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1h), child: Center(widthFactor: 1, child: Text(ex, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700))))),
                  ),
                ),
            ]),
            const SizedBox(height: AppTokens.s1),
            Wrap(spacing: 8, runSpacing: 8, children: [
              chip(p.hasDay && !_dayOverride ? 'sparkle' : 'calendar', '${labels.dayLabel(date)}${rel.isEmpty ? '' : ' · $rel'}', _cycleDay, parsed: p.hasDay && !_dayOverride, label: labels.dayLabel(date)),
              chip(p.hasTime && _time == null ? 'sparkle' : 'clock', '${labels.hm(DateTime(2000, 1, 1, _start ~/ 60, _start % 60))} – ${labels.hm(DateTime(2000, 1, 1, end ~/ 60 % 24, end % 60))}', _pickTime, parsed: p.hasTime && _time == null),
              chip('globe', offsetZoneLabel(_eventTz ?? ref.watch(viewerTzProvider)) ?? _eventTz ?? ref.watch(viewerTzProvider), _pickZone),
            ]),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.calQuickEndsAfter, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
            const SizedBox(height: AppTokens.s2),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final m in _durations)
                Semantics(
                  button: true,
                  selected: _shownDuration == m,
                  label: labels.duration(m),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    // Chọn thời lượng sau khi đã chỉnh giờ: giữ giờ bắt đầu đã chọn, đổi độ dài.
                    onTap: () => setState(() {
                      _duration = m;
                      final at = _time?.start;
                      if (at != null) _time = DayRange(at, (at + m).clamp(at, 1440));
                    }),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                      decoration: BoxDecoration(color: _shownDuration == m ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: _shownDuration == m ? Border.all(color: t.primary) : null),
                      // widthFactor: 1 giữ chip ôm sát chữ (Container có alignment sẽ giãn hết bề ngang trong Wrap).
                      child: Center(widthFactor: 1, child: Text(calendarDurationLabel(m), style: ts(_shownDuration == m ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w600))),
                    ),
                  ),
                ),
            ]),
          ],
          const SizedBox(height: AppTokens.s5),
          Row(children: [
            Expanded(child: PillButton(label: context.l10n.calQuickMore, kind: BtnKind.outline, onTap: canEdit && !_busy ? _moreDetails : null)),
            if (canEdit) ...[const SizedBox(width: AppTokens.s3), Expanded(child: PillButton(label: _busy ? '…' : context.l10n.calQuickSave, leading: _busy ? null : 'check', onTap: _busy ? null : _save))],
          ]),
        ])),
      ),
    );
  }
}

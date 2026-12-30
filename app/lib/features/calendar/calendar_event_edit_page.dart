import '../../core/widgets/busy_lock.dart';
import '../../core/widgets/route_guard.dart';
import '../../core/widgets/min_height.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../../core/state/prefs.dart';
import '../../core/state/haptics.dart';
import '../../core/state/now.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../data/calendar/event_fields.dart';
import '../../data/calendar/event_time.dart';
import '../../data/calendar/recurrence_edit.dart';
import '../../data/providers/members_providers.dart';
import '../../data/reminders/event_reminders.dart';
import '../../data/reminders/reminder.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/calendar/repeat_draft.dart';
import '../../data/calendar/time_steps.dart';
import 'color_sheet.dart';
import 'time_sheet.dart';
import 'invitees_sheet.dart';
import 'location_sheet.dart';
import '../../core/widgets/notif_permission_flow.dart';
import 'reminder_sheet.dart';
import 'repeat_sheet.dart';
import 'timezone_sheet.dart';
import 'scope_chooser.dart';
import 'repeat_text.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-CAL-EDIT — sửa sự kiện: tên, cả ngày, ngày, giờ bắt đầu/kết thúc (theo múi giờ của bạn), màu. Hỏi trước khi bỏ thay đổi.
class CalendarEventEditPage extends ConsumerStatefulWidget {
  const CalendarEventEditPage({super.key, required this.eventId, this.occurrenceStart}) : draft = null;

  /// Sự kiện mới từ bản nháp ("Thêm chi tiết" ở tạo nhanh): chưa có gì được lưu cho tới khi bấm Lưu.
  CalendarEventEditPage.create({super.key, required CalendarEvent this.draft}) : eventId = draft.id, occurrenceStart = null;

  final CalendarEvent? draft;
  final String eventId;

  /// Lần xảy ra đang xem/sửa (UTC) khi mở từ sự kiện lặp; null = chính sự kiện.
  final DateTime? occurrenceStart;

  @override
  ConsumerState<CalendarEventEditPage> createState() => _CalendarEventEditPageState();
}

class _CalendarEventEditPageState extends ConsumerState<CalendarEventEditPage> {
  CalendarEvent? _opened; // bản đã mở: máy khác xóa thì vẫn giữ form và chữ đang gõ (Q289)

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final data = ref.watch(calendarProvider);
    final fresh = widget.draft;
    if (fresh != null && data.hasValue) return _EditForm(event: fresh, isNew: true);
    final event = data.asData?.value.eventById(widget.eventId) ?? (data.hasValue ? _opened : null);
    // Sự kiện ngoài khoảng đang nạp: tìm trong máy trước khi nói không có (Q299).
    final far = event == null && (data.asData?.value.local ?? false) ? ref.watch(farEventProvider(widget.eventId)) : null;
    final searching = far != null && (far.isLoading || far.value == true);
    if (event != null) {
      _opened = event;
      return _EditForm(event: event, occurrenceStart: widget.occurrenceStart);
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: (data.isLoading && !data.hasValue) || searching
            ? const Padding(padding: EdgeInsets.only(top: AppTokens.s4), child: NotesSkeleton())
            : StateBlock(
                art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
                title: context.l10n.calEventOpenError,
                text: context.l10n.calEventNotFound,
                actions: [PillButton(label: context.l10n.calBack, kind: BtnKind.tonal, expand: false, onTap: () => context.canPop() ? context.pop() : context.go('/calendar'))],
              ),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.event, this.occurrenceStart, this.isNew = false});
  final bool isNew;
  final CalendarEvent event;
  final DateTime? occurrenceStart;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> with CloseWhenShown {
  final _title = TextEditingController();
  final _titleFocus = FocusNode();
  late final String _tz;
  late bool _allDay;
  late DateTime _date; // ngày bắt đầu theo lịch của người xem
  late int _start, _end; // phút từ 00:00
  late int _endDayOffset; // số ngày từ ngày bắt đầu tới ngày kết thúc (sự kiện qua nửa đêm)
  late int _span; // số ngày của sự kiện cả ngày nhiều ngày (1 = một ngày)
  late int _color;
  String? _rrule; // luật lặp đang chọn (null = không lặp)
  late String _location, _eventTz;
  late final String _eventTzOrigin; // múi giờ lúc mở form: đổi về đây thì không còn gì để báo
  String? _tzNote, _tzWarn; // kết quả của lần đổi múi giờ gần nhất (giờ mới; luật lặp dời / lần lặp lệch)
  late List<String> _attendees;
  late List<int> _reminders;
  var _followDefault = false;
  List<int> _defaults({required bool allDay}) => [?ref.read(allDay ? defaultAllDayReminderProvider : defaultTimedReminderProvider)];
  late final String _snapshot;
  late int _baseRevision; // revision lúc mở form: gửi kèm khi lưu để phát hiện người khác đã sửa trước
  bool _busy = false;
  String? _titleError, _failure;
  bool _gone = false; // sự kiện đã bị xóa ở nơi khác: cho tạo lại thành sự kiện mới

  @override
  void initState() {
    super.initState();
    final series = widget.event;
    final e = (series.isRecurring && widget.occurrenceStart != null) ? series.asOccurrence(widget.occurrenceStart!) : series;
    _tz = ref.read(viewerTzProvider);
    _baseRevision = series.revision;
    _title.text = e.title;
    _color = e.colorIndex;
    _rrule = series.isRecurring ? series.rrule : null;
    _location = series.location;
    _attendees = series.attendees;
    _reminders = series.reminders;
    // Sự kiện mới chưa có lời nhắc thì theo mặc định của loại; người dùng đã sửa trong bảng thì không tự đổi nữa (Q269).
    _followDefault = widget.isNew && (series.reminders.isEmpty || listEquals(series.reminders, _defaults(allDay: series.allDay)));
    if (_followDefault && series.reminders.isEmpty) _reminders = _defaults(allDay: series.allDay);
    _eventTz = series.tz ?? _tz;
    _eventTzOrigin = _eventTz;
    _allDay = e.allDay;
    final (first, last) = e.daySpan(_tz);
    _date = first;
    _span = last.difference(first).inDays + 1;
    if (e.allDay) {
      _start = 9 * 60;
      _end = 10 * 60;
      _endDayOffset = 0;
    } else {
      final s = e.startIn(_tz), en = e.endIn(_tz);
      _start = s.hour * 60 + s.minute;
      _end = en.hour * 60 + en.minute;
      _endDayOffset = DateTime(en.year, en.month, en.day).difference(DateTime(s.year, s.month, s.day)).inDays;
    }
    _snapshot = _signature;
    _title.addListener(() => setState(() => _titleError = null));
  }

  @override
  void dispose() {
    _title.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  String get _signature => '${_title.text}|$_allDay|${dateKey(_date)}|$_start|$_end|$_endDayOffset|$_color|${_rrule ?? ''}|$_location|${_attendees.join(',')}|$_eventTz|${_reminders.join(',')}';
  bool get _dirty => _signature != _snapshot;

  DateTime _instant(DateTime day, int minutes) => utcFromWall(DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60), _tz);

  DateTime get _startUtc => _instant(_date, _start);
  DateTime get _endUtc => _instant(addDays(_date, _endDayOffset), _end);
  bool get _rangeBad => !_allDay && !_endUtc.isAfter(_startUtc);

  CalendarEvent _build() {
    final e = widget.event;
    if (_allDay) {
      return CalendarEvent.allDay(id: e.id, title: _title.text.trim(), startDate: _date, endDate: addDays(_date, e.allDay ? _span - 1 : 0), colorIndex: _color, noteId: e.noteId, revision: _baseRevision, rrule: _rrule, exdates: _rrule == null ? const [] : e.exdates, location: _location.trim(), attendees: _attendees, reminders: _reminders);
    }
    // Giữ múi giờ gốc của sự kiện; sự kiện cả ngày chuyển thành có giờ thì dùng múi giờ của người xem.
    return CalendarEvent.timed(id: e.id, title: _title.text.trim(), startUtc: _startUtc, endUtc: _endUtc, tz: _eventTz, colorIndex: _color, noteId: e.noteId, revision: _baseRevision, rrule: _rrule, exdates: _rrule == null ? const [] : e.exdates, location: _location.trim(), attendees: _attendees, reminders: _reminders);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: pickerFirstDate, lastDate: pickerLastDate);
    if (picked != null) setState(() => _date = dayOf(picked));
  }

  Future<void> _pickRepeat() async {
    final labels = ref.read(calendarLabelsProvider);
    final picked = await showRepeatSheet(context, initial: RepeatDraft.fromRule(_rrule, _date), canEdit: ref.read(currentRoleProvider).canEdit, labels: labels);
    if (picked != null && picked.dirty && mounted) setState(() => _rrule = picked.toRrule());
  }

  Future<void> _pickLocation() async {
    final v = await showLocationSheet(context, initial: _location, canEdit: ref.read(currentRoleProvider).canEdit);
    if (v != null && mounted) setState(() => _location = v);
  }

  Future<void> _pickAttendees() async {
    final members = await ref.read(membersProvider.future);
    if (!mounted) return;
    final v = await showInviteesSheet(context, members: members, selected: _attendees, meId: ref.read(meIdProvider), canEdit: ref.read(currentRoleProvider).canEdit);
    if (v != null && mounted) setState(() => _attendees = v);
  }

  Future<void> _pickReminders() async {
    if (!ref.read(remindersAvailableProvider)) return;
    final start = _allDay ? utcFromWall(DateTime(_date.year, _date.month, _date.day, allDayReminderHour), _tz) : _startUtc;
    final v = await showReminderSheet(context, initial: _reminders, canEdit: ref.read(currentRoleProvider).canEdit, startUtc: start, viewerTz: _tz, now: ref.read(nowProvider), labels: ref.read(calendarLabelsProvider));
    if (v == null || !mounted) return;
    setState(() {
      _reminders = v;
      _followDefault = false;
    });
    // Có lời nhắc mà chưa được phép gửi thông báo: giải thích rồi xin quyền. Từ chối cũng không sao, lời nhắc vẫn được lưu.
    if (v.isNotEmpty) await ensureReminderPermission(context, ref);
  }

  /// SCR-CAL-TZ: đổi múi giờ bằng [changeEventTimeZone] (giữ nguyên thời điểm, dời BYDAY của luật hằng tuần khi ngày lệch) rồi báo kết quả:
  /// giờ bắt đầu theo múi giờ mới và, nếu có, luật lặp đã dời hoặc các lần lặp sẽ lệch giờ (giờ mùa hè khác nhau).
  Future<void> _pickTz() async {
    final l10n = context.l10n, labels = ref.read(calendarLabelsProvider);
    final v = await showTimeZoneSheet(context, current: _eventTz, viewerTz: _tz, atUtc: _startUtc, canEdit: ref.read(currentRoleProvider).canEdit, labels: labels);
    if (v == null || !mounted || v == _eventTz) return;
    final draft = CalendarEvent.timed(id: widget.event.id, title: _title.text.trim(), startUtc: _startUtc, endUtc: _endUtc, tz: _eventTz, rrule: _rrule);
    final change = changeEventTimeZone(draft, v);
    final ruleShifted = change.event.rrule != _rrule;
    setState(() {
      _eventTz = change.event.tz!;
      _rrule = change.event.rrule;
      if (_eventTz == _eventTzOrigin) {
        _tzNote = _tzWarn = null;
        return;
      }
      _tzNote = l10n.calTzStartAt(_tzName(_eventTz), labels.hm(wallTime(change.event.startUtc!, _eventTz)));
      final warn = [if (ruleShifted) l10n.calTzRuleShifted, if (change.occurrencesMoved) l10n.calTzOccurrencesMoved];
      _tzWarn = warn.isEmpty ? null : warn.join(' ');
    });
  }

  /// Chỉ giữ người tham gia còn là thành viên (người đã rời không gian bị loại, không chặn việc lưu).
  Future<void> _dropNonMembers() async {
    if (_attendees.isEmpty) return;
    final members = await ref.read(membersProvider.future);
    final bad = invalidAttendees(_attendees, {for (final m in members) m.id}).toSet();
    if (bad.isNotEmpty) _attendees = [for (final a in _attendees) if (!bad.contains(a)) a];
  }

  /// SCR-CAL-COLOR: bảng chọn màu có tên và hình.
  Future<void> _pickColor() async {
    final labels = ref.read(calendarLabelsProvider);
    final c = await showColorSheet(context, current: _color, canEdit: true, title: _title.text.trim().isEmpty ? context.l10n.calNoTitle : _title.text.trim(), rangeText: _allDay ? context.l10n.calAllDayLabel : '${labels.hm(DateTime(2000, 1, 1, _start ~/ 60, _start % 60))} – ${labels.hm(DateTime(2000, 1, 1, _end ~/ 60, _end % 60))}');
    if (c != null && mounted) setState(() => _color = c);
  }

  /// SCR-CAL-TIME: bảng chọn giờ bước 15 phút. Sự kiện qua nửa đêm được hiện với giờ kết thúc 24:00 (chỉ áp dụng khi người dùng đổi).
  Future<void> _pickTime({required bool start}) async {
    final endAbs = _endDayOffset * 1440 + _end;
    final input = DayRange(_start, endAbs > 1440 ? 1440 : endAbs);
    final r = await showTimeSheet(context, range: input, editEnd: !start, canEdit: true, day: _date, zone: _tz);
    if (r == null || !mounted || r == input) return;
    setState(() {
      _start = r.start;
      if (r.end >= 1440) {
        _endDayOffset = 1;
        _end = 0;
      } else {
        _endDayOffset = 0;
        _end = r.end;
      }
    });
  }

  EditScope? _scope; // phạm vi đã chọn cho lần lưu này (giữ lại khi giải quyết xung đột để không hỏi lại)

  /// Tên và giờ trên form lưu được không; tên sai thì báo dưới ô tên (giờ sai đã có câu báo sẵn trên form).
  bool _valid() {
    final err = validateEventTitle(_title.text);
    if (err != null) setState(() => _titleError = context.l10n.errMsg(err));
    return err == null && !_rangeBad;
  }

  Future<void> _save() async {
    if (!_valid()) return;
    await _dropNonMembers();
    if (!mounted) return;
    if (!widget.isNew && ref.read(calendarProvider).asData?.value.eventById(widget.event.id) == null) {
      setState(() {
        _gone = true;
        _failure = context.l10n.errEventNotFoundDeleted;
      });
      return;
    }
    if (widget.event.isRecurring && !widget.isNew) {
      final scope = await showEditScopeDialog(context);
      if (scope == null || !mounted) return;
      _scope = scope;
    }
    await _commit();
  }

  Future<void> _commit() async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final offline = ref.read(offlineProvider);
    final typing = _titleFocus.hasFocus;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final scope = _scope;
      if (widget.isNew) {
        await ref.read(calendarProvider.notifier).create(_build());
      } else if (scope == null || !widget.event.isRecurring) {
        await ref.read(calendarProvider.notifier).edit(_build());
      } else {
        await ref.read(calendarProvider.notifier).editScoped(widget.event.id, widget.occurrenceStart ?? (widget.event.allDay ? widget.event.startDate! : widget.event.startUtc!), _build(), scope);
      }
      container.read(hapticsProvider).success();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(offline ? offlineCopy(l10n, container.read(syncBlockProvider), l10n.calQuickSavedOffline, saved: true) : (widget.isNew ? l10n.calQuickCreated(_title.text.trim()) : l10n.calSavedChanges))));
      _snapshotSaved = true;
      closeWhenShown();
    } on CalendarException catch (e) {
      if (!mounted || isClosed(context)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
        return;
      }
      setState(() {
        _busy = false;
        _gone = !widget.isNew && e.isGone;
        _failure = e.isConflict ? null : context.l10n.errMsg(e.message);
      });
      if (e.isConflict) {
        await _resolveConflict(e.remote!);
      } else if (typing) {
        WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _titleFocus.requestFocus(); }); // ô bị tắt lúc lưu nên mất con trỏ: trả lại
      }
    }
  }

  /// Sự kiện đang sửa đã bị xóa: người dùng chủ động tạo lại từ nội dung trên form (id mới, không kèm các lần đã bỏ).
  Future<void> _recreate() async {
    if (!_valid()) return;
    await _dropNonMembers();
    if (!mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final b = _build();
    try {
      final draft = b.allDay
          ? CalendarEvent.allDay(id: newUuid(), title: b.title, startDate: b.startDate!, endDate: b.endDate!, colorIndex: b.colorIndex, noteId: b.noteId, rrule: b.rrule, location: b.location, attendees: b.attendees, reminders: b.reminders)
          : CalendarEvent.timed(id: newUuid(), title: b.title, startUtc: b.startUtc!, endUtc: b.endUtc!, tz: b.tz!, colorIndex: b.colorIndex, noteId: b.noteId, rrule: b.rrule, location: b.location, attendees: b.attendees, reminders: b.reminders);
      await ref.read(calendarProvider.notifier).create(draft);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.calQuickCreated(b.title))));
      if (mounted) {
        _snapshotSaved = true;
        context.go('/calendar');
      }
    } on CalendarException catch (e) {
      if (!mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
        return;
      }
      setState(() {
        _busy = false;
        _failure = l10n.errMsg(e.message);
      });
    }
  }

  /// Người khác đã sửa sự kiện này trước khi bạn lưu: giữ bản của bạn (ghi đè có chủ ý), dùng bản mới (bỏ thay đổi của bạn) hoặc để sau.
  Future<void> _resolveConflict(CalendarEvent remote) async {
    final t = context.tokens;
    final keepMine = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(ctx.l10n.calConflictTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s2),
            Text(ctx.l10n.calConflictText(remote.title), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s5),
            PillButton(label: ctx.l10n.calKeepMine, onTap: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: ctx.l10n.calUseRemote, kind: BtnKind.tonal, onTap: () => Navigator.of(ctx).pop(false)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: ctx.l10n.calLater, kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop()),
          ]),
        ),
      ),
    );
    if (keepMine == null || !mounted) return;
    if (keepMine) {
      _baseRevision = remote.revision;
      await _commit();
    } else {
      _snapshotSaved = true;
      setState(() {});
      if (isOnTop(context)) context.pop();
    }
  }

  bool _snapshotSaved = false;

  String _tzName(String id) {
    final z = kTimeZones.where((x) => x.id == id).firstOrNull;
    if (z == null) return offsetZoneLabel(id) ?? id;
    return switch (ref.read(calendarLabelsProvider).locale.languageCode) {
      'en' => z.en,
      'ja' => z.ja,
      _ => z.vi,
    };
  }

  Future<bool> _confirmDiscard() async {
    final t = context.tokens;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(ctx.l10n.calDiscardTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s2),
            Text(ctx.l10n.calDiscardText, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s5),
            PillButton(label: ctx.l10n.calKeepEditing, onTap: () => Navigator.of(ctx).pop(false)),
            const SizedBox(height: AppTokens.s2),
            PillButton(label: ctx.l10n.calDiscard, kind: BtnKind.dangerSoft, onTap: () => Navigator.of(ctx).pop(true)),
          ]),
        ),
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final remindersAvailable = ref.watch(remindersAvailableProvider);
    final palette = t.eventColors;
    String hm(int m) => labels.hm(DateTime(2000, 1, 1, m ~/ 60 % 24, m % 60));
    final dur = (_endDayOffset * 1440 + _end) - _start;

    Widget row({required String label, required Widget trailing, VoidCallback? onTap}) => Semantics(
          button: onTap != null,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: t.line))),
              child: Row(children: [SizedBox(width: AppTokens.d80, child: Text(label, style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w600))), Expanded(child: Align(alignment: Alignment.centerLeft, child: trailing))]),
            ),
          ),
        );

    Widget chip(String text, {bool err = false}) => Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14),
          decoration: BoxDecoration(color: err ? t.dangerSoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          alignment: Alignment.center,
          child: Text(text, style: ts(err ? t.danger : t.ink, AppTokens.tBody, w: FontWeight.w700)),
        );

    return PopScope(
      canPop: !_dirty || _busy || _snapshotSaved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          _snapshotSaved = true;
          setState(() {});
          if (isOnTop(context)) context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: MinHeightPage(child: Column(children: [
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
              child: Row(children: [
                Semantics(button: true, label: context.l10n.calClose, child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => Navigator.of(context).maybePop(), child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('x', color: t.ink))))),
                Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2), child: Text(widget.isNew ? context.l10n.calQuickTitle : context.l10n.calEditTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w700)))),
                if (canEdit) PillButton(label: context.l10n.calQuickSave, kind: BtnKind.text, expand: false, onTap: _busy ? null : _save),
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s4),
                child: BusyLock(busy: _busy, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.calQuickOffline))),
                  if (!canEdit) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(icon: 'lock', text: context.l10n.calEditLocked)),
                  if (_failure != null) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: _failure!)),
                  if (_gone)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppTokens.s3),
                      child: PillButton(key: const Key('event-recreate'), label: context.l10n.calRecreateEvent, kind: BtnKind.tonal, leading: 'plus', onTap: _busy ? null : _recreate),
                    ),
                  Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: _titleError == null ? t.line : t.danger, width: 1.5)),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: _title,
                      enabled: canEdit && !_busy,
                      focusNode: _titleFocus,
                      textInputAction: TextInputAction.done,
                      style: ts(t.ink, AppTokens.tLg, w: FontWeight.w600),
                      decoration: InputDecoration.collapsed(hintText: context.l10n.calEventName, hintStyle: ts(t.ink3, AppTokens.tLg)),
                    ),
                  ),
                  if (_titleError != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(_titleError!, style: ts(t.danger, AppTokens.tXs))),
                  Container(
                    margin: const EdgeInsets.only(top: AppTokens.s4),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.stroke),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Semantics(
                          toggled: _allDay,
                          label: context.l10n.calAllDayLabel,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: canEdit && !_busy
                                ? () => setState(() {
                                      _allDay = !_allDay;
                                      if (_followDefault) _reminders = _defaults(allDay: _allDay);
                                    })
                                : null,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 56),
                              padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s2, 0),
                              child: Row(children: [
                                AppIcon('calendar', color: t.ink3),
                                const SizedBox(width: AppTokens.s3),
                                Expanded(child: Text(context.l10n.calAllDayLabel, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                                ExcludeSemantics(child: IgnorePointer(child: Switch(value: _allDay, onChanged: (_) {}))),
                              ]),
                            ),
                          ),
                        ),
                        row(label: context.l10n.calDate, trailing: chip(labels.dayLabel(_date)), onTap: canEdit && !_busy ? _pickDate : null),
                        if (!_allDay) ...[
                          row(label: context.l10n.calStarts, trailing: chip(hm(_start)), onTap: canEdit && !_busy ? () => _pickTime(start: true) : null),
                          row(
                            label: context.l10n.calEnds,
                            trailing: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, children: [
                              chip(hm(_end), err: _rangeBad),
                              if (_endDayOffset > 0) Text('+$_endDayOffset', style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700)),
                              if (!_rangeBad) Text(labels.duration(dur), style: ts(t.ink3, AppTokens.tSm)),
                            ]),
                            onTap: canEdit && !_busy ? () => _pickTime(start: false) : null,
                          ),
                          if (_rangeBad) Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s3), child: Text(context.l10n.calEndAfterStart, style: ts(t.danger, AppTokens.tXs))),
                        ],
                        if (!_allDay && !widget.event.isRecurring)
                          row(
                            label: context.l10n.calEventTimeZone,
                            trailing: Text(_tzName(_eventTz), key: const Key('edit-tz-summary'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                            onTap: _busy ? null : _pickTz,
                          ),
                        if (!_allDay && !widget.event.isRecurring && _tzNote != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s3),
                            child: Semantics(
                              liveRegion: true,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(_tzNote!, key: const Key('edit-tz-note'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
                                if (_tzWarn != null) Text(_tzWarn!, key: const Key('edit-tz-warn'), style: ts(t.warn, AppTokens.tXs, h: 1.45)),
                              ]),
                            ),
                          ),
                        row(
                          label: context.l10n.calRepeatTitle,
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            AppIcon.sm('repeat', color: t.ink3),
                            const SizedBox(width: AppTokens.s2),
                            Flexible(child: Text(repeatSentence(RepeatDraft.fromRule(_rrule, _date), labels), key: const Key('edit-repeat-summary'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                          ]),
                          onTap: _busy ? null : _pickRepeat,
                        ),
                        row(
                          label: context.l10n.calEventReminders,
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            AppIcon.sm('bell', color: t.ink3),
                            const SizedBox(width: AppTokens.s2),
                            Flexible(child: Text(!remindersAvailable ? context.l10n.calRemindersUnavailable : (_reminders.isEmpty ? context.l10n.calNoReminders : _reminders.map((m) => reminderLabel(m, context.l10n)).join(', ')), key: const Key('edit-reminders-summary'), style: ts(_reminders.isEmpty || !remindersAvailable ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w600))),
                          ]),
                          onTap: _busy ? null : _pickReminders,
                        ),
                        row(
                          label: context.l10n.calEventLocation,
                          trailing: Text(_location.trim().isEmpty ? context.l10n.calNoneYet : _location.trim(), key: const Key('edit-location-summary'), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(_location.trim().isEmpty ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w600)),
                          onTap: _busy ? null : _pickLocation,
                        ),
                        row(
                          label: context.l10n.calEventAttendees,
                          trailing: Text(_attendees.isEmpty ? context.l10n.calNoInvitees : context.l10n.calPeopleCount(_attendees.length), key: const Key('edit-attendees-summary'), style: ts(_attendees.isEmpty ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w600)),
                          onTap: _busy ? null : _pickAttendees,
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: AppTokens.s4),
                  Text(context.l10n.calColor, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w600)),
                  const SizedBox(height: AppTokens.s2),
                  Semantics(
                    button: true,
                    label: '${context.l10n.calColor}: ${context.l10n.calColorNames[_color % context.l10n.calColorNames.length]}',
                    excludeSemantics: true, enabled: canEdit && !_busy, onTap: canEdit && !_busy ? _pickColor : null,
                    child: GestureDetector(
                      key: const Key('edit-color-row'),
                      behavior: HitTestBehavior.opaque,
                      onTap: canEdit && !_busy ? _pickColor : null,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: AppTokens.touch),
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                        child: Row(children: [
                          Container(width: AppTokens.s8, height: AppTokens.s8, alignment: Alignment.center, decoration: BoxDecoration(color: palette[_color % palette.length], shape: BoxShape.circle), child: Text(calendarColorGlyphs[_color % calendarColorGlyphs.length], style: ts(t.onColor, AppTokens.tSm, w: FontWeight.w800))),
                          const SizedBox(width: AppTokens.s3),
                          Expanded(child: Text(context.l10n.calColorNames[_color % context.l10n.calColorNames.length], key: const Key('edit-color-summary'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                          AppIcon.sm('chevron_r', color: t.ink3),
                        ]),
                      ),
                    ),
                  ),
                ])),
              ),
            ),
            if (canEdit)
              Container(
                padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3 + MediaQuery.paddingOf(context).bottom),
                decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
                child: PillButton(label: _busy ? '…' : context.l10n.calSaveEvent, leading: _busy ? null : 'check', onTap: _busy || _rangeBad ? null : _save),
              ),
          ])),
        ),
      ),
    );
  }
}

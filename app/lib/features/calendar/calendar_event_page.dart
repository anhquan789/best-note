import '../../core/widgets/route_guard.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/state/haptics.dart';
import '../../core/state/now.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/calendar_labels.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/share_event_sheet.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/calendar_event.dart';
import '../../core/utils/ids.dart';
import '../../data/meeting/meeting_notes.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/event_notes_providers.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/members_providers.dart';
import '../../data/repositories/note_documents_repository.dart';
import '../../data/repositories/calendar_repository.dart';
import '../../data/calendar/recurrence_edit.dart';
import 'event_paths.dart';
import 'scope_chooser.dart';
import '../../l10n/l10n.dart';
import 'calendar_l10n.dart';
import '../../data/providers/entry_providers.dart';

/// SCR-CAL-EVENT — chi tiết sự kiện: tiêu đề + màu, đếm ngược trong ngày, ngày giờ (kèm múi giờ gốc nếu khác), dải ngày, ghi chú,
/// thanh Sửa/Xóa (editor+), xóa có Hoàn tác. Trạng thái: loading, không tìm thấy, ngoại tuyến, chỉ xem.
class CalendarEventPage extends ConsumerWidget {
  const CalendarEventPage({super.key, required this.eventId, this.occurrenceStart});
  final String eventId;

  /// Lần xảy ra đang xem/sửa (UTC) khi mở từ sự kiện lặp; null = chính sự kiện.
  final DateTime? occurrenceStart;

  /// Bản mới cùng nội dung với [source] (một lần xảy ra nếu là sự kiện lặp): không lặp, không kéo theo ghi chú liên kết.
  Future<void> _duplicate(BuildContext context, WidgetRef ref, CalendarEvent source) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final id = newUuid();
    final copy = source.allDay
        ? CalendarEvent.allDay(id: id, title: source.title, startDate: source.startDate!, endDate: source.endDate, colorIndex: source.colorIndex, location: source.location, attendees: source.attendees, reminders: source.reminders)
        : CalendarEvent.timed(id: id, title: source.title, startUtc: source.startUtc!, endUtc: source.endUtc!, tz: source.tz!, colorIndex: source.colorIndex, location: source.location, attendees: source.attendees, reminders: source.reminders);
    try {
      await ref.read(calendarProvider.notifier).create(copy);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.calDuplicated)));
      if (context.mounted) context.pushReplacement(eventPath(id));
    } on CalendarException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final data = ref.watch(calendarProvider);
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final event = data.asData?.value.eventById(eventId);
    // Sự kiện ngoài khoảng đang nạp: tìm trong máy trước khi nói không có (Q299).
    final far = event == null && (data.asData?.value.local ?? false) ? ref.watch(farEventProvider(eventId)) : null;
    final searching = far != null && (far.isLoading || far.value == true);
    final at = occurrenceStart;
    // Sự kiện lặp mở từ một lần xảy ra thì hiển thị lần đó (giờ, ngày, đếm ngược), không phải ngày đầu của chuỗi.
    final view = (event != null && event.isRecurring && at != null) ? event.asOccurrence(at) : event;

    Widget header() => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
          child: Row(children: [
            _IconBtn(icon: 'arrow_left', label: context.l10n.calBack, onTap: () => context.canPop() ? context.pop() : context.go('/calendar')),
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2), child: Text(context.l10n.calEventTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w700)))),
            if (event != null) ...[
              if (ref.watch(entryAvailableProvider(Entry.eventShare))) _IconBtn(icon: 'link', label: context.l10n.calShare, onTap: () => showShareEventSheet(context, eventId: event.id, eventTitle: event.title, occurrenceUtc: at, recurring: event.isOccurrence)),
              if (canEdit) _IconBtn(icon: 'edit', label: context.l10n.calEditTitle, onTap: () => context.push(eventPath(eventId, at: at, edit: true))),
              _MoreMenu(canEdit: canEdit, onDuplicate: () => _duplicate(context, ref, view!), onDelete: () => _confirmDelete(context, ref, event, tz, labels, at)),
            ],
          ]),
        );

    Widget body;
    if ((data.isLoading && !data.hasValue) || searching) {
      body = const Padding(padding: EdgeInsets.only(top: AppTokens.s4), child: NotesSkeleton());
    } else if (event == null) {
      body = StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.calEventOpenError,
        text: context.l10n.calEventNotFound,
        actions: [PillButton(label: context.l10n.calBack, kind: BtnKind.tonal, expand: false, onTap: () => context.canPop() ? context.pop() : context.go('/calendar'))],
      );
    } else {
      body = _Body(event: view!, tz: tz, labels: labels, canEdit: canEdit, occurrence: event.isRecurring ? at : null);
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          header(),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.calOfflineViewing)),
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s4), child: body)),
          if (event != null && canEdit)
            Container(
              padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3 + MediaQuery.paddingOf(context).bottom),
              decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
              child: Row(children: [
                Expanded(child: PillButton(label: context.l10n.calEdit, leading: 'edit', onTap: () => context.push(eventPath(eventId, at: at, edit: true)))),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: PillButton(label: context.l10n.calDelete, leading: 'trash', kind: BtnKind.dangerSoft, onTap: () => _confirmDelete(context, ref, event, tz, labels, at))),
              ]),
            ),
        ]),
      ),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref, CalendarEvent event, String tz, CalendarLabels labels, DateTime? at) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final occurrence = event.isRecurring ? (at ?? (event.allDay ? event.startDate! : event.startUtc!)) : null;
  final day = (occurrence != null ? event.asOccurrence(occurrence) : event).daySpan(tz).$1;
  final result = await showDialog<_Deleted>(
    context: context,
    builder: (_) => UncontrolledProviderScope(container: container, child: _DeleteDialog(event: event, occurrence: occurrence, tz: tz, labels: labels, subtitle: '${event.title} · ${labels.dayLabel(day)}')),
  );
  if (result == null) return;
  final removed = result.event;
  container.read(hapticsProvider).warning();
  // Hộp xóa đã đóng và trả kết quả nên màn sự kiện đang ở trên cùng.
  if (context.mounted && isOnTop(context) && router.canPop()) {
    router.pop();
  } else {
    router.go('/calendar');
  }
  showAppSnackBar(messenger..hideCurrentSnackBar(), l10n.calDeleted(removed.title),
      action: SnackBarAction(
        label: l10n.calUndo,
        onPressed: () {
          container.read(hapticsProvider).tap();
          final n = container.read(calendarProvider.notifier);
          final undo = result.change == null ? n.restore(removed) : n.restoreScoped(removed, result.change!);
          undo.catchError((Object e) {
            messenger.showSnackBar(SnackBar(content: Text(e is CalendarException ? l10n.errMsg(e.message) : l10n.calErrorFallback)));
          });
        },
      ));
}

/// Kết quả xóa: sự kiện gốc (trước khi xóa) và, với sự kiện lặp, thay đổi theo phạm vi để hoàn tác đúng.
class _Deleted {
  const _Deleted(this.event, this.change);
  final CalendarEvent event;
  final ScopedChange? change;
}

class _DeleteDialog extends ConsumerStatefulWidget {
  const _DeleteDialog({required this.event, required this.occurrence, required this.tz, required this.labels, required this.subtitle});
  final CalendarEvent event;

  /// Lần xảy ra đang xóa (null khi sự kiện không lặp).
  final DateTime? occurrence;
  final String tz;
  final CalendarLabels labels;
  final String subtitle;

  @override
  ConsumerState<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends ConsumerState<_DeleteDialog> {
  bool _busy = false;
  String? _error;
  CalendarEvent? _conflict; // bản mới do người khác vừa sửa
  EditScope _scope = EditScope.thisOnly;

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final n = ref.read(calendarProvider.notifier);
      final _Deleted done;
      if (widget.event.isRecurring) {
        final change = await n.deleteScoped(widget.event.id, widget.occurrence!, _scope, revision: _conflict?.revision);
        done = _Deleted(widget.event, change);
      } else {
        done = _Deleted(await n.delete(widget.event.id, revision: _conflict?.revision), null);
      }
      if (mounted && isOnTop(context)) Navigator.of(context).pop(done);
    } on CalendarException catch (e) {
      if (!mounted || isClosed(context)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
      } else {
        setState(() {
          _busy = false;
          _conflict = e.remote;
          _error = e.isConflict ? null : context.l10n.errMsg(e.message);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(widget.event.isRecurring ? context.l10n.calDeleteRepeatTitle : context.l10n.calDeleteTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s2),
          Text(widget.subtitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
          if (!canEdit) ...[const SizedBox(height: AppTokens.s3), NoteBox(icon: 'lock', text: context.l10n.calDeleteViewOnly)],
          if (widget.event.isRecurring && canEdit) ...[
            const SizedBox(height: AppTokens.s3),
            ScopeChooser(value: _scope, enabled: !_busy, onChanged: (s) => setState(() => _scope = s)),
            const SizedBox(height: AppTokens.s2),
            _Strip(event: widget.event, occurrence: widget.occurrence!, scope: _scope, tz: widget.tz, labels: widget.labels),
          ],
          if (canEdit && widget.event.attendees.isNotEmpty) ...[const SizedBox(height: AppTokens.s3), _Impact(icon: 'bell_off', text: context.l10n.calDeleteNotifies(widget.event.attendees.length))],
          if (canEdit && widget.event.noteId.isNotEmpty) ...[const SizedBox(height: AppTokens.s2), _Impact(icon: 'note', text: context.l10n.calDeleteKeepsNote)],
          if (_error != null) ...[const SizedBox(height: AppTokens.s3), NoteBox(tone: NoteTone.danger, icon: 'alert', text: _error!)],
          if (_conflict != null) ...[const SizedBox(height: AppTokens.s3), NoteBox(tone: NoteTone.warn, icon: 'alert', text: context.l10n.calDeleteConflict(_conflict!.title))],
          const SizedBox(height: AppTokens.s5),
          Row(children: [
            Expanded(child: PillButton(label: context.l10n.calCancel, kind: BtnKind.text, onTap: _busy ? null : () => Navigator.of(context).pop())),
            if (canEdit) ...[const SizedBox(width: AppTokens.s2), Expanded(child: PillButton(label: _busy ? '…' : (_conflict != null ? context.l10n.calDeleteAnyway : context.l10n.calDelete), leading: _busy ? null : 'trash', kind: BtnKind.danger, onTap: _busy ? null : _delete))],
          ]),
        ]),
      ),
    );
  }
}

/// Một dòng hệ quả của việc xóa (người tham gia nhận thông báo hủy, ghi chú được giữ).
class _Impact extends StatelessWidget {
  const _Impact({required this.icon, required this.text});
  final String icon, text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppIcon.sm(icon, color: t.ink3),
      const SizedBox(width: AppTokens.s2),
      Expanded(child: Text(text, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
    ]);
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: t.ink)))),
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.canEdit, required this.onDuplicate, required this.onDelete});
  final bool canEdit;
  final VoidCallback onDuplicate, onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PopupMenuButton<String>(
      tooltip: context.l10n.calMore,
      color: t.surface,
      onSelected: (v) => v == 'dup' ? onDuplicate() : onDelete(),
      itemBuilder: (_) => [
        if (canEdit) PopupMenuItem(value: 'dup', height: AppTokens.touch, child: Row(children: [AppIcon('copy', color: t.ink), const SizedBox(width: AppTokens.s3), Text(context.l10n.calDuplicate, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))])),
        if (canEdit) PopupMenuItem(value: 'del', height: AppTokens.touch, child: Row(children: [AppIcon('trash', color: t.danger), const SizedBox(width: AppTokens.s3), Text(context.l10n.calDeleteEvent, style: ts(t.danger, AppTokens.tBody, w: FontWeight.w600))])),
      ],
      child: Semantics(label: context.l10n.calMore, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('more_v', color: t.ink)))),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.event, required this.tz, required this.labels, required this.canEdit, this.occurrence});
  final DateTime? occurrence;
  final CalendarEvent event;
  final String tz;
  final CalendarLabels labels;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final palette = t.eventColors;
    final color = palette[event.colorIndex % palette.length];
    final now = ref.watch(viewerNowProvider);
    final (first, last) = event.daySpan(tz);
    final multiDay = last.isAfter(first);
    final soft = Color.alphaBlend(color.withValues(alpha: .16), t.surface);

    Widget section(List<Widget> rows) => Container(
          margin: const EdgeInsets.only(top: AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: ClipRRect(borderRadius: BorderRadius.circular(AppTokens.rLg - AppTokens.stroke), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows)),
        );

    final dateText = multiDay ? '${labels.fullDate(first)} – ${labels.fullDate(last)}' : labels.dayFullLabel(first);
    String? range, duration;
    if (!event.allDay) {
      final s = event.startIn(tz), e = event.endIn(tz);
      range = '${labels.hm(s)} – ${labels.hm(e)}';
      duration = labels.duration(event.endUtc!.difference(event.startUtc!).inMinutes);
    }

    // Đếm ngược chỉ cho sự kiện có giờ đang/sắp diễn ra trong ngày hôm nay.
    Widget? countdown;
    if (!event.allDay) {
      final todayKey = DateTime(now.year, now.month, now.day);
      if (sameDay(first, todayKey) || (!todayKey.isBefore(first) && !todayKey.isAfter(last))) {
        final nowInst = utcFromWall(DateTime(now.year, now.month, now.day, now.hour, now.minute), tz);
        final start = event.startUtc!, end = event.endUtc!;
        double p;
        String text;
        if (nowInst.isBefore(start)) {
          p = 0;
          text = context.l10n.calStartsIn(labels.duration(start.difference(nowInst).inMinutes.clamp(1, 1 << 30)));
        } else if (nowInst.isBefore(end)) {
          p = nowInst.difference(start).inSeconds / end.difference(start).inSeconds;
          text = context.l10n.calRemaining(labels.duration(end.difference(nowInst).inMinutes.clamp(1, 1 << 30)));
        } else {
          p = 1;
          text = context.l10n.calEnded;
        }
        countdown = Container(
          margin: const EdgeInsets.only(top: AppTokens.s4),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), boxShadow: t.elev1),
          child: Row(children: [
            SizedBox(width: AppTokens.touchMin, height: AppTokens.touchMin, child: CircularProgressIndicator(value: p, strokeWidth: 5, color: color, backgroundColor: t.surface3)),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Text(text, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
          ]),
        );
      }
    }

    final differentZone = !event.allDay && event.tz != tz;
    final index = ref.watch(eventIndexProvider);
    final dayEvents = index?.on(first).where((e) => !e.allDay).toList() ?? const <CalendarEvent>[];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(AppTokens.s5),
        decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: color.withValues(alpha: .3))),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: AppTokens.d6, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.d3))),
            const SizedBox(width: AppTokens.d14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Semantics(header: true, child: Text(event.title, style: ts(t.ink, AppTokens.tHeadline, w: FontWeight.w800, h: 1.15))),
                const SizedBox(height: AppTokens.s3),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (event.allDay) _Badge(text: context.l10n.calAllDayLabel),
                  _Badge(text: context.l10n.calColorNames[event.colorIndex % context.l10n.calColorNames.length], dot: color),
                ]),
              ]),
            ),
          ]),
        ),
      ),
      ?countdown,
      section([
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: AppIcon('clock', color: t.ink3)),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(dateText, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                if (range != null) Text.rich(TextSpan(children: [TextSpan(text: range, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)), TextSpan(text: ' ($duration)', style: ts(t.ink3, AppTokens.tSm))])),
                if (!event.allDay) Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: Text('${context.l10n.calYourTime}$tz', style: ts(t.ink3, AppTokens.tSm))),
                if (differentZone)
                  Container(
                    margin: const EdgeInsets.only(top: AppTokens.s2),
                    padding: const EdgeInsets.all(AppTokens.s3),
                    decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
                    child: Row(children: [
                      AppIcon.sm('globe', color: t.info),
                      const SizedBox(width: AppTokens.s2),
                      Expanded(child: Text('${context.l10n.calOriginalZone}${event.tz} · ${labels.hm(wallTime(event.startUtc!, event.tz!))} – ${labels.hm(wallTime(event.endUtc!, event.tz!))}', style: ts(t.info, AppTokens.tSm, w: FontWeight.w600))),
                    ]),
                  ),
                if (!event.allDay && dayEvents.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTokens.s3),
                    child: _DayBar(events: dayEvents, current: event, tz: tz, day: first, color: color),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
      _NoteSection(eventId: event.id, hasNote: event.noteId.isNotEmpty, noteId: event.noteId, canEdit: canEdit, occurrence: occurrence),
      if (!canEdit) Padding(padding: const EdgeInsets.only(top: AppTokens.s4), child: NoteBox(icon: 'lock', text: context.l10n.calViewOnlyEvent)),
    ]);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.dot});
  final String text;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (dot != null) ...[Container(width: AppTokens.s2, height: AppTokens.s2, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)), const SizedBox(width: AppTokens.s1h)],
        Text(text, style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700)),
      ]),
    );
  }
}

/// Dải 24 giờ của ngày với các sự kiện có giờ; sự kiện đang xem được tô màu.
class _DayBar extends StatelessWidget {
  const _DayBar({required this.events, required this.current, required this.tz, required this.day, required this.color});
  final List<CalendarEvent> events;
  final CalendarEvent current;
  final String tz;
  final DateTime day;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    int minutes(DateTime w) => DateTime.utc(w.year, w.month, w.day, w.hour, w.minute).difference(DateTime.utc(day.year, day.month, day.day)).inMinutes.clamp(0, 1440);
    return ExcludeSemantics(
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return Container(
          height: AppTokens.d10,
          decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.d5)),
          child: Stack(children: [
            for (final e in events)
              Positioned(
                left: minutes(e.startIn(tz)) / 1440 * w,
                width: ((minutes(e.endIn(tz)) - minutes(e.startIn(tz))) / 1440 * w).clamp(3.0, w),
                top: 0,
                bottom: 0,
                child: DecoratedBox(decoration: BoxDecoration(color: e.id == current.id ? color : t.ink3.withValues(alpha: .4), borderRadius: BorderRadius.circular(AppTokens.d3))),
              ),
          ]),
        );
      }),
    );
  }
}

/// Dải các lần kế tiếp; các lần sẽ bị xóa theo phạm vi đang chọn bị gạch (như `dl-strip` trong prototype).
class _Strip extends StatelessWidget {
  const _Strip({required this.event, required this.occurrence, required this.scope, required this.tz, required this.labels});
  final CalendarEvent event;
  final DateTime occurrence;
  final EditScope scope;
  final String tz;
  final CalendarLabels labels;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final from = event.asOccurrence(occurrence).daySpan(tz).$1;
    final occ = event.occurrencesBetween(from, DateTime(from.year + 2, from.month, from.day), viewerTz: tz, limit: 6);
    return SingleChildScrollView(
      key: const Key('delete-strip'),
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (var i = 0; i < occ.length; i++)
          Builder(builder: (context) {
            final gone = scope != EditScope.thisOnly || i == 0;
            final day = occ[i].daySpan(tz).$1;
            final style = ts(gone ? t.danger : t.ink, AppTokens.tXs, w: FontWeight.w700, h: 1.2).copyWith(decoration: gone ? TextDecoration.lineThrough : null);
            return Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              margin: const EdgeInsets.only(right: AppTokens.s1h),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1),
              decoration: BoxDecoration(color: gone ? t.dangerSoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(labels.dowShort(day.weekday), style: style), Text(labels.dayMonth(day), style: style)]),
            );
          }),
        if (scope != EditScope.thisOnly) Text('…', style: ts(t.danger, AppTokens.tXs, w: FontWeight.w700)),
      ]),
    );
  }
}

/// Ghi chú của sự kiện: có thì mở, chưa có thì người sửa được tạo "tờ họp" (khung Chương trình / Ghi chú / Việc cần làm) và gắn vào sự kiện.
/// Sự kiện lặp mở từ một lần xảy ra: ghi chú của BUỔI NÀY (bảng liên kết `event_notes`, mang việc chưa xong từ buổi trước), ghi chú CẢ CHUỖI và nút mở ghi chú buổi trước.
class _NoteSection extends ConsumerStatefulWidget {
  const _NoteSection({required this.eventId, required this.hasNote, required this.noteId, required this.canEdit, this.occurrence});

  /// Lần xảy ra đang xem (UTC) của sự kiện lặp; null = ghi chú của chính sự kiện/cả chuỗi.
  final DateTime? occurrence;
  final String eventId, noteId;
  final bool hasNote, canEdit;

  @override
  ConsumerState<_NoteSection> createState() => _NoteSectionState();
}

class _NoteSectionState extends ConsumerState<_NoteSection> {
  bool _busy = false;

  Future<void> _create({DateTime? occurrence}) async {
    if (_busy) return;
    final series = ref.read(calendarProvider).asData?.value.eventById(widget.eventId);
    if (series == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      final docs = ref.read(noteDocumentsRepositoryProvider);
      NoteDocument? previous;
      if (occurrence != null) {
        final prevId = previousOccurrenceNote(ref.read(eventNotesProvider).value ?? const [], series.id, occurrence);
        if (prevId != null) {
          try {
            previous = await docs.load(prevId);
          } catch (_) {
            previous = null; // không đọc được buổi trước thì vẫn tạo tờ mới, chỉ không mang việc sang
          }
        }
      }
      final record = buildMeetingNote(series, occurrenceStartUtc: occurrence, previous: previous, newId: newUuid, now: ref.read(clockProvider)(), actorId: ref.read(meIdProvider));
      final saved = await docs.create(record.doc.copyWith(revision: 0));
      try {
        if (occurrence != null) {
          await ref.read(eventNotesProvider.notifier).link(EventNoteLink(eventId: series.id, occurrenceStartUtc: occurrence, noteId: saved.id));
        } else {
          await ref.read(calendarProvider.notifier).edit(series.copyWith(noteId: saved.id));
        }
      } catch (_) {
        // Bước gắn lỗi: bỏ ghi chú vừa tạo để không còn ghi chú mồ côi (bấm lại sẽ tạo lại từ đầu, chỉ còn một).
        try {
          await docs.discard(saved.id);
        } catch (_) {}
        rethrow;
      }
      if (!mounted) return;
      router.push('/notes/edit/${saved.id}');
    } on DocumentException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.errMsg(e.message))));
    } on CalendarException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.errMsg(e.message))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.calNoteCreateFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget card(String key, String label, String icon, VoidCallback? onTap) => Semantics(
          button: true,
          enabled: onTap != null,
          excludeSemantics: true, onTap: onTap,
          label: label,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              margin: const EdgeInsets.only(top: AppTokens.s4),
              padding: const EdgeInsets.all(AppTokens.s4),
              decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
              child: Row(children: [AppIcon(icon, color: t.primary), const SizedBox(width: AppTokens.s3), Expanded(child: Text(label, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700)))]),
            ),
          ),
        );
    final occ = widget.occurrence;
    if (occ != null) {
      final links = ref.watch(eventNotesProvider).value ?? const <EventNoteLink>[];
      final occId = noteForOccurrence(links, widget.eventId, occ);
      final seriesId = seriesNoteFor(links, widget.eventId) ?? (widget.hasNote ? widget.noteId : null);
      final prevId = previousOccurrenceNote(links, widget.eventId, occ);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (occId != null)
          card('event-note-open-occ', context.l10n.calOpenOccurrenceNote, 'note', () => context.push('/notes/edit/$occId'))
        else if (widget.canEdit)
          card('event-note-create-occ', _busy ? context.l10n.calNoteCreating : context.l10n.calCreateOccurrenceNote, 'plus', _busy ? null : () => _create(occurrence: occ)),
        if (prevId != null) card('event-note-open-prev', context.l10n.calOpenPreviousNote, 'note', () => context.push('/notes/edit/$prevId')),
        if (seriesId != null)
          card('event-note-open-series', context.l10n.calOpenSeriesNote, 'note', () => context.push('/notes/edit/$seriesId'))
        else if (widget.canEdit)
          card('event-note-create-series', _busy ? context.l10n.calNoteCreating : context.l10n.calCreateSeriesNote, 'plus', _busy ? null : _create),
        card('event-series-timeline', context.l10n.seriesMeetTitle, 'repeat', () => context.push('/calendar/meetings/series/${widget.eventId}')),
        if (occId == null && seriesId == null && prevId == null && !widget.canEdit)
          Container(
            margin: const EdgeInsets.only(top: AppTokens.s4),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
            child: Text(context.l10n.calNoNote, style: ts(t.ink3, AppTokens.tSm)),
          ),
      ]);
    }
    if (widget.hasNote) return card('event-note-open', context.l10n.calOpenNote, 'note', () => context.push('/notes/edit/${widget.noteId}'));
    if (widget.canEdit) return card('event-note-create', _busy ? context.l10n.calNoteCreating : context.l10n.calCreateNote, 'plus', _busy ? null : _create);
    return Container(
      margin: const EdgeInsets.only(top: AppTokens.s4),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Text(context.l10n.calNoNote, style: ts(t.ink3, AppTokens.tSm)),
    );
  }
}

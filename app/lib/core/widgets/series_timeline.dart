import '../state/prefs.dart';
import '../state/now.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/meeting/event_note_series.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/event_note_series_providers.dart';
import '../../data/repositories/calendar_repository.dart' show CalendarException;
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../utils/calendar_labels.dart';
import '../utils/zoned_time.dart';
import 'app_icon.dart';
import 'app_widgets.dart';
import 'skeleton.dart';
import 'state_block.dart';
import '../../l10n/l10n.dart';

/// Dòng thời gian các lần họp của một chuỗi (SCR-EVN-SERIES, SCR-MEET-SERIES): mỗi lần một thẻ với trạng thái, ghi chú (mở/tạo) và đánh dấu ghi chú đang xem.
class SeriesTimelineView extends ConsumerStatefulWidget {
  const SeriesTimelineView({super.key, required this.eventId, required this.onOpenNote, this.currentNoteId});
  final String eventId;
  final String? currentNoteId;
  final ValueChanged<String> onOpenNote;

  @override
  ConsumerState<SeriesTimelineView> createState() => _SeriesTimelineViewState();
}

class _SeriesTimelineViewState extends ConsumerState<SeriesTimelineView> {
  DateTime? _busy;

  Future<void> _create(DateTime start) async {
    if (_busy != null) return;
    setState(() => _busy = start);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final failedText = context.l10n.seriesCreateFailed;
    try {
      final id = await ref.read(createSessionNoteProvider)(widget.eventId, start);
      if (mounted) widget.onOpenNote(id);
    } on CalendarException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failedText)));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cal = ref.watch(calendarProvider);
    final sessions = ref.watch(seriesSessionsProvider(widget.eventId));
    final event = cal.asData?.value.eventById(widget.eventId);
    if (cal.hasError && event == null) {
      return StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.l10n.seriesLoadError,
        text: '',
        actions: [PillButton(label: context.l10n.seriesRetry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(calendarProvider))],
      );
    }
    if (cal.isLoading && event == null) return const SingleChildScrollView(child: NotesSkeleton());
    // Chuỗi ngoài khoảng đang nạp: tìm trong máy trước khi nói không có (Q299).
    final far = event == null && (cal.asData?.value.local ?? false) ? ref.watch(farEventProvider(widget.eventId)) : null;
    if (far != null && (far.isLoading || far.value == true)) return const SingleChildScrollView(child: NotesSkeleton());
    if (sessions == null || event == null) return StateBlock(art: SizedBox.shrink(), title: context.l10n.seriesEmpty, text: '');
    if (sessions.isEmpty) return StateBlock(art: SizedBox.shrink(), title: context.l10n.seriesEmpty, text: '');
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    final nowUtc = utcFromWall(viewerWall(ref.watch(clockProvider)(), ref.watch(profileTzProvider)), tz);
    final held = sessions.where((s) => s.state == SessionState.held).length;
    final dur = event.allDay ? null : event.endUtc!.difference(event.startUtc!);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
      children: [
        Text(event.title, key: const Key('series-title'), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
        const SizedBox(height: AppTokens.s1),
        Text(context.l10n.seriesSummary(held, sessions.length - held), key: const Key('series-summary'), style: ts(t.ink2, AppTokens.tSm)),
        const SizedBox(height: AppTokens.s3),
        NoteBox(icon: 'info', text: '${context.l10n.seriesRule}. ${context.l10n.seriesRuleText}'),
        const SizedBox(height: AppTokens.s3),
        for (final s in sessions)
          _SessionCard(
            key: Key('series-row-${s.ordinal}'),
            session: s,
            when: event.allDay ? '${labels.dayLabel(s.startUtc)} · ${context.l10n.seriesAllDay}' : _when(labels, wallTime(s.startUtc, tz), wallTime(s.startUtc.add(dur!), tz)),
            live: !event.allDay && !s.startUtc.isAfter(nowUtc) && s.state == SessionState.upcoming,
            current: widget.currentNoteId != null && s.noteId == widget.currentNoteId,
            canEdit: canEdit,
            busy: _busy != null && s.startUtc.isAtSameMomentAs(_busy!),
            onOpen: s.noteId == null ? null : () => widget.onOpenNote(s.noteId!),
            onCreate: s.noteId == null && canEdit ? () => _create(s.startUtc) : null,
          ),
      ],
    );
  }

  static String _when(CalendarLabels labels, DateTime a, DateTime b) => '${labels.dayLabel(a)} · ${labels.hm(a)} – ${labels.hm(b)}';
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({super.key, required this.session, required this.when, required this.live, required this.current, required this.canEdit, required this.busy, this.onOpen, this.onCreate});
  final SeriesSession session;
  final String when;
  final bool live, current, canEdit, busy;
  final VoidCallback? onOpen, onCreate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final upcoming = session.state == SessionState.upcoming;
    final status = live ? context.l10n.seriesLive : (upcoming ? context.l10n.seriesUpcoming : context.l10n.seriesHeld);
    final action = onOpen != null
        ? PillButton(key: Key('series-open-${session.ordinal}'), label: context.l10n.seriesOpenNote, kind: BtnKind.tonal, leading: 'note', expand: false, small: true, onTap: onOpen)
        : onCreate != null
            ? PillButton(key: Key('series-create-${session.ordinal}'), label: busy ? context.l10n.seriesCreating : (upcoming ? context.l10n.seriesPrepareNote : context.l10n.seriesCreateNote), kind: BtnKind.outline, leading: 'plus', expand: false, small: true, onTap: busy ? null : onCreate)
            : Text(context.l10n.seriesNoNote, key: Key('series-none-${session.ordinal}'), style: ts(t.ink3, AppTokens.tSm));
    return Semantics(
      container: true,
      label: '${context.l10n.seriesOrdinal(session.ordinal)}, $when, $status',
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTokens.s2),
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: current ? t.surface2 : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: current ? t.accent : t.line, width: current ? AppTokens.strokeStrong : AppTokens.stroke)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(context.l10n.seriesOrdinal(session.ordinal), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            const SizedBox(width: AppTokens.s2),
            _Pill(status, strong: live || upcoming),
            if (current) ...[const SizedBox(width: AppTokens.s2), _Pill(context.l10n.seriesThisNote, strong: true)],
          ]),
          const SizedBox(height: AppTokens.s1),
          Text(when, style: ts(t.ink2, AppTokens.tSm)),
          const SizedBox(height: AppTokens.s2),
          action,
        ]),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.strong = false});
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Text(text, style: ts(strong ? t.warn : t.ink2, AppTokens.tMicro, w: FontWeight.w700)),
    );
  }
}

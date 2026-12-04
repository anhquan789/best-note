import 'package:flutter/material.dart';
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
import 'series_strings.dart';
import 'skeleton.dart';
import 'state_block.dart';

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
    try {
      final id = await ref.read(createSessionNoteProvider)(widget.eventId, start);
      if (mounted) widget.onOpenNote(id);
    } on CalendarException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text(SeriesStrings.createFailed)));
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
        title: SeriesStrings.loadError,
        text: '',
        actions: [PillButton(label: SeriesStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(calendarProvider))],
      );
    }
    if (cal.isLoading && event == null) return const SingleChildScrollView(child: NotesSkeleton());
    if (sessions == null || event == null) return const StateBlock(art: SizedBox.shrink(), title: SeriesStrings.empty, text: '');
    if (sessions.isEmpty) return const StateBlock(art: SizedBox.shrink(), title: SeriesStrings.empty, text: '');
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    final nowUtc = utcFromWall(ref.watch(clockProvider)(), tz);
    final held = sessions.where((s) => s.state == SessionState.held).length;
    final dur = event.allDay ? null : event.endUtc!.difference(event.startUtc!);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
      children: [
        Text(event.title, key: const Key('series-title'), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
        const SizedBox(height: AppTokens.s1),
        Text(SeriesStrings.summary(held, sessions.length - held), key: const Key('series-summary'), style: ts(t.ink2, AppTokens.tSm)),
        const SizedBox(height: AppTokens.s3),
        const NoteBox(icon: 'info', text: '${SeriesStrings.rule}. ${SeriesStrings.ruleText}'),
        const SizedBox(height: AppTokens.s3),
        for (final s in sessions)
          _SessionCard(
            key: Key('series-row-${s.ordinal}'),
            session: s,
            when: event.allDay ? '${labels.dayLabel(s.startUtc)} · ${SeriesStrings.allDay}' : _when(labels, wallTime(s.startUtc, tz), wallTime(s.startUtc.add(dur!), tz)),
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
    final status = live ? SeriesStrings.live : (upcoming ? SeriesStrings.upcoming : SeriesStrings.held);
    final action = onOpen != null
        ? PillButton(key: Key('series-open-${session.ordinal}'), label: SeriesStrings.openNote, kind: BtnKind.tonal, leading: 'note', expand: false, small: true, onTap: onOpen)
        : onCreate != null
            ? PillButton(key: Key('series-create-${session.ordinal}'), label: busy ? SeriesStrings.creating : (upcoming ? SeriesStrings.prepareNote : SeriesStrings.createNote), kind: BtnKind.outline, leading: 'plus', expand: false, small: true, onTap: busy ? null : onCreate)
            : Text(SeriesStrings.noNote, key: Key('series-none-${session.ordinal}'), style: ts(t.ink3, AppTokens.tSm));
    return Semantics(
      container: true,
      label: '${SeriesStrings.ordinal(session.ordinal)}, $when, $status',
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTokens.s2),
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: current ? t.surface2 : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: current ? t.accent : t.line, width: current ? AppTokens.strokeStrong : AppTokens.stroke)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(SeriesStrings.ordinal(session.ordinal), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            const SizedBox(width: AppTokens.s2),
            _Pill(status, strong: live || upcoming),
            if (current) ...[const SizedBox(width: AppTokens.s2), _Pill(SeriesStrings.thisNote, strong: true)],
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
      child: Text(text, style: ts(strong ? t.accent : t.ink2, AppTokens.tMicro, w: FontWeight.w700)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/event_route.dart';
import '../../core/utils/zoned_time.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/series_strings.dart';
import '../../data/providers/event_note_source_providers.dart';
import 'event_note_strings.dart';
import 'meeting_mode_strings.dart';

/// SCR-EVN-NOTE: thẻ đầu ghi chú thuộc sự kiện — tên, giờ (múi giờ người xem), nơi, số người được mời, lần thứ mấy của chuỗi, lối mở sự kiện và xem ai xem/sửa được.
/// Không hiện gì với ghi chú thường.
class EventNoteHeader extends ConsumerWidget {
  const EventNoteHeader({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(eventNoteSourceProvider(noteId));
    if (source == null) return const SizedBox.shrink();
    final t = context.tokens;
    final labels = ref.watch(calendarLabelsProvider);
    final tz = ref.watch(viewerTzProvider);
    final e = source.event;
    final occ = source.occurrenceStartUtc;
    String? when;
    if (e.allDay) {
      when = occ == null ? null : '${labels.dayLabel(occ)} · ${labels.dayMonth(occ)}';
    } else if (occ != null) {
      final s = wallTime(occ, tz), end = wallTime(occ.add(e.endUtc!.difference(e.startUtc!)), tz);
      when = '${labels.dayLabel(s)} · ${labels.hm(s)} – ${labels.hm(end)}';
    }
    final meta = [
      ?when,
      if (source.ordinal != null) EventNoteStrings.ordinal(source.ordinal!) else if (source.isSeriesNote && e.isRecurring) EventNoteStrings.series,
      if (e.location.isNotEmpty) e.location,
      EventNoteStrings.attendees(e.attendees.length),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s3),
      child: Container(
        key: const Key('event-note-header'),
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            AppIcon.sm('calendar', color: t.accent),
            const SizedBox(width: AppTokens.s2),
            Flexible(child: Text(EventNoteStrings.badge, style: ts(t.accent, AppTokens.tSm, w: FontWeight.w700))),
          ]),
          const SizedBox(height: AppTokens.s2),
          Semantics(header: true, child: Text(e.title, key: const Key('event-note-title'), maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700, h: 1.25))),
          const SizedBox(height: AppTokens.s1),
          for (final line in meta) Text(line, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            PillButton(key: const Key('event-note-open'), label: EventNoteStrings.openEvent, kind: BtnKind.tonal, leading: 'calendar', expand: false, small: true, onTap: () => context.push(eventPath(e.id, at: occ))),
            if (e.isRecurring) PillButton(key: const Key('event-note-series'), label: SeriesStrings.title, kind: BtnKind.outline, leading: 'repeat', expand: false, small: true, onTap: () => context.push('/notes/edit/$noteId/series')),
            if (e.isRecurring && occ != null && (source.ordinal ?? 0) > 1) PillButton(key: const Key('event-note-previous'), label: SeriesStrings.prevTitle, kind: BtnKind.outline, leading: 'compare', expand: false, small: true, onTap: () => context.push('/notes/edit/$noteId/previous')),
            PillButton(key: const Key('event-note-meeting'), label: MeetingModeStrings.title, kind: BtnKind.tonal, leading: 'clock', expand: false, small: true, onTap: () => context.push('/notes/edit/$noteId/meeting')),
            PillButton(key: const Key('event-note-access'), label: EventNoteStrings.whoCanView, kind: BtnKind.outline, leading: 'users', expand: false, small: true, onTap: () => context.push('/notes/edit/$noteId/access')),
          ]),
        ]),
      ),
    );
  }
}

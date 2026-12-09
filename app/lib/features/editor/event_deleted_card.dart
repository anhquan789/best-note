import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/meeting/event_note_series.dart';
import '../../data/meeting/meeting_notes.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/providers/event_note_series_providers.dart';
import '../../data/providers/event_notes_providers.dart';
import '../../data/repositories/calendar_repository.dart' show CalendarException;
import '../../l10n/l10n.dart';

/// SCR-EVN-DELETED (Gói WP-09, lát 2): ghi chú còn liên kết tới sự kiện đã bị xóa (ví dụ xóa ở máy khác). Ghi chú không mất; có thể gắn lại vào sự kiện khác
/// hoặc giữ làm ghi chú độc lập. Người chỉ xem/bình luận thấy thông báo nhưng không đổi được. Không hiện gì với ghi chú khác.
class EventDeletedCard extends ConsumerWidget {
  const EventDeletedCard({super.key, required this.noteId});
  final String noteId;

  Future<void> _run(BuildContext context, Future<void> Function() action, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final failedText = context.l10n.seriesActionFailed;
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on CalendarException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failedText)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(eventNoteLinkStateProvider(noteId)) != EventNoteLinkState.deleted) return const SizedBox.shrink();
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s3),
      child: Container(
        key: const Key('event-deleted-card'),
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s3),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.warn)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppIcon.sm('trash', color: t.warn),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: Text(context.l10n.seriesDeletedTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3))),
          ]),
          const SizedBox(height: AppTokens.s1),
          Text(context.l10n.seriesDeletedText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          if (canEdit)
            Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
              PillButton(
                key: const Key('deleted-attach'),
                label: context.l10n.seriesAttach,
                kind: BtnKind.tonal,
                leading: 'link',
                expand: false,
                small: true,
                onTap: () async {
                  final picked = await showEventSheet<String>(context, (_) => const _EventPicker());
                  if (picked != null && context.mounted) await _run(context, () => ref.read(attachNoteToEventProvider)(noteId, picked), context.l10n.seriesAttached);
                },
              ),
              PillButton(key: const Key('deleted-keep'), label: context.l10n.seriesKeep, kind: BtnKind.outline, leading: 'note', expand: false, small: true, onTap: () => _run(context, () => ref.read(keepNoteStandaloneProvider)(noteId), context.l10n.seriesKept)),
            ])
          else
            Text(context.l10n.seriesDeletedViewOnly, key: const Key('deleted-view-only'), style: ts(t.ink3, AppTokens.tSm)),
        ]),
      ),
    );
  }
}

/// Các sự kiện chưa có ghi chú (sự kiện lặp: chưa có tờ cả chuỗi) để gắn lại.
class _EventPicker extends ConsumerWidget {
  const _EventPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final events = ref.watch(calendarProvider).asData?.value.events ?? const <CalendarEvent>[];
    final links = ref.watch(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    final labels = ref.watch(calendarLabelsProvider);
    final free = [for (final e in events) if (e.isRecurring ? seriesNoteFor(links, e.id) == null : e.noteId.isEmpty) e];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.s4),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(context.l10n.seriesPickTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
          const SizedBox(height: AppTokens.s3),
          if (free.isEmpty) Text(context.l10n.seriesPickEmpty, key: const Key('picker-empty'), style: ts(t.ink3, AppTokens.tSm)),
          Flexible(
            child: ListView(shrinkWrap: true, children: [
              for (final e in free)
                Semantics(
                  button: true,
                  label: e.title,
                  excludeSemantics: true,
                  child: GestureDetector(
                    key: Key('picker-${e.id}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(e.id),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                          Text(labels.dayLabel(e.allDay ? e.startDate! : e.startUtc!.toLocal()), style: ts(t.ink3, AppTokens.tSm)),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

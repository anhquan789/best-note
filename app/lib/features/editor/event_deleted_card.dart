import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/text_fold.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/meeting/event_note_series.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/event_note_series_providers.dart';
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

/// Các sự kiện chưa có ghi chú (sự kiện lặp: chưa có tờ cả chuỗi) để gắn lại: mọi sự kiện trong máy, gần hôm nay trước, tìm theo tên (Q302).
class _EventPicker extends ConsumerStatefulWidget {
  const _EventPicker();

  @override
  ConsumerState<_EventPicker> createState() => _EventPickerState();
}

class _EventPickerState extends ConsumerState<_EventPicker> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final free = ref.watch(attachCandidatesProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final today = ref.watch(clockProvider)();
    // Mọi từ gõ vào phải có trong tên, không phân biệt dấu và hoa thường.
    final words = foldText(_q.text.trim()).text.split(' ').where((w) => w.isNotEmpty).toList();
    final rows = [for (final c in free ?? const <({CalendarEvent event, DateTime day, String folded})>[]) if (words.every(c.folded.contains)) c];
    String when(DateTime d) => d.year == today.year ? labels.dayLabel(d) : '${labels.dayLabel(d)} · ${d.year}';
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(context.l10n.seriesPickTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
          const SizedBox(height: AppTokens.s3),
          Container(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
            child: Semantics(
              label: context.l10n.seriesPickSearch,
              child: TextField(
                key: const Key('picker-search'),
                controller: _q,
                onChanged: (_) => setState(() {}),
                style: ts(t.ink, AppTokens.tBody),
                decoration: InputDecoration.collapsed(hintText: context.l10n.seriesPickSearch, hintStyle: ts(t.ink3, AppTokens.tBody)),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.s2),
          if (free != null && rows.isEmpty)
            free.isEmpty
                ? Text(context.l10n.seriesPickEmpty, key: const Key('picker-empty'), style: ts(t.ink3, AppTokens.tSm))
                : Text(context.l10n.seriesPickNoMatch, style: ts(t.ink3, AppTokens.tSm)),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: rows.length,
              itemBuilder: (context, i) {
                final e = rows[i].event, d = rows[i].day;
                return Semantics(
                  button: true,
                  label: '${e.title}, ${when(d)}',
                  onTap: () => Navigator.of(context).pop(e.id),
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
                          Text(when(d), style: ts(t.ink3, AppTokens.tSm)),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/late_toast.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/meeting/event_note_series.dart';
import '../../data/meeting/meeting_notes.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/event_note_series_providers.dart';
import '../../data/providers/event_note_source_providers.dart';
import '../../data/providers/event_notes_providers.dart';
import '../../l10n/l10n.dart';

/// SCR-EVN-PREVIOUS (Gói WP-09, lát 2) — ghi chú lần này cạnh ghi chú lần họp trước (hai thẻ chuyển qua lại) và mang việc chưa xong của lần trước sang lần này.
class EventNotePreviousPage extends ConsumerStatefulWidget {
  const EventNotePreviousPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<EventNotePreviousPage> createState() => _EventNotePreviousPageState();
}

class _EventNotePreviousPageState extends ConsumerState<EventNotePreviousPage> {
  bool _showPrev = true;

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}');

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _carry(NoteDocument prev) async {
    final noteId = widget.noteId;
    final args = EditorArgs(noteId: noteId);
    // Giữ phiên soạn thảo sống trong lúc mang việc sang rồi lưu ngay để không mất.
    final hold = ref.listenManual(editorProvider(args), (_, _) {});
    final gone = LateToast(context);
    final failed = context.l10n.seriesCreateFailed;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(editorProvider(args).future);
      final n = container.read(editorProvider(args).notifier).carryOver(prev);
      if (n > 0) {
        await container.read(editorProvider(args).notifier).flush();
        container.invalidate(noteDocumentProvider(noteId));
      }
      if (!mounted) return;
      _toast(n > 0 ? context.l10n.seriesCarried(n) : context.l10n.seriesCarryNothing);
      if (n > 0) setState(() => _showPrev = false);
    } catch (_) {
      mounted ? _toast(failed) : gone.show(failed);
    } finally {
      hold.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final source = ref.watch(eventNoteSourceProvider(widget.noteId));
    final links = ref.watch(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final occ = source?.occurrenceStartUtc;
    final prevId = source == null || occ == null ? null : previousOccurrenceNote(links, source.event.id, occ);
    final cur = ref.watch(noteDocumentProvider(widget.noteId));
    final prev = prevId == null ? null : ref.watch(noteDocumentProvider(prevId));
    final curDoc = cur.asData?.value, prevDoc = prev?.asData?.value;
    final candidates = curDoc == null || prevDoc == null ? const <String>[] : carryOverCandidates(prevDoc, curDoc);

    Widget body;
    if (source == null || occ == null) {
      body = StateBlock(art: AppIcon('compare', size: AppTokens.s10, color: t.ink3), title: context.l10n.seriesPrevNoOccurrence, text: '');
    } else if (prevId == null) {
      body = StateBlock(
        art: AppIcon('note', size: AppTokens.s10, color: t.ink3),
        title: context.l10n.seriesPrevNone,
        text: context.l10n.seriesPrevNoneText,
        actions: [PillButton(key: const Key('prev-open-series'), label: context.l10n.seriesAllSeries, kind: BtnKind.tonal, leading: 'repeat', expand: false, onTap: () => context.push('/notes/edit/${widget.noteId}/series'))],
      );
    } else if (cur.isLoading || prev!.isLoading) {
      body = const SingleChildScrollView(child: NotesSkeleton());
    } else if (prev.hasError && _showPrev) {
      body = StateBlock(
        key: const Key('prev-error'),
        art: ToneArt(icon: offline ? 'cloud_off' : 'alert', tone: offline ? NoteTone.warn : NoteTone.danger),
        title: offline ? context.l10n.seriesPrevOffline : context.l10n.seriesPrevError,
        text: offline ? context.l10n.seriesPrevOfflineText : '',
        actions: [PillButton(label: context.l10n.seriesRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(noteDocumentProvider(prevId)))],
      );
    } else {
      final shown = _showPrev ? prevDoc : curDoc;
      body = shown == null
          ? StateBlock(art: SizedBox.shrink(), title: context.l10n.seriesPrevError, text: '')
          : ListView(
              key: Key(_showPrev ? 'prev-pane' : 'this-pane'),
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
              children: [
                Text(shown.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
                const SizedBox(height: AppTokens.s3),
                if (shown.blocks.every((b) => b.plainText.trim().isEmpty)) Text(context.l10n.seriesPrevEmptyNote, style: ts(t.ink3, AppTokens.tSm)),
                for (final b in shown.blocks) _BlockLine(b),
              ],
            );
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.l10n.seriesPrevTitle, backLabel: context.l10n.seriesPrevBack, onBack: _back),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: context.l10n.seriesPrevOffline)),
          if (prevId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s2),
              child: Row(children: [
                Expanded(child: _Tab(key: const Key('tab-prev'), label: context.l10n.seriesTabPrev, on: _showPrev, onTap: () => setState(() => _showPrev = true))),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: _Tab(key: const Key('tab-this'), label: context.l10n.seriesTabThis, on: !_showPrev, onTap: () => setState(() => _showPrev = false))),
              ]),
            ),
          Expanded(child: body),
          if (prevDoc != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s4),
              child: !canEdit
                  ? Text(context.l10n.seriesViewOnly, key: const Key('carry-view-only'), style: ts(t.ink3, AppTokens.tSm))
                  : PillButton(
                      key: const Key('carry-over'),
                      label: candidates.isEmpty ? context.l10n.seriesCarryNothing : context.l10n.seriesCarry(candidates.length),
                      kind: BtnKind.primary,
                      leading: 'checklist',
                      onTap: candidates.isEmpty ? null : () => _carry(prevDoc),
                    ),
            ),
        ]),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.on, required this.onTap});
  final String label;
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
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: on ? t.surface2 : t.bg, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: on ? t.accent : t.line, width: on ? AppTokens.strokeStrong : AppTokens.stroke)),
          child: Text(label, style: ts(on ? t.warn : t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _BlockLine extends StatelessWidget {
  const _BlockLine(this.block);
  final DocBlock block;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = block.plainText;
    if (text.trim().isEmpty) return const SizedBox.shrink();
    final isTask = block.kind == DocBlockKind.task;
    final isHeading = block.kind == DocBlockKind.heading;
    return Padding(
      padding: EdgeInsets.only(top: isHeading ? AppTokens.s3 : AppTokens.s1, bottom: AppTokens.s1),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (isTask) ...[Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: AppIcon.sm(block.done ? 'check' : 'checklist', color: block.done ? t.success : t.ink3)), const SizedBox(width: AppTokens.s2)],
        Expanded(child: Text(text, style: ts(block.done ? t.ink3 : t.ink, isHeading ? AppTokens.tH : AppTokens.tBody, w: isHeading ? FontWeight.w700 : FontWeight.w400, h: 1.45))),
      ]),
    );
  }
}

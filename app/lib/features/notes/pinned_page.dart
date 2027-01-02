import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/note_time_text.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note.dart';
import '../../data/providers/recent_notes_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/repositories/note_actions_repository.dart';
import '../../data/repositories/notes_repository.dart';
import '../../l10n/l10n.dart';
import 'notes_l10n.dart';

/// SCR-NOTE-PINNED (Gói WP-01) — Ghim và Gần đây: dải ghim (tối đa 5, riêng của bạn), dải mở gần đây, tất cả ghi chú.
/// Trạng thái: default, empty (chưa có ghi chú), loading, error. Ghim dùng được ở mọi vai trò.
class PinnedPage extends ConsumerWidget {
  const PinnedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final notes = ref.watch(notesProvider);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _Bar(onBack: () => context.canPop() ? context.pop() : context.go('/notes')),
          Expanded(
            child: notes.when(
              skipLoadingOnRefresh: false,
              loading: () => const SingleChildScrollView(child: NotesSkeleton()),
              error: (e, _) => StateBlock(
                art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
                title: context.l10n.pinnedErrorTitle,
                text: e is NotesLoadException ? context.l10n.errMsg(e.message) : '',
                actions: [PillButton(label: context.l10n.pinnedRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(notesProvider))],
              ),
              data: (snap) => snap.notes.isEmpty
                  ? StateBlock(
                      art: const ToneArt(icon: 'clock', tone: NoteTone.neutral),
                      title: context.l10n.pinnedEmptyTitle,
                      text: context.l10n.pinnedEmptyText,
                      actions: [PillButton(label: context.l10n.pinnedEmptyAction, expand: false, onTap: () => context.canPop() ? context.pop() : context.go('/notes'))],
                    )
                  : _Body(notes: snap.notes),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
      child: Row(children: [
        Semantics(
          button: true,
          label: context.l10n.pinnedBack,
          excludeSemantics: true, onTap: onBack,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
          ),
        ),
        Expanded(child: Semantics(header: true, child: Text(context.l10n.pinnedTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
      ]),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.notes});
  final List<NoteItem> notes;

  Future<void> _toggle(BuildContext context, WidgetRef ref, NoteItem n) async {
    final repo = ref.read(noteActionsRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    void toast(String m, {SnackBarAction? action}) => showAppSnackBar(messenger..hideCurrentSnackBar(), m, action: action);
    final l10n = context.l10n;
    Future<void> apply(bool pin) async {
      await (pin ? repo.pin(n.id) : repo.unpin(n.id));
      container.invalidate(notesProvider);
    }

    String failure(Object e) => e is NoteActionException && e.error == NoteActionError.pinLimit ? l10n.noteActToastPinLimit : l10n.noteActToastFailed;

    final pin = !n.pinned;
    try {
      await apply(pin);
      toast(pin ? l10n.pinnedToastPinned : l10n.noteActToastUnpinned, action: SnackBarAction(label: l10n.noteActUndo, onPressed: () async {
        try {
          await apply(!pin);
        } catch (e) {
          toast(failure(e));
        }
      }));
    } catch (e) {
      toast(failure(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final pins = notes.where((n) => n.pinned).toList();
    final byId = {for (final n in notes) n.id: n};
    final recent = [for (final id in ref.watch(recentNotesProvider)) ?byId[id]].take(5).toList();
    final full = pins.length >= NoteActionsRepository.maxPinned;
    void open(NoteItem n) => context.push('/notes/edit/${n.id}');
    Widget head(String icon, Color c, String title, {String? cap, bool warn = false}) => Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s2),
          child: Row(children: [
            AppIcon.sm(icon, color: c),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w700)))),
            if (cap != null) Text(cap, style: ts(warn ? t.warn : t.ink3, AppTokens.tXs, w: FontWeight.w700)),
          ]),
        );
    Widget rail(List<NoteItem> list, {required String keyPrefix}) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final n in list) ...[
                _Card(key: Key('$keyPrefix-${n.id}'), note: n, onToggle: () => _toggle(context, ref, n), onOpen: () => open(n)),
                const SizedBox(width: AppTokens.s3),
              ],
            ]),
          ),
        );
    return ListView(padding: EdgeInsets.zero, children: [
      head('pin', t.accent, context.l10n.pinnedPinned, cap: '${pins.length}/${NoteActionsRepository.maxPinned}', warn: full),
      if (pins.isEmpty) Padding(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3), child: Text(context.l10n.pinnedNonePinned, style: ts(t.ink3, AppTokens.tSm))) else rail(pins, keyPrefix: 'pin'),
      if (recent.isNotEmpty) ...[
        head('clock', t.ink3, context.l10n.pinnedRecent),
        rail(recent, keyPrefix: 'rec'),
      ],
      if (pins.isNotEmpty || recent.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: Text(context.l10n.pinnedHint, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
      head('notes', t.ink3, context.l10n.pinnedAll),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg)),
        child: Column(children: [
          for (var i = 0; i < notes.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            _AllRow(note: notes[i], onTap: () => open(notes[i])),
          ],
        ]),
      ),
      const SizedBox(height: AppTokens.s8),
    ]);
  }
}

class _Card extends StatelessWidget {
  const _Card({super.key, required this.note, required this.onToggle, required this.onOpen});
  final NoteItem note;
  final VoidCallback onToggle, onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: AppTokens.d176,
      constraints: const BoxConstraints(minHeight: 112),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.s3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: AppTokens.s8, height: AppTokens.s1, decoration: BoxDecoration(color: t.eventColors[note.colorIndex % t.eventColors.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
            const SizedBox(height: AppTokens.s2),
            Semantics(
              button: true,
              label: context.l10n.pinnedOpenLabel(note.title),
              excludeSemantics: true, onTap: onOpen,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onOpen,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(padding: const EdgeInsets.only(right: AppTokens.s8), child: Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700, h: 1.35))),
                ),
              ),
            ),
            const Spacer(),
            NoteTimeLabel(note: note, builder: (context, label) => Text(label, style: ts(t.ink3, AppTokens.tXs))),
          ]),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            toggled: note.pinned,
            label: context.l10n.pinLabel(note.pinned, note.title),
            excludeSemantics: true, onTap: onToggle,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: SizedBox(width: AppTokens.touch - AppTokens.s1, height: AppTokens.touch - AppTokens.s1, child: Center(child: AppIcon.sm('pin', color: note.pinned ? t.accent : t.ink3))),
            ),
          ),
        ),
      ]),
    );
  }
}

class _AllRow extends StatelessWidget {
  const _AllRow({required this.note, required this.onTap});
  final NoteItem note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: note.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: AppTokens.s1, decoration: BoxDecoration(color: t.eventColors[note.colorIndex % t.eventColors.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600, h: 1.4)),
                  Text(note.preview, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                ]),
              ),
              if (note.pinned) ...[const SizedBox(width: AppTokens.s2), Center(child: AppIcon.sm('pin', color: t.accent))],
            ]),
          ),
        ),
      ),
    );
  }
}

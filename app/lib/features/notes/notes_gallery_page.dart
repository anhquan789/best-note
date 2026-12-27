import '../../core/state/today.dart';
import '../../core/widgets/note_time_text.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note.dart';
import '../../data/notes/note_views.dart';
import '../../data/providers/note_views_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/repositories/notes_repository.dart';
import '../../l10n/l10n.dart';
import 'notes_l10n.dart';

/// SCR-NOTE-GALLERY (Gói WP-05) — chế độ thư viện: ghi chú dạng thẻ, gom theo thời gian sửa (hoặc một danh sách khi sắp theo tên).
/// Ghi chú khóa ẩn xem trước chỉ hiện tiêu đề và "Ghi chú đã khóa". TODO(chờ chủ dự án): "Ngày tạo" khi dữ liệu có ngày tạo; ảnh bìa khi có ảnh đính kèm.
class NotesGalleryPage extends ConsumerWidget {
  const NotesGalleryPage({super.key});

  Future<void> _sort(BuildContext context, WidgetRef ref) async {
    await showEventSheet<void>(context, (ctx) {
      final t = ctx.tokens;
      final cur = ref.read(gallerySortProvider);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.noteViewsSortLabel, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s2),
            for (final s in GallerySort.values)
              InkWell(
                key: Key('gallery-sort-${s.name}'),
                onTap: () {
                  ref.read(gallerySortProvider.notifier).set(s);
                  Navigator.of(ctx).pop();
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                  alignment: Alignment.centerLeft,
                  child: Row(children: [
                    Expanded(child: Text(context.l10n.gallerySortName(s), style: ts(t.ink, AppTokens.tBody, w: s == cur ? FontWeight.w800 : FontWeight.w600))),
                    if (s == cur) AppIcon('check', color: t.primary),
                  ]),
                ),
              ),
          ]),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final notes = ref.watch(notesProvider);
    final sort = ref.watch(gallerySortProvider);
    final tz = ref.watch(viewerTzProvider);
    final now = watchToday(ref).toUtc();
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: AppTokens.touchLg,
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.noteViewsBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.l10n.noteViewsGalleryTitle, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800)))),
              Semantics(
                button: true,
                label: context.l10n.noteViewsSortLabel,
                child: GestureDetector(
                  key: const Key('gallery-sort'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _sort(context, ref),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('filter', color: t.ink))),
                ),
              ),
            ]),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
            child: Row(children: [
              _Seg(keyName: 'gallery-view-list', icon: 'list', label: context.l10n.noteViewsListView, on: false, onTap: () => context.canPop() ? context.pop() : context.go('/notes')),
              SizedBox(width: AppTokens.s1),
              _Seg(keyName: 'gallery-view-gallery', icon: 'grid', label: context.l10n.noteViewsGalleryView, on: true),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(context.l10n.gallerySortedBy(sort), style: ts(t.ink3, AppTokens.tXs))),
            ]),
          ),
          Expanded(
            child: notes.when(
              skipLoadingOnRefresh: false,
              loading: () => const SingleChildScrollView(child: NotesSkeleton()),
              error: (e, _) => KeyedSubtree(
                key: const Key('gallery-error'),
                child: StateBlock(
                  art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
                  title: context.l10n.noteViewsErrorTitle,
                  text: e is NotesLoadException ? context.l10n.errMsg(e.message) : '',
                  actions: [PillButton(label: context.l10n.noteViewsRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(notesProvider))],
                ),
              ),
              data: (snap) {
                if (snap.notes.isEmpty) {
                  return KeyedSubtree(key: Key('gallery-empty'), child: StateBlock(art: ToneArt(icon: 'image', tone: NoteTone.neutral), title: context.l10n.noteViewsEmptyTitle, text: context.l10n.noteViewsEmptyText));
                }
                final groups = galleryGroups(snap.notes, sort: sort, nowUtc: now, tz: tz);
                return ListView(padding: const EdgeInsets.only(bottom: AppTokens.s8), children: [
                  for (final g in groups) ...[
                    if (g.key != GalleryGroupKey.all) Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s2), child: Semantics(header: true, child: Text(context.l10n.galleryGroupName(g.key), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)))),
                    _Grid(notes: g.notes),
                  ],
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class _Seg extends StatelessWidget {
  const _Seg({required this.keyName, required this.icon, required this.label, required this.on, this.onTap});
  final String keyName, icon, label;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key(keyName),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: AppTokens.touch,
          height: AppTokens.touch,
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
          child: Center(child: AppIcon.sm(icon, color: on ? t.primary : t.ink3)),
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.notes});
  final List<NoteItem> notes;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        const gap = AppTokens.s3;
        final cols = (c.maxWidth ~/ 170).clamp(2, 6);
        final w = (c.maxWidth - AppTokens.s4 * 2 - gap * (cols - 1)) / cols;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          child: Wrap(spacing: gap, runSpacing: gap, children: [for (final n in notes) SizedBox(width: w, child: _Card(note: n))]),
        );
      });
}

class _Card extends StatelessWidget {
  const _Card({required this.note});
  final NoteItem note;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final hidden = cardHidesContent(note);
    return Semantics(
      button: true,
      label: note.pinned ? context.l10n.noteViewsPinned(note.title) : note.title,
      child: GestureDetector(
        key: Key('gallery-card-${note.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/notes/edit/${note.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 160),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: AppTokens.d84,
              padding: const EdgeInsets.all(AppTokens.s3),
              color: t.surface2,
              child: hidden
                  ? Row(children: [AppIcon.sm('lock', color: t.ink3), const SizedBox(width: AppTokens.s2), Expanded(child: Text(context.l10n.noteViewsLocked, style: ts(t.ink3, AppTokens.tXs, h: 1.4)))])
                  : Text(note.preview, maxLines: 4, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.s3),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700, h: 1.3)),
                const SizedBox(height: AppTokens.s1),
                Row(children: [
                  if (note.pinned) Padding(key: Key('gallery-pin-${note.id}'), padding: const EdgeInsets.only(right: AppTokens.s1), child: AppIcon.sm('pin', color: t.accent)),
                  Expanded(child: NoteTimeLabel(note: note, builder: (context, label) => Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs)))),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

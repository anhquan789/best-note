import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/note_collapse.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/note_view_providers.dart';
import 'note_view_strings.dart';
import '../../l10n/l10n.dart';
import 'note_gone.dart';

/// SCR-NOTE-COLLAPSE (Gói WP-03, lát 2) — Gập/mở từng mục theo tiêu đề, "Mở tất cả" / "Gập tất cả".
/// Trạng thái gập nhớ riêng trên máy (theo ghi chú), không ảnh hưởng người khác. Mọi vai trò dùng được.
/// Mô hình tiêu đề hiện chỉ có một cấp nên các mục ngang hàng (chưa lồng theo cấp H2/H3 như prototype).
/// Trạng thái: default (mở/gập), chưa có mục nào, đang tải, lỗi.
class NoteCollapsePage extends ConsumerWidget {
  const NoteCollapsePage({super.key, required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final async = ref.watch(noteViewDocProvider(noteId));
    final collapsed = ref.watch(collapsedSectionsProvider(noteId));
    final notifier = ref.read(collapsedSectionsProvider(noteId).notifier);
    final doc = async.asData?.value;
    final model = doc == null ? null : collapseModelOf([for (final b in doc.blocks) CollapseBlock(b.id, b.text, isHeading: b.isHeadingLike)]);
    if (model != null) WidgetsBinding.instance.addPostFrameCallback((_) => notifier.prune(model));
    final byId = {for (final b in doc?.blocks ?? const <DocBlock>[]) b.id: b};

    Widget text(String id, {EdgeInsets pad = EdgeInsets.zero}) {
      final b = byId[id]!;
      return Padding(
        padding: pad.copyWith(bottom: AppTokens.s2),
        child: Text(b.plainText, style: ts(b.done && b.kind == DocBlockKind.task ? t.ink3 : t.ink2, AppTokens.tBody, h: 1.7).copyWith(decoration: b.kind == DocBlockKind.task && b.done ? TextDecoration.lineThrough : null)),
      );
    }

    final Widget body = async.when(
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.edView.loadError,
        text: noteGone(e) ? context.l10n.noteStyleNotFoundText : '',
        actions: [PillButton(label: context.edView.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(noteViewDocProvider(noteId)))],
      ),
      data: (_) {
        final m = model!;
        if (m.sections.isEmpty) {
          return StateBlock(art: AppIcon('list', size: AppTokens.s10, color: t.ink3), title: context.edView.noSectionsTitle, text: context.edView.noSectionsText);
        }
        return ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s8), children: [
          Row(children: [
            Expanded(child: PillButton(key: const Key('collapse-expand-all'), label: context.edView.expandAll, kind: BtnKind.tonal, leading: 'chevron_d', onTap: notifier.expandEverything)),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: PillButton(key: const Key('collapse-collapse-all'), label: context.edView.collapseAll, kind: BtnKind.tonal, leading: 'chevron_r', onTap: () => notifier.collapseEverything(m))),
          ]),
          const SizedBox(height: AppTokens.s3),
          Container(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s4),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: t.line), boxShadow: t.elev1),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final id in m.preface) text(id),
              for (final s in m.sections) _Section(section: s, open: !collapsed.contains(s.headingId), hidden: hiddenCount(s, collapsed), onToggle: () => notifier.toggle(s.headingId), children: [for (final id in s.bodyIds) text(id, pad: const EdgeInsets.only(left: AppTokens.s2))]),
            ]),
          ),
          const SizedBox(height: AppTokens.s4),
          Text(context.edView.collapseNote, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
        ]);
      },
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.edView.back,
                excludeSemantics: true, onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Semantics(header: true, child: Text(context.edView.collapseTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800)))),
            ]),
          ),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.section, required this.open, required this.hidden, required this.onToggle, required this.children});
  final CollapseSection section;
  final bool open;
  final int hidden;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        button: true,
        expanded: open,
        label: context.edView.sectionLabel(section.title, open),
        excludeSemantics: true, onTap: onToggle,
        child: GestureDetector(
          key: Key('section-${section.headingId}'),
          behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTokens.touch),
            child: Row(children: [
              SizedBox(
                width: AppTokens.touchMin,
                height: AppTokens.touchMin,
                child: Center(child: AnimatedRotation(turns: open ? 0 : -.25, duration: context.motion.base, curve: AppMotion.standard, child: AppIcon('chevron_d', color: t.ink3))),
              ),
              Expanded(child: Text(section.title, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800))),
              if (!open)
                Container(
                  key: Key('hidden-${section.headingId}'),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                  decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Text(context.edView.hidden(hidden), style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                ),
            ]),
          ),
        ),
      ),
      if (open) ...children,
    ]);
  }
}

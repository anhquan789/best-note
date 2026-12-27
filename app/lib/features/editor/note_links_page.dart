import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/late_toast.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/note_links.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/providers/editor_providers.dart';
import '../../data/providers/note_link_providers.dart';
import 'note_links_strings.dart';

/// SCR-NOTE-BACKLINK (Gói WP-04, lát 2) — liên kết giữa ghi chú: các liên kết `[[Tên ghi chú]]` trong ghi chú này (liên kết tới ghi chú đã xóa/đổi tên
/// hiện "không còn", không mở được) và mục "Được nhắc ở" liệt kê ghi chú nhắc tới ghi chú này kèm đoạn trích tô sáng. Thêm liên kết bằng cách chọn ghi chú (chèn `[[…]]` vào cuối).
/// Người xem/bình luận đọc được nhưng không thêm được. TODO(chờ chủ dự án): chip liên kết ngay trong thân văn bản (hiện hiển thị dạng chữ `[[…]]`).
/// Trạng thái: default, rỗng từng mục, đang tải, lỗi.
class NoteLinksPage extends ConsumerStatefulWidget {
  const NoteLinksPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteLinksPage> createState() => _NoteLinksPageState();
}

class _NoteLinksPageState extends ConsumerState<NoteLinksPage> {
  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}');

  Future<void> _add(NoteLinkIndex index) async {
    final choices = [for (final t in index.targets) if (t.id != widget.noteId && t.title.trim().isNotEmpty) t];
    final picked = await showEventSheet<LinkTarget>(context, (_) => _Picker(choices: choices));
    if (picked == null || !mounted) return;
    // Giữ phiên soạn thảo sống trong lúc thêm (màn soạn thảo có thể không còn mở phía dưới) rồi lưu ngay để không mất liên kết.
    final args = EditorArgs(noteId: widget.noteId);
    final hold = ref.listenManual(editorProvider(args), (_, _) {});
    final gone = LateToast(context);
    final failed = context.edLinks.addFailed;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(editorProvider(args).future);
      final id = container.read(editorProvider(args).notifier).appendLink(picked.title);
      if (id != null) await container.read(editorProvider(args).notifier).flush();
      if (mounted) _toast(id == null ? context.edLinks.addFailed : context.edLinks.added);
    } catch (_) {
      mounted ? _toast(failed) : gone.show(failed);
    } finally {
      hold.close();
    }
    container.invalidate(noteLinkIndexProvider);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(noteLinkIndexProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final Widget body = async.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.edLinks.loadError,
        text: '',
        actions: [PillButton(label: context.edLinks.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(noteLinkIndexProvider))],
      ),
      data: (index) => _Body(noteId: widget.noteId, index: index, canEdit: canEdit, onAdd: () => _add(index), onOpen: (id) => context.push('/notes/edit/$id')),
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.edLinks.title, backLabel: context.edLinks.back, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.noteId, required this.index, required this.canEdit, required this.onAdd, required this.onOpen});
  final String noteId;
  final NoteLinkIndex index;
  final bool canEdit;
  final VoidCallback onAdd;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final out = index.linksIn(noteId);
    final back = index.backlinksTo(noteId);
    Widget section(String text, {Key? key}) => Padding(
          padding: const EdgeInsets.only(top: AppTokens.s5, bottom: AppTokens.s2),
          child: Semantics(header: true, child: Text(text, key: key, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
      children: [
        Text(index.titleOf(noteId) ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25)),
        if (!canEdit) ...[const SizedBox(height: AppTokens.s3), NoteBox(icon: 'lock', text: context.edLinks.viewOnly)],
        section(context.edLinks.outTitle),
        if (out.isEmpty) Text(context.edLinks.outEmpty, key: const Key('lk-out-empty'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
        for (var i = 0; i < out.length; i++)
          out[i].noteId == null
              ? _GoneRow(key: Key('lk-gone-$i'), title: out[i].title)
              : _LinkRow(key: Key('lk-out-${out[i].noteId}'), icon: 'note', title: out[i].title, onTap: () => onOpen(out[i].noteId!)),
        if (canEdit) ...[const SizedBox(height: AppTokens.s3), PillButton(key: const Key('lk-add'), label: context.edLinks.add, kind: BtnKind.tonal, leading: 'plus', onTap: onAdd)],
        section(context.edLinks.backTitle(back.length), key: const Key('lk-back-title')),
        if (back.isEmpty) Text(context.edLinks.backEmpty, key: const Key('lk-back-empty'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
        for (final b in back) _BackRow(key: Key('lk-back-${b.noteId}'), link: b, onTap: () => onOpen(b.noteId)),
        const SizedBox(height: AppTokens.s4),
        Text(context.edLinks.hint, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({super.key, required this.icon, required this.title, required this.onTap});
  final String icon, title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.edLinks.open(title),
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Row(children: [
            AppIcon.sm(icon, color: t.primary),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700))),
            AppIcon.sm('chevron_r', color: t.ink3),
          ]),
        ),
      ),
    );
  }
}

class _GoneRow extends StatelessWidget {
  const _GoneRow({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: context.edLinks.goneLabel(title),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        child: Row(children: [
          AppIcon.sm('alert', color: t.ink3),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tBody, w: FontWeight.w600).copyWith(decoration: TextDecoration.lineThrough)),
              Text(context.edLinks.gone, style: ts(t.ink3, AppTokens.tXs)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _BackRow extends StatelessWidget {
  const _BackRow({super.key, required this.link, required this.onTap});
  final Backlink link;
  final VoidCallback onTap;

  List<InlineSpan> _spans(BuildContext context) {
    final t = context.tokens;
    final base = ts(t.ink2, AppTokens.tSm, h: 1.45);
    final mark = base.copyWith(backgroundColor: t.accentSoft, color: t.ink);
    final s = link.snippet;
    final out = <InlineSpan>[];
    var at = 0;
    for (final (a, b) in link.ranges) {
      if (a > at) out.add(TextSpan(text: s.substring(at, a), style: base));
      out.add(TextSpan(text: s.substring(a, b), style: mark));
      at = b;
    }
    if (at < s.length) out.add(TextSpan(text: s.substring(at), style: base));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.edLinks.backLabel(link.title, link.snippet),
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppTokens.s2),
          padding: const EdgeInsets.all(AppTokens.s3),
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(link.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s1),
            Text.rich(TextSpan(children: _spans(context)), maxLines: 3, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({required this.choices});
  final List<LinkTarget> choices;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SheetFrame(
      title: context.edLinks.pickTitle,
      body: choices.isEmpty
          ? Text(context.edLinks.pickEmpty, style: ts(t.ink3, AppTokens.tSm, h: 1.45))
          : Column(children: [
              for (final c in choices)
                Semantics(
                  button: true,
                  label: c.title,
                  excludeSemantics: true, onTap: () => Navigator.of(context).pop(c),
                  child: GestureDetector(
                    key: Key('lk-pick-${c.id}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(c),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppTokens.touch),
                      child: Row(children: [
                        AppIcon('note', color: t.ink2),
                        const SizedBox(width: AppTokens.s3),
                        Expanded(child: Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                      ]),
                    ),
                  ),
                ),
            ]),
      actions: SheetActions(prefix: 'lk-pick', canEdit: false, onDone: () {}),
    );
  }
}

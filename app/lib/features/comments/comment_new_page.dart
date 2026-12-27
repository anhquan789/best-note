import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/comments/comments.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/comments_providers.dart';
import '../../data/providers/event_note_series_providers.dart' show noteDocumentProvider;
import '../../data/repositories/comments_repository.dart';
import 'comments_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/collab_l10n.dart';

/// SCR-CMT-NEW (Gói WP-07, lát 1) — bình luận mới vào một đoạn: chọn/đổi đoạn, viết nội dung (≤ 2000 ký tự), gửi. Ngoại tuyến vẫn gửi được (giữ trên máy).
/// Chỉ người bình luận trở lên; người xem thấy giải thích, không có ô nhập.
class CommentNewPage extends ConsumerStatefulWidget {
  const CommentNewPage({super.key, required this.noteId, this.blockId});
  final String noteId;
  final String? blockId;

  @override
  ConsumerState<CommentNewPage> createState() => _CommentNewPageState();
}

class _CommentNewPageState extends ConsumerState<CommentNewPage> {
  final _c = TextEditingController();
  String? _blockId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}/comments');

  Future<void> _send(DocBlock block) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final gone = LateToast(context);
    try {
      final t = await ref.read(commentThreadsProvider(widget.noteId).notifier).addThread(block, _c.text);
      if (mounted) context.pushReplacement('/notes/edit/${widget.noteId}/comments/${t.id}');
    } on CommentException catch (e) {
      final text = switch (e.error) {
        CommentError.invalid => gone.l10n.commentsInvalid,
        CommentError.forbidden => gone.l10n.commentsForbidden,
        _ => gone.l10n.commentsFailed,
      };
      if (!mounted) return gone.show(text);
      setState(() {
        _busy = false;
        _error = text;
      });
    }
  }

  Future<void> _pick(List<DocBlock> blocks, {String? current}) async {
    final b = await pickBlock(context, blocks, current: current);
    if (b != null && mounted) setState(() => _blockId = b.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final doc = ref.watch(noteDocumentProvider(widget.noteId));
    ref.watch(commentThreadsProvider(widget.noteId)); // giữ sống và tải sẵn để thêm luồng không bị ghi đè
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    Widget body;
    if (doc.isLoading && !doc.hasValue) {
      body = const SingleChildScrollView(child: NotesSkeleton());
    } else if (doc.hasError) {
      body = StateBlock(art: AppIcon('alert', size: AppTokens.s10, color: t.danger), title: context.l10n.commentsLoadError, text: context.l10n.commentsLoadErrorText, actions: [PillButton(label: context.l10n.commentsRetry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(noteDocumentProvider(widget.noteId)))]);
    } else if (!canAddComment(role)) {
      body = ListView(padding: const EdgeInsets.all(AppTokens.s4), children: [NoteBox(key: Key('cmt-new-forbidden'), icon: 'lock', text: context.l10n.commentsViewerHint)]);
    } else {
      final blocks = doc.value!.blocks;
      final id = _blockId ?? widget.blockId;
      final block = blocks.where((b) => b.id == id).firstOrNull;
      final len = _c.text.runes.length;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
        children: [BusyLock(busy: _busy, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (block != null) ...[
            QuoteCard(text: quoteOf(block)),
            const SizedBox(height: AppTokens.s2),
            Align(alignment: Alignment.centerLeft, child: PillButton(key: const Key('cmt-change-block'), label: context.l10n.commentsChangeBlock, kind: BtnKind.outline, leading: 'link', small: true, height: AppTokens.touchMin, expand: false, onTap: _busy ? null : () => _pick(blocks, current: block.id))),
          ] else
            PillButton(key: const Key('cmt-choose-block'), label: context.l10n.commentsPickBlock, kind: BtnKind.tonal, leading: 'note', onTap: _busy ? null : () => _pick(blocks)),
          const SizedBox(height: AppTokens.s3),
          CommentField(fieldKey: const Key('cmt-new-field'), controller: _c, hint: context.l10n.commentsBodyHint, readOnly: _busy, onChanged: (_) => setState(() {})),
          Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Align(alignment: Alignment.centerRight, child: Text(commentsCounter(len > commentBodyMax ? commentBodyMax : len, commentBodyMax), key: const Key('cmt-new-counter'), style: ts(t.ink3, AppTokens.tXs)))),
          if (_error != null) ...[const SizedBox(height: AppTokens.s2), NoteBox(key: const Key('cmt-new-error'), icon: 'alert', tone: NoteTone.warn, text: _error!)],
          const SizedBox(height: AppTokens.s3),
          PillButton(key: const Key('cmt-send'), label: _busy ? context.l10n.commentsSending : context.l10n.commentsSend, leading: 'check', onTap: _busy || block == null || normalizeCommentBody(_c.text) == null ? null : () => _send(block)),
        ]))],
      );
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.l10n.commentsNewTitle, backLabel: context.l10n.commentsBackToList, onBack: _back),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: context.l10n.commentsOffline)),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

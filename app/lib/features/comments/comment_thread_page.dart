import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import '../../l10n/note_text_l10n.dart';
import '../../core/state/today.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/comments/comments.dart';
import '../../data/providers/comments_providers.dart';
import '../../data/providers/event_note_series_providers.dart' show noteDocumentProvider;
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_peers.dart' show authorDirectoryProvider;
import '../../data/repositories/comments_repository.dart';
import 'comments_widgets.dart';
import '../../l10n/l10n.dart';

/// SCR-CMT-THREAD (Gói WP-07, lát 1) — một luồng: đoạn được bình luận, các bình luận theo thời gian, trả lời, đánh dấu đã xử lý/mở lại, sửa/xóa bình luận của mình.
/// Luồng mồ côi (đoạn đã xóa) vẫn đọc, trả lời, xử lý và gắn lại được. Người xem chỉ đọc.
class CommentThreadPage extends ConsumerStatefulWidget {
  const CommentThreadPage({super.key, required this.noteId, required this.threadId});
  final String noteId, threadId;

  @override
  ConsumerState<CommentThreadPage> createState() => _CommentThreadPageState();
}

class _CommentThreadPageState extends ConsumerState<CommentThreadPage> {
  final _reply = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}/comments');

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(Future<Object?> Function() action, {VoidCallback? ok}) async {
    final gone = LateToast(context);
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) ok?.call(); // rời trang rồi mới xong: ô nhập đã hủy, không đụng nữa
    } on CommentException catch (e) {
      final text = e.error == CommentError.forbidden ? gone.l10n.commentsForbidden : (e.error == CommentError.invalid ? gone.l10n.commentsInvalid : gone.l10n.commentsFailed);
      mounted ? _toast(text) : gone.show(text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  CommentThreadsNotifier get _n => ref.read(commentThreadsProvider(widget.noteId).notifier);

  Future<void> _edit(CommentThread th, Comment c) async {
    final text = await showEventSheet<String>(context, (_) => _EditSheet(initial: c.body));
    if (text != null && mounted) await _run(() => _n.edit(th.id, c.id, text));
  }

  Future<void> _delete(CommentThread th, Comment c) async {
    final yes = await showEventSheet<bool>(
      context,
      (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.commentsDeleteTitle, style: ts(ctx.tokens.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.commentsDeleteText, style: ts(ctx.tokens.ink2, AppTokens.tSm, h: 1.45)),
            const SizedBox(height: AppTokens.s3),
            Row(children: [
              Expanded(child: KeyedSubtree(key: const Key('cmt-delete-cancel'), child: PillButton(label: context.l10n.commentsCancel, kind: BtnKind.text, onTap: () => Navigator.of(ctx).pop(false)))),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: KeyedSubtree(key: const Key('cmt-delete-confirm'), child: PillButton(label: context.l10n.commentsDelete, kind: BtnKind.dangerSoft, onTap: () => Navigator.of(ctx).pop(true)))),
            ]),
          ]),
        ),
      ),
    );
    if (yes == true && mounted) await _run(() => _n.remove(th.id, c.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final threads = ref.watch(commentThreadsProvider(widget.noteId));
    ref.watch(commentsLiveProvider(widget.noteId)); // lời của người khác tự hiện khi màn đang mở
    final doc = ref.watch(noteDocumentProvider(widget.noteId));
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final dir = ref.watch(authorDirectoryProvider), members = dir.members;
    final me = ref.watch(meIdProvider), tz = ref.watch(viewerTzProvider), now = watchToday(ref);
    final th = threads.asData?.value.where((x) => x.id == widget.threadId).firstOrNull;
    final blocks = doc.asData?.value.blocks;
    final resolver = th == null ? '' : authorName(context.l10n, members, th.resolvedBy ?? '', me, sure: dir.sure);

    Widget body;
    if ((threads.isLoading && !threads.hasValue) || (doc.isLoading && !doc.hasValue)) {
      body = const SingleChildScrollView(child: NotesSkeleton());
    } else if (threads.hasError || doc.hasError) {
      body = StateBlock(art: AppIcon('alert', size: AppTokens.s10, color: t.danger), title: context.l10n.commentsLoadError, text: context.l10n.commentsLoadErrorText, actions: [PillButton(label: context.l10n.commentsRetry, kind: BtnKind.tonal, expand: false, onTap: () {
        ref.invalidate(commentThreadsProvider(widget.noteId));
        ref.invalidate(noteDocumentProvider(widget.noteId));
      })]);
    } else if (th == null || blocks == null) {
      body = StateBlock(key: const Key('cmt-thread-missing'), art: AppIcon('note', size: AppTokens.s10, color: t.ink3), title: context.l10n.commentsThreadNotFound, text: context.l10n.commentsThreadNotFoundText, actions: [PillButton(label: context.l10n.commentsBackToList, kind: BtnKind.tonal, expand: false, onTap: _back)]);
    } else {
      final orphan = anchorOf(th, blocks) == AnchorState.orphan;
      final block = blocks.where((b) => b.id == th.blockId).firstOrNull;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s4),
        children: [
          if (orphan) ...[
            NoteBox(key: Key('cmt-orphan-banner'), icon: 'trash', tone: NoteTone.warn, text: context.l10n.commentsOrphanBanner),
            const SizedBox(height: AppTokens.s2),
          ],
          QuoteCard(text: block == null ? th.quote : quoteOf(block), orphan: orphan),
          if (orphan && canAddComment(role)) ...[
            const SizedBox(height: AppTokens.s2),
            Align(alignment: Alignment.centerLeft, child: PillButton(key: const Key('cmt-attach'), label: context.l10n.commentsAttach, kind: BtnKind.tonal, leading: 'link', small: true, height: AppTokens.touchMin, expand: false, onTap: _busy ? null : () async {
              final b = await pickBlock(context, blocks);
              if (b != null && mounted) await _run(() => _n.moveTo(th.id, b));
            })),
          ],
          const SizedBox(height: AppTokens.s3),
          for (final c in th.comments) _Message(key: Key('cmt-msg-${c.id}'), comment: c, author: authorName(context.l10n, members, c.authorId, me, sure: dir.sure), when: context.l10n.noteTimeText(commentWhen(c.createdAt, now, tz)), canEdit: canEditComment(role, c, me), onEdit: () => _edit(th, c), onDelete: () => _delete(th, c)),
          if (th.resolved) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Row(children: [AppIcon.sm('check', color: t.success), const SizedBox(width: AppTokens.s2), Expanded(child: Text(resolver.isEmpty ? context.l10n.commentsResolvedBadge : context.l10n.commentsResolvedBy(resolver), key: const Key('cmt-resolved-by'), style: ts(t.success, AppTokens.tSm, w: FontWeight.w700)))])),
          if (canResolveThread(role)) ...[
            const SizedBox(height: AppTokens.s3),
            Align(alignment: Alignment.centerLeft, child: PillButton(key: const Key('cmt-resolve'), label: th.resolved ? context.l10n.commentsReopen : context.l10n.commentsResolve, kind: th.resolved ? BtnKind.outline : BtnKind.tonal, leading: th.resolved ? 'refresh' : 'check', small: true, height: AppTokens.touchMin, expand: false, onTap: _busy ? null : () => _run(() => _n.setThreadResolved(th.id, !th.resolved)))),
          ],
        ],
      );
    }

    final canReply = th != null && canAddComment(role);
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.l10n.commentsThreadTitle, backLabel: context.l10n.commentsBackToList, onBack: _back),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: context.l10n.commentsOffline)),
          Expanded(child: body),
          if (th != null)
            Container(
              padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3 + MediaQuery.viewInsetsOf(context).bottom),
              decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
              child: canReply
                  ? BusyLock(busy: _busy, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(child: CommentField(fieldKey: const Key('cmt-reply-field'), readOnly: _busy, controller: _reply, hint: context.l10n.commentsReplyHint, maxLines: 4, onChanged: (_) => setState(() {}))),
                      const SizedBox(width: AppTokens.s2),
                      Semantics(
                        button: true,
                        label: context.l10n.commentsReply,
                        excludeSemantics: true, enabled: !_busy && normalizeCommentBody(_reply.text) != null, onTap: _busy || normalizeCommentBody(_reply.text) == null ? null : () => _run(() => _n.reply(th.id, _reply.text), ok: () => _reply.clear()),
                        child: GestureDetector(
                          key: const Key('cmt-reply-send'),
                          behavior: HitTestBehavior.opaque,
                          onTap: _busy || normalizeCommentBody(_reply.text) == null ? null : () => _run(() => _n.reply(th.id, _reply.text), ok: () => _reply.clear()),
                          child: Container(width: AppTokens.touch, height: AppTokens.touch, decoration: BoxDecoration(color: normalizeCommentBody(_reply.text) == null ? t.surface3 : t.primary, shape: BoxShape.circle), child: Center(child: AppIcon('check', color: normalizeCommentBody(_reply.text) == null ? t.ink3 : t.primaryInk))),
                        ),
                      ),
                    ]))
                  : Text(context.l10n.commentsViewerHint, key: const Key('cmt-thread-viewer-hint'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
            ),
        ]),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.comment, required this.author, required this.when, required this.canEdit, required this.onEdit, required this.onDelete});
  final Comment comment;
  final String author, when;
  final bool canEdit;
  final VoidCallback onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final id = comment.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SheetAvatar(initial: author.isEmpty ? '?' : String.fromCharCode(author.runes.first), colorIndex: author.length, size: AppTokens.s8),
        const SizedBox(width: AppTokens.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: AppTokens.s2, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (author.isNotEmpty) Text(author, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
              Text(when, style: ts(t.ink3, AppTokens.tXs)),
              if (comment.editedAt != null && !comment.deleted) Text('· ${context.l10n.commentsEdited}', style: ts(t.ink3, AppTokens.tXs)),
            ]),
            const SizedBox(height: AppTokens.sHalf),
            Text(comment.deleted ? context.l10n.commentsDeletedComment : comment.body, key: Key('cmt-body-$id'), style: ts(comment.deleted ? t.ink3 : t.ink, AppTokens.tBody, h: 1.45).copyWith(fontStyle: comment.deleted ? FontStyle.italic : null)),
            if (canEdit)
              Row(children: [
                _Link(key: Key('cmt-edit-$id'), label: context.l10n.commentsEdit, onTap: onEdit),
                const SizedBox(width: AppTokens.s3),
                _Link(key: Key('cmt-delete-$id'), label: context.l10n.commentsDelete, onTap: onDelete),
              ]),
          ]),
        ),
      ]),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touchMin, minWidth: AppTokens.touchMin), child: Center(widthFactor: 1, child: Text(label, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w700)))),
      ),
    );
  }
}


/// Sheet sửa bình luận; tự quản ô nhập để hủy đúng lúc sau khi sheet đóng xong.
class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.initial});
  final String initial;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s4 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(header: true, child: Text(context.l10n.commentsEditTitle, style: ts(context.tokens.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s3),
            CommentField(fieldKey: const Key('cmt-edit-field'), controller: _ctrl, hint: context.l10n.commentsBodyHint),
            const SizedBox(height: AppTokens.s3),
            Row(children: [
              Expanded(child: KeyedSubtree(key: const Key('cmt-edit-cancel'), child: PillButton(label: context.l10n.commentsCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()))),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: KeyedSubtree(key: const Key('cmt-edit-save'), child: PillButton(label: context.l10n.commentsSave, leading: 'check', onTap: () => Navigator.of(context).pop(_ctrl.text)))),
            ]),
          ]),
        ),
      );
}

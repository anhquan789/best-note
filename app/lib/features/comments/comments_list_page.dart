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
import '../../data/models/member.dart';
import '../../data/providers/comments_providers.dart';
import '../../data/providers/event_note_series_providers.dart' show noteDocumentProvider;
import '../../data/providers/members_providers.dart';
import '../../data/providers/workspace_peers.dart' show authorDirectoryProvider;
import '../../data/repositories/comments_repository.dart';
import '../../data/repositories/note_documents_repository.dart';
import 'comments_widgets.dart';
import '../../l10n/l10n.dart';
import '../../l10n/collab_l10n.dart';

/// SCR-CMT-LIST (Gói WP-07, lát 1) — bình luận của ghi chú gom theo đoạn (đúng thứ tự trong ghi chú), luồng mồ côi của đoạn đã xóa gom riêng.
/// Lọc đang mở/đã xử lý/tất cả. Người bình luận trở lên thêm được; người xem chỉ đọc.
/// Trạng thái: đang tải, lỗi, chưa khả dụng (release chưa có cổng), không có quyền, rỗng, ngoại tuyến.
class CommentsListPage extends ConsumerStatefulWidget {
  const CommentsListPage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<CommentsListPage> createState() => _CommentsListPageState();
}

class _CommentsListPageState extends ConsumerState<CommentsListPage> {
  bool? _resolved = false; // false = đang mở (mặc định), true = đã xử lý, null = tất cả
  CommentScope _scope = CommentScope.all;

  @override
  void initState() {
    super.initState();
    // Trình soạn giữ danh sách đã tải (chip số bình luận): mở màn này thì tải lại để thấy lời người khác vừa viết.
    Future.microtask(() {
      if (mounted) ref.invalidate(commentThreadsProvider(widget.noteId));
    });
  }

  void _toggleScope(CommentScope s) => setState(() => _scope = _scope == s ? CommentScope.all : s);

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}');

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

    Widget? state;
    final err = threads.error ?? doc.error;
    if (threads.isLoading && !threads.hasValue || doc.isLoading && !doc.hasValue) {
      state = const SingleChildScrollView(child: NotesSkeleton());
    } else if (err is DocumentException && err.noAccess || err is CommentException && err.error == CommentError.forbidden) {
      state = StateBlock(art: const ToneArt(icon: 'lock', tone: NoteTone.warn), title: context.l10n.commentsNoAccessTitle, text: context.l10n.commentsNoAccessText, actions: [PillButton(label: context.l10n.commentsToNotes, kind: BtnKind.outline, expand: false, onTap: () => context.go('/notes'))]);
    } else if (err is CommentException && err.error == CommentError.unavailable) {
      state = StateBlock(key: const Key('cmt-unavailable'), art: AppIcon('note', size: AppTokens.s10, color: t.ink3), title: context.l10n.commentsUnavailableTitle, text: context.l10n.commentsUnavailableText);
    } else if (err != null) {
      state = StateBlock(
        key: const Key('cmt-error'),
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.l10n.commentsLoadError,
        text: context.l10n.commentsLoadErrorText,
        actions: [PillButton(label: context.l10n.commentsRetry, kind: BtnKind.tonal, expand: false, onTap: () {
          ref.invalidate(commentThreadsProvider(widget.noteId));
          ref.invalidate(noteDocumentProvider(widget.noteId));
        })],
      );
    }

    Widget body;
    if (state != null) {
      body = state;
    } else {
      final counts = countThreads(threads.value!);
      final meName = members[me]?.name ?? '';
      final scoped = filterByScope(threads.value!, doc.value!.blocks, _scope, meId: me, meName: meName);
      final groups = groupThreads(scoped, doc.value!.blocks, resolved: _resolved);
      body = ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
        children: [
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            _Filter(key: const Key('cmt-filter-open'), label: context.l10n.commentsCountOpen(counts.open), on: _resolved == false, onTap: () => setState(() => _resolved = false)),
            _Filter(key: const Key('cmt-filter-resolved'), label: context.l10n.commentsCountResolved(counts.resolved), on: _resolved == true, onTap: () => setState(() => _resolved = true)),
            _Filter(key: const Key('cmt-filter-all'), label: context.l10n.commentsFilterAll, on: _resolved == null, onTap: () => setState(() => _resolved = null)),
          ]),
          const SizedBox(height: AppTokens.s2),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            _Filter(key: const Key('cmt-scope-mine'), label: context.l10n.commentsFilterMine, on: _scope == CommentScope.mine, onTap: () => _toggleScope(CommentScope.mine)),
            _Filter(key: const Key('cmt-scope-mention'), label: context.l10n.commentsFilterMentions, on: _scope == CommentScope.mentionsMe, onTap: () => _toggleScope(CommentScope.mentionsMe)),
            _Filter(key: const Key('cmt-scope-orphan'), label: context.l10n.commentsFilterOrphan, on: _scope == CommentScope.orphan, onTap: () => _toggleScope(CommentScope.orphan)),
          ]),
          const SizedBox(height: AppTokens.s3),
          if (groups.total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.s6),
              child: Column(children: [
                AppIcon('note', size: AppTokens.s10, color: t.ink3),
                const SizedBox(height: AppTokens.s2),
                Text(_scope != CommentScope.all ? context.l10n.commentsEmptyScope : (_resolved == true ? context.l10n.commentsEmptyResolved : context.l10n.commentsEmptyTitle), key: Key(_scope != CommentScope.all ? 'cmt-empty-scope' : 'cmt-empty'), style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
                if (_resolved != true && _scope == CommentScope.all) Text(context.l10n.commentsEmptyText, textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
              ]),
            ),
          for (final g in groups.blocks) ...[
            Padding(key: Key('cmt-block-${g.block.id}'), padding: const EdgeInsets.only(bottom: AppTokens.s2), child: QuoteCard(text: quoteOf(g.block))),
            for (final th in g.threads) _ThreadCard(thread: th, members: members, sure: dir.sure, me: me, now: now, tz: tz, orphan: false, onTap: () => context.push('/notes/edit/${widget.noteId}/comments/${th.id}')),
            const SizedBox(height: AppTokens.s3),
          ],
          if (groups.orphans.isNotEmpty) ...[
            Semantics(header: true, child: Text(context.l10n.commentsOrphans, key: const Key('cmt-orphans'), style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
            const SizedBox(height: AppTokens.s1),
            Text(context.l10n.commentsOrphansHint, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
            const SizedBox(height: AppTokens.s2),
            for (final th in groups.orphans) ...[
              QuoteCard(key: Key('cmt-quote-orphan-${th.id}'), text: th.quote, orphan: true),
              _ThreadCard(thread: th, members: members, sure: dir.sure, me: me, now: now, tz: tz, orphan: true, onTap: () => context.push('/notes/edit/${widget.noteId}/comments/${th.id}')),
              const SizedBox(height: AppTokens.s3),
            ],
          ],
        ],
      );
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.l10n.commentsTitle, backLabel: context.l10n.commentsBack, onBack: _back),
          if (offline) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(icon: 'cloud_off', tone: NoteTone.warn, text: context.l10n.commentsOffline)),
          Expanded(child: body),
          if (state == null)
            Container(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
              decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
              child: canAddComment(role)
                  ? PillButton(key: const Key('cmt-new-open'), label: context.l10n.commentsNewComment, leading: 'plus', onTap: () => context.push('/notes/edit/${widget.noteId}/comments/new'))
                  : Text(context.l10n.commentsViewerHint, key: const Key('cmt-viewer-hint'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
            ),
        ]),
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({super.key, required this.label, required this.on, required this.onTap});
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
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary) : null),
          child: Center(widthFactor: 1, child: Text(label, style: ts(on ? t.primary : t.ink2, AppTokens.tSm, w: FontWeight.w700))),
        ),
      ),
    );
  }
}

class _ThreadCard extends StatelessWidget {
  const _ThreadCard({required this.thread, required this.members, required this.sure, required this.me, required this.now, required this.tz, required this.orphan, required this.onTap});
  final CommentThread thread;
  final Map<String, Member> members;
  final bool sure;
  final String me, tz;
  final DateTime now;
  final bool orphan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final first = thread.comments.firstWhere((c) => !c.deleted, orElse: () => thread.comments.first);
    final replies = thread.comments.where((c) => !c.deleted).length - 1;
    final author = authorName(context.l10n, members, first.authorId, me, sure: sure);
    return Semantics(
      button: true,
      label: '${author.isEmpty ? '' : '$author, '}${first.body}, ${context.l10n.commentsRepliesText(replies < 0 ? 0 : replies)}${thread.resolved ? ', ${context.l10n.commentsResolvedBadge}' : ''}${orphan ? ', ${context.l10n.commentsOrphanBadge}' : ''}',
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        key: Key('cmt-thread-${thread.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppTokens.s2),
          padding: const EdgeInsets.all(AppTokens.s3),
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(author, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700))),
              if (orphan)
                Container(
                  key: Key('cmt-orphan-badge-${thread.id}'),
                  margin: const EdgeInsetsDirectional.only(end: AppTokens.s2),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                  decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Text(context.l10n.commentsOrphanBadge, style: ts(t.danger, AppTokens.tXs, w: FontWeight.w700)),
                ),
              if (thread.resolved)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                  decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Text(context.l10n.commentsResolvedBadge, style: ts(t.success, AppTokens.tXs, w: FontWeight.w700)),
                ),
              const SizedBox(width: AppTokens.s2),
              Text(context.l10n.noteTimeText(commentWhen(first.createdAt, now, tz)), style: ts(t.ink3, AppTokens.tXs)),
            ]),
            const SizedBox(height: AppTokens.s1),
            Text(first.deleted ? context.l10n.commentsDeletedComment : first.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(first.deleted ? t.ink3 : t.ink, AppTokens.tBody, h: 1.4)),
            const SizedBox(height: AppTokens.s1),
            Row(children: [
              KeyedSubtree(key: Key('cmt-avatars-${thread.id}'), child: _AvatarStack(ids: threadParticipants(thread), members: members)),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: Text(context.l10n.commentsMeta(commentCount(thread), context.l10n.noteTimeText(commentWhen(thread.comments.last.createdAt, now, tz))), key: Key('cmt-meta-${thread.id}'), style: ts(t.ink3, AppTokens.tXs))),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Chồng avatar người tham gia luồng (tối đa 3, chồng lên nhau).
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.ids, required this.members});
  final List<String> ids;
  final Map<String, Member> members;

  @override
  Widget build(BuildContext context) {
    final shown = ids.take(3).toList();
    const size = AppTokens.d28;
    final step = size - AppTokens.s2;
    final overlaps = shown.skip(1).length; // số avatar chồng lên avatar đầu
    return SizedBox(
      width: size + step * overlaps,
      height: size,
      child: Stack(children: [
        for (final (i, id) in shown.indexed)
          Positioned(
            left: step * i,
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: context.tokens.surface, width: AppTokens.d1p5)),
              child: SheetAvatar(initial: members[id]?.initial ?? '?', colorIndex: members[id]?.colorIndex ?? 0, size: size - AppTokens.s1),
            ),
          ),
      ]),
    );
  }
}

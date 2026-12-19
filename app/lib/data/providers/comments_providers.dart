import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../comments/comments.dart';
import '../fake/fake_comments_repository.dart';
import '../models/note_document.dart';
import '../repositories/comments_repository.dart';
import 'members_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Bản giả chỉ dùng khi KHÔNG phải release; release chưa có cổng thật (TODO lưu cục bộ + outbox + máy chủ) nên giao diện báo "chưa khả dụng".
final commentsRepositoryProvider = Provider<CommentsRepository?>((ref) => ref.watch(releaseModeProvider) ? null : FakeCommentsRepository());

/// Luồng bình luận của một ghi chú. Mọi thao tác kiểm quyền (người xem chỉ đọc), kiểm nội dung, lưu rồi mới cập nhật trạng thái (lỗi lưu giữ nguyên trạng thái cũ).
class CommentThreadsNotifier extends AsyncNotifier<List<CommentThread>> {
  CommentThreadsNotifier(this.noteId);
  final String noteId;

  @override
  Future<List<CommentThread>> build() async {
    final repo = ref.watch(commentsRepositoryProvider);
    if (repo == null) throw const CommentException(CommentError.unavailable);
    return repo.load(noteId);
  }

  String get _me => ref.read(meIdProvider);
  DateTime get _now => ref.read(clockProvider)();

  CommentThread _thread(List<CommentThread> list, String id) => list.where((t) => t.id == id).firstOrNull ?? (throw const CommentException(CommentError.notFound));

  void _need(bool ok) {
    if (!ok) throw const CommentException(CommentError.forbidden);
  }

  Future<CommentThread> _commit(CommentThread t) async {
    final base = await future; // đợi lần tải đầu xong để không bị ghi đè bởi kết quả tải đến muộn
    final repo = ref.read(commentsRepositoryProvider);
    if (repo == null) throw const CommentException(CommentError.unavailable);
    try {
      await repo.save(t);
    } on CommentException {
      rethrow;
    } catch (_) {
      throw const CommentException(CommentError.failed);
    }
    state = AsyncData([for (final x in state.asData?.value ?? base) if (x.id != t.id) x, t]);
    return t;
  }

  /// Bình luận mới vào [block]. Cần quyền bình luận; nội dung trống → invalid.
  Future<CommentThread> addThread(DocBlock block, String body) async {
    _need(canAddComment(ref.read(currentRoleProvider)));
    final t = newThread(noteId: noteId, block: block, threadId: newUuid(), commentId: newUuid(), authorId: _me, body: body, now: _now);
    if (t == null) throw const CommentException(CommentError.invalid);
    return await _commit(t);
  }

  Future<CommentThread> reply(String threadId, String body) async {
    _need(canAddComment(ref.read(currentRoleProvider)));
    final t = addReply(_thread(await future, threadId), commentId: newUuid(), authorId: _me, body: body, now: _now);
    if (t == null) throw const CommentException(CommentError.invalid);
    return await _commit(t);
  }

  Future<CommentThread> setThreadResolved(String threadId, bool resolved) async {
    _need(canResolveThread(ref.read(currentRoleProvider)));
    return await _commit(setResolved(_thread(await future, threadId), resolved, by: _me, now: _now));
  }

  Future<CommentThread> edit(String threadId, String commentId, String body) async {
    final t = _thread(await future, threadId);
    final c = t.comments.where((x) => x.id == commentId).firstOrNull ?? (throw const CommentException(CommentError.notFound));
    _need(canEditComment(ref.read(currentRoleProvider), c, _me));
    final n = editComment(t, commentId, body, now: _now);
    if (n == null) throw const CommentException(CommentError.invalid);
    return await _commit(n);
  }

  Future<CommentThread> remove(String threadId, String commentId) async {
    final t = _thread(await future, threadId);
    final c = t.comments.where((x) => x.id == commentId).firstOrNull ?? (throw const CommentException(CommentError.notFound));
    _need(canDeleteComment(ref.read(currentRoleProvider), c, _me));
    return await _commit(deleteComment(t, commentId)!);
  }

  /// Gắn lại luồng (thường là luồng mồ côi) vào [block] khác.
  Future<CommentThread> moveTo(String threadId, DocBlock block) async {
    _need(canAddComment(ref.read(currentRoleProvider)));
    return await _commit(reattach(_thread(await future, threadId), block));
  }
}

final commentThreadsProvider = AsyncNotifierProvider.autoDispose.family<CommentThreadsNotifier, List<CommentThread>, String>(CommentThreadsNotifier.new, retry: (_, _) => null);

/// Số luồng ĐANG MỞ của ghi chú (cho chip ở trình soạn thảo); 0 khi chưa tải/không khả dụng.
final openCommentCountProvider = Provider.autoDispose.family<int, String>((ref, noteId) => [for (final t in ref.watch(commentThreadsProvider(noteId)).asData?.value ?? const <CommentThread>[]) if (!t.resolved && !t.isEmpty) t].length);

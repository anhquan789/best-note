import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../comments/cloud_comments_repository.dart';
import '../comments/comments.dart';
import '../fake/fake_comments_repository.dart';
import '../models/note_document.dart';
import '../repositories/comments_repository.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import 'silent_reload.dart' show stayAlive;
import 'cloud_workspace_providers.dart';
import 'database_providers.dart';
import 'members_providers.dart';
import 'note_lock_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;
import 'sync_providers.dart' show docStoreProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;

/// Tài khoản thật ở không gian chung: cổng máy chủ (Q202). Không gian cá nhân chưa hỗ trợ (null → giao diện nói rõ).
/// Không có máy chủ: bản giả khi không phải release, ngược lại null.
final commentsRepositoryProvider = Provider<CommentsRepository?>((ref) {
  final uid = ref.watch(cloudAdminUidProvider);
  if (uid == null) return ref.watch(releaseModeProvider) ? null : FakeCommentsRepository();
  final wid = ref.watch(currentWorkspaceIdProvider);
  if (isPersonalWorkspaceId(wid)) return null;
  return CloudCommentsRepository(
    store: ref.watch(docStoreProvider)!,
    wid: wid,
    uid: uid,
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxRecorderProvider),
    isNoteExcluded: (id) => ref.read(noteLockSettingsProvider).containsKey(id),
  );
});

/// Luồng bình luận của một ghi chú. Mọi thao tác kiểm quyền (người xem chỉ đọc), kiểm nội dung, lưu rồi mới cập nhật trạng thái (lỗi lưu giữ nguyên trạng thái cũ).
class CommentThreadsNotifier extends AsyncNotifier<List<CommentThread>> {
  CommentThreadsNotifier(this.noteId);
  final String noteId;

  @override
  Future<List<CommentThread>> build() async {
    final repo = ref.watch(commentsRepositoryProvider);
    ref.watch(noteLockSettingsProvider.select((m) => m.containsKey(noteId))); // khóa/mở khóa thì tải lại
    if (repo == null) throw const CommentException(CommentError.unavailable);
    return repo.load(noteId);
  }

  /// Bản mới do người khác viết ([commentsLiveProvider]); đợi lần tải đầu để không bị nó ghi đè.
  Future<void> replace(List<CommentThread> threads) async {
    try {
      await future;
    } catch (_) {}
    if (ref.mounted) state = AsyncData(threads);
  }

  /// Như [replace]: đợi lần tải đầu để kết quả đến muộn không đè lỗi.
  Future<void> fail(Object error, StackTrace stack) async {
    try {
      await future;
    } catch (_) {}
    if (ref.mounted) state = AsyncError(error, stack);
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
  Future<CommentThread> addThread(DocBlock block, String body) => stayAlive(ref, () => _addThread(block, body));

  Future<CommentThread> _addThread(DocBlock block, String body) async {
    _need(canAddComment(ref.read(currentRoleProvider)));
    final id = newUuid(); // bình luận gốc mang mã của luồng (CloudCommentsRepository dựa vào đó)
    final t = newThread(noteId: noteId, block: block, threadId: id, commentId: id, authorId: _me, body: body, now: _now);
    if (t == null) throw const CommentException(CommentError.invalid);
    return await _commit(t);
  }

  Future<CommentThread> reply(String threadId, String body) => stayAlive(ref, () => _reply(threadId, body));

  Future<CommentThread> _reply(String threadId, String body) async {
    _need(canAddComment(ref.read(currentRoleProvider)));
    final t = addReply(_thread(await future, threadId), commentId: newUuid(), authorId: _me, body: body, now: _now);
    if (t == null) throw const CommentException(CommentError.invalid);
    return await _commit(t);
  }

  Future<CommentThread> setThreadResolved(String threadId, bool resolved) => stayAlive(ref, () => _setThreadResolved(threadId, resolved));

  Future<CommentThread> _setThreadResolved(String threadId, bool resolved) async {
    _need(canResolveThread(ref.read(currentRoleProvider)));
    return await _commit(setResolved(_thread(await future, threadId), resolved, by: _me, now: _now));
  }

  Future<CommentThread> edit(String threadId, String commentId, String body) => stayAlive(ref, () => _edit(threadId, commentId, body));

  Future<CommentThread> _edit(String threadId, String commentId, String body) async {
    final t = _thread(await future, threadId);
    final c = t.comments.where((x) => x.id == commentId).firstOrNull ?? (throw const CommentException(CommentError.notFound));
    _need(canEditComment(ref.read(currentRoleProvider), c, _me));
    final n = editComment(t, commentId, body, now: _now);
    if (n == null) throw const CommentException(CommentError.invalid);
    return await _commit(n);
  }

  Future<CommentThread> remove(String threadId, String commentId) => stayAlive(ref, () => _remove(threadId, commentId));

  Future<CommentThread> _remove(String threadId, String commentId) async {
    final t = _thread(await future, threadId);
    final c = t.comments.where((x) => x.id == commentId).firstOrNull ?? (throw const CommentException(CommentError.notFound));
    _need(canDeleteComment(ref.read(currentRoleProvider), c, _me));
    return await _commit(deleteComment(t, commentId)!);
  }

  /// Gắn lại luồng (thường là luồng mồ côi) vào [block] khác.
  Future<CommentThread> moveTo(String threadId, DocBlock block) => stayAlive(ref, () => _moveTo(threadId, block));

  Future<CommentThread> _moveTo(String threadId, DocBlock block) async {
    _need(canAddComment(ref.read(currentRoleProvider)));
    return await _commit(reattach(_thread(await future, threadId), block));
  }
}

final commentThreadsProvider = AsyncNotifierProvider.autoDispose.family<CommentThreadsNotifier, List<CommentThread>, String>(CommentThreadsNotifier.new, retry: (_, _) => null);

/// Nghe lời của người khác CHỈ khi màn bình luận đang mở (màn đó theo dõi provider này); đóng màn hoặc khóa ghi chú thì ngừng.
final commentsLiveProvider = Provider.autoDispose.family<void, String>((ref, noteId) {
  final repo = ref.watch(commentsRepositoryProvider);
  final locked = ref.watch(noteLockSettingsProvider.select((m) => m.containsKey(noteId)));
  if (repo is! CloudCommentsRepository || locked) return;
  final threads = ref.watch(commentThreadsProvider(noteId).notifier);
  final sub = repo.watch(noteId).listen(threads.replace, onError: threads.fail);
  ref.onDispose(sub.cancel);
});

/// Số luồng ĐANG MỞ của ghi chú (cho chip ở trình soạn thảo); 0 khi chưa tải/không khả dụng.
final openCommentCountProvider = Provider.autoDispose.family<int, String>((ref, noteId) => [for (final t in ref.watch(commentThreadsProvider(noteId)).asData?.value ?? const <CommentThread>[]) if (!t.resolved && !t.isEmpty) t].length);

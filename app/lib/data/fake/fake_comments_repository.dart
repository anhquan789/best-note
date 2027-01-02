import '../comments/comments.dart';
import '../repositories/comments_repository.dart';

/// Bình luận giả trong bộ nhớ (debug/test): lưu được, đọc lại được, có thể giả lập lỗi tải/lưu.
class FakeCommentsRepository implements CommentsRepository {
  FakeCommentsRepository({Iterable<CommentThread> seed = const [], this.failLoad = false, this.failSave = false}) {
    for (final t in seed) {
      _store[t.id] = t;
    }
  }
  final _store = <String, CommentThread>{};
  bool failLoad, failSave;
  int saves = 0;

  @override
  Future<List<CommentThread>> load(String noteId) async {
    if (failLoad) throw const CommentException(CommentError.failed);
    return [for (final t in _store.values) if (t.noteId == noteId) t];
  }

  @override
  Future<void> save(CommentThread thread) async {
    if (failSave) throw const CommentException(CommentError.failed);
    saves++;
    _store[thread.id] = thread;
  }
}

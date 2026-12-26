import 'dart:async';
import 'dart:convert';

import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../firebase/doc_store.dart';
import '../repositories/comments_repository.dart';
import '../sync/outbox_recorder.dart';
import 'comments.dart';

/// Cỡ một trang bình luận; nhiều hơn thì tải tiếp trang sau theo con trỏ.
const commentLoadLimit = 500;

/// Trần của một lượt nghe (và của kho không đọc được theo trang): mức cao nhất Firestore cho phép, để không phải mở lại người nghe.
const commentLiveCap = maxQueryLimit;

/// Chờ trước khi nghe lại sau lỗi tạm thời: gấp đôi mỗi lần, có trần.
const commentRetryFirst = Duration(seconds: 2);
const commentRetryMax = Duration(seconds: 60);

typedef _Docs = Map<String, Map<String, Object?>>;

/// Bình luận thật của KHÔNG GIAN CHUNG (Q202): mỗi bình luận là một tài liệu `notes/{nid}/comments/{cid}`, bình luận gốc có mã
/// bằng mã luồng. Đọc = bản trên máy chủ (mất mạng thì bản đã tải gần nhất) phủ thêm thao tác còn chờ gửi. Ghi = xếp outbox
/// (cổng đẩy gửi khi có mạng), nên ngoại tuyến vẫn bình luận được. Quyền do Security Rules thực thi (Q201).
///
/// Bản đã tải lưu trong DB máy (Q206) nên mở app lúc mất mạng vẫn đọc được; khóa ghi chú hoặc mất quyền thì xóa bản lưu.
class CloudCommentsRepository implements CommentsRepository {
  CloudCommentsRepository({required this.store, required this.wid, required this.uid, required this.db, required this.outbox, this.isNoteExcluded, this.pageSize = commentLoadLimit, this.timer = Timer.new});

  /// Hẹn giờ nghe lại (test thay bằng bản điều khiển được).
  final Timer Function(Duration wait, void Function() run) timer;
  final int pageSize;
  final DocStore store;
  final String wid, uid;
  final AppDatabase db;
  final OutboxRecorder outbox;

  /// Ghi chú đang khóa không đồng bộ nên không có bình luận chung (trích đoạn không được rời máy).
  final bool Function(String noteId)? isNoteExcluded;

  Future<void> _need(String noteId) async {
    if (!(isNoteExcluded?.call(noteId) ?? false)) return;
    await db.comments.deleteNote(noteId);
    throw const CommentException(CommentError.unavailable);
  }

  String _path(String noteId) => 'workspaces/$wid/notes/$noteId/comments';

  Future<Never> _lost(String noteId) async {
    await db.comments.deleteNote(noteId);
    throw const CommentException(CommentError.forbidden);
  }

  /// Mỗi tài liệu đọc đúng một lần.
  Future<List<DocSnap>> _all(String path) async {
    final paged = store;
    if (paged is! PagedDocStore) return paged.list(path, limit: commentLiveCap);
    final out = <DocSnap>[];
    while (true) {
      final page = await paged.pageById(path, afterId: out.isEmpty ? null : out.last.id, limit: pageSize);
      out.addAll(page);
      if (page.length < pageSize) return out;
    }
  }

  @override
  Future<List<CommentThread>> load(String noteId) async {
    await _need(noteId);
    try {
      final snaps = await _all(_path(noteId));
      await db.comments.replace(noteId, {for (final d in snaps) d.id: d.data});
    } on DocUnavailable {
      // Giữ bản đã lưu; chưa từng tải thì chỉ còn lời đang chờ gửi.
    } on DocPermissionDenied {
      await _lost(noteId);
    }
    return _threads(noteId, await _view(noteId));
  }

  /// Nghe thay đổi của người khác khi màn bình luận đang mở. Kho không nghe được thì luồng rỗng. Mất mạng thì giữ bản đang có;
  /// mất quyền thì xóa bản lưu, báo lỗi và ngừng.
  Stream<List<CommentThread>> watch(String noteId) {
    final live = store;
    if (live is! LiveDocStore) return const Stream.empty();
    StreamSubscription<List<DocSnap>>? sub;
    late final StreamController<List<CommentThread>> out;
    Future<void> serial = Future<void>.value();
    Timer? retry;
    var wait = commentRetryFirst;
    var closed = false; // màn đã đóng: hẹn giờ lỡ chạy cũng không nghe lại

    Future<void> stop() async {
      final s = sub;
      sub = null;
      await s?.cancel();
    }

    void listen() {
      if (closed || sub != null || isNoteExcluded?.call(noteId) == true) return;
      sub = live.watch(_path(noteId), limit: commentLiveCap).listen((snaps) {
        wait = commentRetryFirst;
        serial = serial.then((_) async {
          if (out.isClosed || isNoteExcluded?.call(noteId) == true) return;
          await db.comments.replace(noteId, {for (final d in snaps) d.id: d.data});
          if (isNoteExcluded?.call(noteId) == true) return await db.comments.deleteNote(noteId); // khóa đúng lúc đang lưu
          final threads = _threads(noteId, await _view(noteId));
          if (!out.isClosed) out.add(threads);
        }).catchError((Object _) {}); // một bản hỏng (hoặc DB vừa đóng) không được chặn các bản sau
      }, onError: (Object e) async {
        if (e is! DocPermissionDenied) {
          // Máy chủ đóng luồng khi lỗi: bỏ người nghe này rồi hẹn nghe lại.
          if (closed || retry != null) return;
          unawaited(stop());
          retry = timer(wait, () {
            retry = null;
            listen();
          });
          wait = wait * 2 > commentRetryMax ? commentRetryMax : wait * 2;
          return;
        }
        unawaited(stop()); // không đợi: lỗi phải đến màn hình ngay
        await db.comments.deleteNote(noteId);
        if (!out.isClosed) out.addError(const CommentException(CommentError.forbidden));
      });
    }

    out = StreamController<List<CommentThread>>(
      onListen: listen,
      onCancel: () async {
        closed = true;
        retry?.cancel();
        await stop();
        unawaited(out.close());
      },
    );
    return out.stream;
  }

  @override
  Future<void> save(CommentThread thread) async {
    final noteId = thread.noteId;
    await _need(noteId);
    final view = await _view(noteId);
    final writes = <(String id, OutboxKind kind, Map<String, Object?> set)>[];
    for (var i = 0; i < thread.comments.length; i++) {
      final c = thread.comments[i];
      final id = i == 0 ? thread.id : c.id;
      final old = view[id];
      if (old == null) {
        if (c.authorId == uid && !c.deleted) writes.add((id, OutboxKind.create, {'threadId': thread.id, 'blockId': thread.blockId, 'quote': thread.quote, 'by': uid, 'body': c.body}));
      } else if (c.deleted) {
        if (old['deleted'] != true) writes.add((id, OutboxKind.update, {'body': '', 'deleted': true}));
      } else if (c.body != old['body']) {
        writes.add((id, OutboxKind.update, {'body': c.body}));
      }
    }
    final root = view[thread.id];
    if (root != null) {
      if (thread.resolved != (root['resolvedBy'] != null)) writes.add((thread.id, OutboxKind.update, {'resolvedBy': thread.resolved ? uid : null}));
      if (thread.blockId != root['blockId'] || thread.quote != root['quote']) writes.add((thread.id, OutboxKind.update, {'blockId': thread.blockId, 'quote': thread.quote}));
    }
    if (writes.isEmpty) return;
    await db.transaction(() async {
      for (final (id, kind, set) in writes) {
        await outbox.record(entity: 'comment', entityId: id, kind: kind, payload: {'noteId': noteId, 'set': set}, baseRevision: -1);
      }
    });
    // Lưu ngay: sau khi gửi xong (thao tác rời hàng đợi) mà mất mạng thì vẫn còn thấy.
    final after = await db.comments.load(noteId);
    for (final (id, kind, set) in writes) {
      _apply(after, id, kind, set, DateTime.now().toUtc());
      final doc = after[id];
      if (doc != null) await db.comments.put(noteId, id, doc);
    }
  }

  Future<_Docs> _view(String noteId) async {
    final docs = await db.comments.load(noteId);
    for (final op in await db.outbox.byStatus(OutboxStatus.pending)) {
      if (op.entity != 'comment') continue;
      final p = jsonDecode(op.payload) as Map<String, Object?>;
      if (p['noteId'] == noteId) _apply(docs, op.entityId, op.kind, p['set']! as Map<String, Object?>, op.createdAt);
    }
    return docs;
  }

  static void _apply(_Docs docs, String id, OutboxKind kind, Map<String, Object?> set, DateTime at) {
    if (kind == OutboxKind.create) {
      docs.putIfAbsent(id, () => {...set, 'at': at});
      return;
    }
    final doc = docs[id];
    if (doc == null) return;
    doc.addAll(set);
    if (set.containsKey('body')) doc['editedAt'] = at;
    if (set.containsKey('resolvedBy')) doc['resolvedAt'] = set['resolvedBy'] == null ? null : at;
  }

  /// Ghép tài liệu thành luồng; tài liệu sai dạng và trả lời không có bình luận gốc bị bỏ qua.
  List<CommentThread> _threads(String noteId, _Docs docs) {
    bool valid(Map<String, Object?> d) => d['threadId'] is String && d['by'] is String && d['body'] is String && d['at'] is DateTime;
    Comment comment(String id, Map<String, Object?> d) => Comment(
          id: id,
          authorId: d['by']! as String,
          body: d['body']! as String,
          createdAt: (d['at']! as DateTime).toUtc(),
          editedAt: d['editedAt'] is DateTime && d['deleted'] != true ? (d['editedAt']! as DateTime).toUtc() : null,
          deleted: d['deleted'] == true,
        );
    final out = <CommentThread>[];
    for (final root in docs.entries) {
      final d = root.value;
      if (!valid(d) || d['threadId'] != root.key || d['blockId'] is! String || d['quote'] is! String) continue;
      final replies = [for (final e in docs.entries) if (e.key != root.key && valid(e.value) && e.value['threadId'] == root.key) comment(e.key, e.value)]
        ..sort((a, b) {
          final c = a.createdAt.compareTo(b.createdAt);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
      final by = d['resolvedBy'];
      final resolvedAt = d['resolvedAt'];
      out.add(CommentThread(
        id: root.key,
        noteId: noteId,
        blockId: d['blockId']! as String,
        quote: d['quote']! as String,
        createdAt: (d['at']! as DateTime).toUtc(),
        comments: [comment(root.key, d), ...replies],
        resolved: by is String,
        resolvedBy: by is String ? by : null,
        resolvedAt: by is String && resolvedAt is DateTime ? resolvedAt.toUtc() : null,
      ));
    }
    return out;
  }
}

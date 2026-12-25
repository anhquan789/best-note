import 'dart:convert';

import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../firebase/doc_store.dart';
import '../repositories/comments_repository.dart';
import '../sync/outbox_recorder.dart';
import 'comments.dart';

/// Số bình luận tối đa tải cho một ghi chú.
const commentLoadLimit = 500;

typedef _Docs = Map<String, Map<String, Object?>>;

/// Bình luận thật của KHÔNG GIAN CHUNG (Q202): mỗi bình luận là một tài liệu `notes/{nid}/comments/{cid}`, bình luận gốc có mã
/// bằng mã luồng. Đọc = bản trên máy chủ (mất mạng thì bản đã tải gần nhất) phủ thêm thao tác còn chờ gửi. Ghi = xếp outbox
/// (cổng đẩy gửi khi có mạng), nên ngoại tuyến vẫn bình luận được. Quyền do Security Rules thực thi (Q201).
///
/// Giới hạn: bản đã tải chỉ giữ trong bộ nhớ, nên mở app lúc mất mạng chỉ thấy lời của mình còn chờ gửi.
class CloudCommentsRepository implements CommentsRepository {
  CloudCommentsRepository({required this.store, required this.wid, required this.uid, required this.db, required this.outbox, this.isNoteExcluded});
  final DocStore store;
  final String wid, uid;
  final AppDatabase db;
  final OutboxRecorder outbox;

  /// Ghi chú đang khóa không đồng bộ nên không có bình luận chung (trích đoạn không được rời máy).
  final bool Function(String noteId)? isNoteExcluded;

  final _cache = <String, _Docs>{};

  void _need(String noteId) {
    if (isNoteExcluded?.call(noteId) ?? false) throw const CommentException(CommentError.unavailable);
  }

  @override
  Future<List<CommentThread>> load(String noteId) async {
    _need(noteId);
    try {
      final snaps = await store.list('workspaces/$wid/notes/$noteId/comments', limit: commentLoadLimit);
      _cache[noteId] = {for (final d in snaps) d.id: d.data};
    } on DocUnavailable {
      // Giữ bản đã tải; chưa từng tải thì chỉ còn lời đang chờ gửi.
    } on DocPermissionDenied {
      throw const CommentException(CommentError.forbidden);
    }
    return _threads(noteId, await _view(noteId));
  }

  @override
  Future<void> save(CommentThread thread) async {
    final noteId = thread.noteId;
    _need(noteId);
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
    // Nhớ ngay: sau khi gửi xong (thao tác rời hàng đợi) mà mất mạng thì vẫn còn thấy.
    final cache = _cache[noteId] ??= {};
    for (final (id, kind, set) in writes) {
      _apply(cache, id, kind, set, DateTime.now().toUtc());
    }
  }

  Future<_Docs> _view(String noteId) async {
    final docs = <String, Map<String, Object?>>{for (final e in (_cache[noteId] ?? const {}).entries) e.key: {...e.value}};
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

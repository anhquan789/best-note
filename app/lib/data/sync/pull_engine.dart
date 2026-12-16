import 'package:drift/drift.dart' show Value;

import '../db/app_database.dart';
import '../db/note_record.dart';
import '../firebase/doc_store.dart';
import '../firebase/firestore_remote_gateway.dart' show personalWorkspaceId;
import '../models/folder.dart';
import 'note_merge.dart' show documentFromPayload;
import 'remote_gateway.dart' show RemoteUnavailable;

/// Kết quả một lượt kéo về.
class PullReport {
  const PullReport({required this.pages, required this.applied, required this.removed, required this.skipped});

  /// Số trang đã lấy và áp dụng (trang rỗng không tính).
  final int pages;

  /// Số bản ghi cục bộ được tạo hoặc sửa theo bản từ xa.
  final int applied;

  /// Số bản ghi cục bộ bị xóa vì máy chủ đã xóa hẳn (tombstone).
  final int removed;

  /// Số tài liệu bị bỏ qua có chủ đích: bản cục bộ còn thao tác chờ, bản bị loại khỏi đồng bộ, hoặc tài liệu hỏng.
  final int skipped;
}

/// Kéo dữ liệu từ không gian cá nhân `workspaces/p_<uid>` về DB cục bộ theo con trỏ (SYNC-DESIGN §3.1).
///
/// Thư mục kéo trước ghi chú. Mỗi bộ sưu tập: phân trang `(updatedAt, mã tài liệu)`, MỖI TRANG MỘT GIAO DỊCH Drift cùng với việc lưu con trỏ,
/// nên giao diện không thấy trạng thái nửa trang và mất mạng giữa chừng thì lần sau tiếp tục đúng sau trang cuối đã xong.
/// Bản ghi cục bộ còn thao tác trong outbox KHÔNG bị ghi đè: để thao tác đó đẩy lên và để so sánh-và-đặt quyết định.
///
/// Đây là phần "kéo theo con trỏ"; trình lắng nghe thời gian thực (plugin) chỉ là một cách khác để đưa tài liệu tới cùng đường áp dụng này.
class PullEngine {
  PullEngine({required this.db, required this.store, required this.uid, this.pageSize = 200, this.isSyncExcluded});
  final AppDatabase db;
  final DocStore store;
  final String uid;
  final int pageSize;

  /// "Bản ghi này có bị loại khỏi đồng bộ không" (ghi chú đang khóa): không bao giờ bị ghi đè bởi bản từ xa.
  final bool Function(String entity, String id)? isSyncExcluded;

  String get _base => 'workspaces/${personalWorkspaceId(uid)}';

  Future<PullReport> pull() async {
    var pages = 0, applied = 0, removed = 0, skipped = 0;
    for (final entity in const ['folders', 'notes']) {
      final retried = await _retryDeferred(entity);
      applied += retried.applied;
      removed += retried.removed;
      var cursor = await db.syncCursors.get(entity);
      while (true) {
        final List<DocSnap> page;
        try {
          page = await store.pageByUpdated('$_base/$entity', after: cursor, limit: pageSize);
        } on DocUnavailable {
          throw const RemoteUnavailable();
        }
        if (page.isEmpty) break;
        final last = page.last;
        final next = DocCursor(last.data['updatedAt']! as DateTime, last.id);
        await db.transaction(() async {
          for (final d in page) {
            try {
              final outcome = entity == 'folders' ? await _folder(d) : await _note(d);
              switch (outcome) {
                case _Outcome.applied:
                  applied++;
                case _Outcome.removed:
                  removed++;
                case _Outcome.skipped:
                  skipped++;
                case _Outcome.deferred:
                  skipped++;
                  await db.syncDeferred.add(entity, d.id); // con trỏ đi qua tài liệu này nên phải nhớ để thử lại
                case _Outcome.unchanged:
                  break;
              }
              if (outcome == _Outcome.applied || outcome == _Outcome.removed || outcome == _Outcome.unchanged) await db.syncDeferred.remove(entity, d.id);
            } on Exception {
              skipped++; // tài liệu hỏng không làm hỏng cả trang
            }
          }
          await db.syncCursors.set(entity, next);
        });
        pages++;
        cursor = next;
        if (page.length < pageSize) break;
      }
    }
    return PullReport(pages: pages, applied: applied, removed: removed, skipped: skipped);
  }

  /// Thử lại các tài liệu đã bị bỏ qua vì thao tác chờ: hết thao tác thì áp dụng bản từ xa HIỆN CÓ (đọc trực tiếp, không phụ thuộc con trỏ).
  /// Tài liệu không còn trên máy chủ thì quên; mất mạng thì giữ nguyên danh sách và báo [RemoteUnavailable].
  Future<({int applied, int removed})> _retryDeferred(String entity) async {
    var applied = 0, removed = 0;
    for (final id in await db.syncDeferred.all(entity)) {
      if (await db.outbox.hasOps(entity == 'folders' ? 'folder' : 'note', id)) continue;
      final path = '$_base/$entity/$id';
      final Map<String, Object?>? data;
      try {
        data = await store.get(path);
      } on DocUnavailable {
        throw const RemoteUnavailable();
      }
      if (data == null) {
        await db.syncDeferred.remove(entity, id);
        continue;
      }
      await db.transaction(() async {
        try {
          final o = entity == 'folders' ? await _folder(DocSnap(path: path, data: data!), force: true) : await _note(DocSnap(path: path, data: data!), force: true);
          if (o == _Outcome.applied) applied++;
          if (o == _Outcome.removed) removed++;
          if (o != _Outcome.deferred && o != _Outcome.skipped) await db.syncDeferred.remove(entity, id);
        } on Exception {
          await db.syncDeferred.remove(entity, id); // tài liệu hỏng: không thử lại mãi
        }
      });
    }
    return (applied: applied, removed: removed);
  }

  /// [force]: thử lại tài liệu đã bỏ qua. Trùng số revision KHÔNG có nghĩa là cùng nội dung (thao tác chờ đã bị bỏ thì bản cục bộ lệch nhưng số có thể trùng) nên luôn áp dụng.
  Future<_Outcome> _note(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    if (isSyncExcluded?.call('note', id) ?? false) return _Outcome.skipped;
    final rev = data['revision'];
    if (rev is! int || data['title'] is! String && data['title'] != null) throw const FormatException('note');
    if (await db.outbox.hasOps('note', id)) return _Outcome.deferred;
    final existing = await db.notes.byId(id);
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.notes.purge(id);
      return _Outcome.removed;
    }
    if (!force && existing != null && existing.doc.revision == rev) return _Outcome.unchanged; // tiếng vọng của chính mình / đã có bản này
    final folderId = data['folderId'] is String ? data['folderId']! as String : '';
    final folderOk = folderId.isEmpty || (await (db.select(db.folderRows)..where((t) => t.id.equals(folderId))).getSingleOrNull()) != null;
    final wantTags = [for (final t in (data['tagIds'] as List? ?? const [])) if (t is String) t];
    final haveTags = wantTags.isEmpty ? const <String>{} : {for (final r in await (db.select(db.tagRows)..where((t) => t.id.isIn(wantTags))).get()) r.id};
    final doc = documentFromPayload({...data, 'id': id, 'folderId': folderOk ? folderId : ''}, revision: rev);
    final trashed = data['trashedAt'];
    await db.notes.upsert(NoteRecord(
      doc: doc,
      updatedAt: (data['updatedAt'] as DateTime?) ?? DateTime.now().toUtc(),
      pinned: existing?.pinned ?? false, // ghim là của riêng máy này
      colorIndex: data['colorIndex'] is int ? data['colorIndex']! as int : 0,
      icon: data['icon'] is String ? data['icon']! as String : '',
      authorId: existing?.authorId ?? (data['updatedBy'] is String ? data['updatedBy']! as String : ''),
      deletedAt: trashed is DateTime ? trashed.toUtc() : null,
      deletedBy: trashed is DateTime && data['deletedBy'] is String ? data['deletedBy']! as String : '',
      tagIds: [for (final t in wantTags) if (haveTags.contains(t)) t],
    ));
    return _Outcome.applied;
  }

  Future<_Outcome> _folder(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    if (await db.outbox.hasOps('folder', id)) return _Outcome.deferred;
    final existing = (await (db.select(db.folderRows)..where((t) => t.id.equals(id))).getSingleOrNull());
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.folders.delete(id);
      return _Outcome.removed;
    }
    final name = data['name'];
    if (name is! String || name.isEmpty) throw const FormatException('folder');
    final color = data['colorIndex'] is int ? data['colorIndex']! as int : 0;
    final sort = data['sortIndex'];
    if (existing == null) {
      await db.folders.insert(Folder(id: id, name: name, count: 0, colorIndex: color));
    } else if (!force && existing.name == name && existing.colorIndex == color && (sort is! int || existing.position == sort)) {
      return _Outcome.unchanged;
    } else {
      await db.folders.update(id, name: name, colorIndex: color);
    }
    if (sort is int) await (db.update(db.folderRows)..where((t) => t.id.equals(id))).write(FolderRowsCompanion(position: Value(sort)));
    return _Outcome.applied;
  }
}

enum _Outcome { applied, removed, skipped, deferred, unchanged }

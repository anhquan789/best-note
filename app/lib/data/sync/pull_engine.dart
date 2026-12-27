import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;

import '../db/db_health.dart';
import '../db/app_database.dart';
import '../db/note_record.dart';
import '../firebase/doc_store.dart';
import '../firebase/firestore_remote_gateway.dart' show personalWorkspaceId;
import '../meeting/meeting_notes.dart' show EventNoteLink;
import '../models/folder.dart';
import '../models/note_template.dart';
import '../models/tag.dart';
import 'note_merge.dart' show documentFromPayload;
import 'payloads.dart' show eventFromPayload, taskFromPayload;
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
/// Thứ tự kéo theo khóa ngoại: thư mục, thẻ và mẫu trước; rồi ghi chú (mang thẻ, nằm trong thư mục); rồi sự kiện và việc; liên kết sự kiện–ghi chú
/// cuối cùng (cần cả sự kiện lẫn ghi chú; chưa có thì HOÃN và thử lại ở lượt sau, không mất). Mỗi bộ sưu tập: phân trang `(updatedAt, mã tài liệu)`, MỖI TRANG MỘT GIAO DỊCH Drift cùng với việc lưu con trỏ,
/// nên giao diện không thấy trạng thái nửa trang và mất mạng giữa chừng thì lần sau tiếp tục đúng sau trang cuối đã xong.
/// Bản ghi cục bộ còn thao tác trong outbox KHÔNG bị ghi đè: để thao tác đó đẩy lên và để so sánh-và-đặt quyết định.
///
/// Đây là phần "kéo theo con trỏ"; trình lắng nghe thời gian thực (plugin) chỉ là một cách khác để đưa tài liệu tới cùng đường áp dụng này.
class PullEngine {
  PullEngine({required this.db, required this.store, required this.uid, this.pageSize = 200, this.isSyncExcluded, this.workspaceIdOverride});
  final AppDatabase db;
  final DocStore store;
  final String uid;
  final int pageSize;

  /// "Bản ghi này có bị loại khỏi đồng bộ không" (ghi chú đang khóa): không bao giờ bị ghi đè bởi bản từ xa.
  final bool Function(String entity, String id)? isSyncExcluded;

  /// Không gian kéo về: mặc định `p_<uid>`; không gian chung (R3) truyền mã riêng.
  final String? workspaceIdOverride;
  String get _base => 'workspaces/${workspaceIdOverride ?? personalWorkspaceId(uid)}';

  /// Các bộ sưu tập kéo về, theo thứ tự áp dụng.
  static const collections = ['folders', 'tags', 'templates', 'notes', 'events', 'tasks', 'eventNotes'];

  /// Tên thực thể trong outbox của từng bộ sưu tập (liên kết sự kiện–ghi chú dùng khóa riêng nên kiểm thao tác chờ ngay trong [_eventNote]).
  static const _outboxEntity = {'folders': 'folder', 'tags': 'tag', 'templates': 'template', 'notes': 'note', 'events': 'event', 'tasks': 'task'};

  Future<_Outcome> _apply(String entity, DocSnap d, {bool force = false}) => switch (entity) {
        'folders' => _folder(d, force: force),
        'tags' => _tag(d, force: force),
        'templates' => _template(d, force: force),
        'notes' => _note(d, force: force),
        'events' => _event(d, force: force),
        'tasks' => _task(d, force: force),
        'eventNotes' => _eventNote(d, force: force),
        _ => throw ArgumentError(entity),
      };

  Future<PullReport> pull() async {
    var pages = 0, applied = 0, removed = 0, skipped = 0;
    for (final entity in collections) {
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
              final outcome = await _apply(entity, d);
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
            } on Exception catch (e) {
              // Hết chỗ không phải tài liệu hỏng: SQLite đã tự hủy giao dịch, đi tiếp là ghi lẻ và đẩy con trỏ qua bản chưa lưu (Q361).
              if (isDiskFull(e)) rethrow;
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
      final owner = _outboxEntity[entity];
      if (owner != null && await db.outbox.hasOps(owner, id)) continue;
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
          final o = await _apply(entity, DocSnap(path: path, data: data!), force: true);
          if (o == _Outcome.applied) applied++;
          if (o == _Outcome.removed) removed++;
          if (o != _Outcome.deferred && o != _Outcome.skipped) await db.syncDeferred.remove(entity, id);
        } on Exception catch (e) {
          if (isDiskFull(e)) rethrow;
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
    final folderOk = folderId.isEmpty || (await (db.select(db.folderRows)..where((t) => t.id.equals(folderId) & t.workspaceId.equals(db.workspaceId))).getSingleOrNull()) != null;
    final wantTags = [for (final t in (data['tagIds'] as List? ?? const [])) if (t is String) t];
    final haveTags = wantTags.isEmpty ? const <String>{} : {for (final r in await (db.select(db.tagRows)..where((t) => t.id.isIn(wantTags) & t.workspaceId.equals(db.workspaceId))).get()) r.id};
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

  Future<_Outcome> _tag(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    if (await db.outbox.hasOps('tag', id)) return _Outcome.deferred;
    final existing = await (db.select(db.tagRows)..where((t) => t.id.equals(id) & t.workspaceId.equals(db.workspaceId))).getSingleOrNull();
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.tags.delete(id); // khóa ngoại gỡ thẻ khỏi mọi ghi chú
      return _Outcome.removed;
    }
    final name = data['name'];
    if (name is! String || name.isEmpty) throw const FormatException('tag');
    final color = data['colorIndex'] is int ? data['colorIndex']! as int : 0;
    if (existing == null) {
      await db.tags.insert(Tag(id: id, name: name, colorIndex: color, count: 0));
    } else if (!force && existing.name == name && existing.colorIndex == color) {
      return _Outcome.unchanged;
    } else {
      await db.tags.update(id, name: name, colorIndex: color);
    }
    return _Outcome.applied;
  }

  Future<_Outcome> _template(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    if (await db.outbox.hasOps('template', id)) return _Outcome.deferred;
    final existing = await db.templates.byId(id);
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.templates.delete(id);
      return _Outcome.removed;
    }
    final name = data['name'];
    if (name is! String || name.isEmpty) throw const FormatException('template');
    String str(String k) => data[k] is String ? data[k]! as String : '';
    final blocks = [
      for (final b in (data['blocks'] as List? ?? const []))
        if (b is Map) TemplateBlock.fromWire(b),
    ];
    final t = NoteTemplate(id: id, name: name, description: str('description'), icon: str('icon'), colorIndex: data['colorIndex'] is int ? data['colorIndex']! as int : 0, blocks: blocks, custom: true, createdBy: str('createdBy'));
    final index = data['index'] is int ? data['index']! as int : null;
    if (!force && existing != null && existing.name == t.name && existing.description == t.description && existing.icon == t.icon && existing.colorIndex == t.colorIndex && existing.createdBy == t.createdBy && _sameBlocks(existing.blocks, blocks)) return _Outcome.unchanged;
    await db.templates.upsert(t, position: index);
    return _Outcome.applied;
  }

  static bool _sameBlocks(List<TemplateBlock> a, List<TemplateBlock> b) => a.length == b.length && [for (var i = 0; i < a.length; i++) a[i].sameAs(b[i])].every((x) => x);

  Future<_Outcome> _event(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    final rev = data['revision'];
    if (rev is! int || data['title'] is! String) throw const FormatException('event');
    if (await db.outbox.hasOps('event', id)) return _Outcome.deferred;
    final existing = await db.events.byId(id);
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.events.delete(id);
      await db.eventNotes.deleteForEvent(id);
      return _Outcome.removed;
    }
    if (!force && existing != null && existing.revision == rev) return _Outcome.unchanged;
    await db.events.upsert(eventFromPayload({...data, 'id': id}, revision: rev));
    return _Outcome.applied;
  }

  Future<_Outcome> _task(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    final rev = data['revision'];
    if (rev is! int || data['title'] is! String) throw const FormatException('task');
    if (await db.outbox.hasOps('task', id)) return _Outcome.deferred;
    final existing = await db.tasks.byId(id);
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.tasks.delete(id);
      return _Outcome.removed;
    }
    if (!force && existing != null && existing.revision == rev) return _Outcome.unchanged;
    await db.tasks.upsert(taskFromPayload({...data, 'id': id}, revision: rev));
    return _Outcome.applied;
  }

  /// Liên kết sự kiện–ghi chú: khóa (sự kiện, lần xảy ra) lấy từ nội dung tài liệu (mã tài liệu chỉ là bản mã hóa của khóa). Liên kết còn sống cần cả
  /// sự kiện lẫn ghi chú đã có ở máy này; chưa có thì HOÃN (lượt sau thử lại), không bỏ.
  Future<_Outcome> _eventNote(DocSnap d, {bool force = false}) async {
    final data = d.data;
    final eventId = data['eventId'], occ = data['occurrenceUtc'], noteId = data['noteId'];
    if (eventId is! String || eventId.isEmpty || noteId is! String || (occ != null && occ is! String)) throw const FormatException('event_note');
    final occurrence = occ == null ? null : DateTime.parse(occ as String).toUtc();
    final key = '$eventId|${occurrence?.millisecondsSinceEpoch ?? 'series'}';
    if (await db.outbox.hasOps('event_note', key)) return _Outcome.deferred;
    final existing = await db.eventNotes.find(eventId, occurrence);
    if (data['purged'] == true) {
      if (existing == null) return _Outcome.unchanged;
      await db.eventNotes.deleteLink(eventId, occurrence);
      return _Outcome.removed;
    }
    if (noteId.isEmpty) throw const FormatException('event_note');
    if (await db.events.byId(eventId) == null || await db.notes.byId(noteId) == null) return _Outcome.deferred;
    if (!force && existing != null && existing.noteId == noteId) return _Outcome.unchanged;
    await db.eventNotes.upsert(EventNoteLink(eventId: eventId, occurrenceStartUtc: occurrence, noteId: noteId));
    return _Outcome.applied;
  }

  Future<_Outcome> _folder(DocSnap d, {bool force = false}) async {
    final id = d.id, data = d.data;
    if (await db.outbox.hasOps('folder', id)) return _Outcome.deferred;
    final existing = (await (db.select(db.folderRows)..where((t) => t.id.equals(id) & t.workspaceId.equals(db.workspaceId))).getSingleOrNull());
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
    if (sort is int) await (db.update(db.folderRows)..where((t) => t.id.equals(id) & t.workspaceId.equals(db.workspaceId))).write(FolderRowsCompanion(position: Value(sort)));
    return _Outcome.applied;
  }
}

enum _Outcome { applied, removed, skipped, deferred, unchanged }

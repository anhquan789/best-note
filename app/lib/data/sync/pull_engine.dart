import 'package:drift/drift.dart' show BooleanExpressionOperators, GeneratedColumn, Table, TableInfo, Value;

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
import 'payloads.dart' show eventFromPayload, eventNoteKey, taskFromPayload;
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

/// Lượt kéo bị bỏ giữa chừng vì dữ liệu máy của không gian đó vừa bị xóa (rời, bị gỡ).
class PullCancelled implements Exception {
  const PullCancelled();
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
  PullEngine({required this.db, required this.store, required this.uid, this.pageSize = 200, this.isSyncExcluded, this.workspaceIdOverride, this.onData, this.isCancelled});
  final AppDatabase db;
  final DocStore store;
  final String uid;
  final int pageSize;

  /// "Bản ghi này có bị loại khỏi đồng bộ không" (ghi chú đang khóa): không bao giờ bị ghi đè bởi bản từ xa.
  final bool Function(String entity, String id)? isSyncExcluded;

  /// Gọi trong lúc kéo khi có thêm đáng kể dữ liệu đã vào máy, để màn hình đọc lại (Q362).
  final Future<void> Function()? onData;

  /// Hỏi TRONG giao dịch ghi mỗi trang: true thì bỏ trang và ném [PullCancelled].
  final bool Function()? isCancelled;

  void _checkCancelled() {
    if (isCancelled?.call() ?? false) throw const PullCancelled();
  }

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
    // Mốc báo [onData] kế tiếp: tăng gấp đôi, để màn hình thấy dữ liệu sớm mà không đọc lại cả danh sách sau từng trang.
    var nextNotice = pageSize;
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
        if (entity == 'folders' || entity == 'tags') _purgedRefs.addAll([for (final d in page) if (d.data['purged'] == true) d.id]);
        final last = page.last;
        final next = DocCursor(last.data['updatedAt']! as DateTime, last.id);
        await db.transaction(() async {
          _checkCancelled();
          final fresh = await _applyNew(entity, page);
          applied += fresh.length;
          for (final d in page) {
            if (fresh.contains(d.id)) continue;
            try {
              final outcome = await _apply(entity, d);
              switch (outcome) {
                case _Outcome.applied:
                  applied++;
                case _Outcome.partial:
                  applied++;
                  await db.syncDeferred.add(SyncDeferredDao.noteRefs, d.id);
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
        if (onData != null && applied + removed >= nextNotice) {
          nextNotice = 2 * (applied + removed);
          await onData!();
        }
        if (page.length < pageSize) break;
      }
    }
    return PullReport(pages: pages, applied: applied, removed: removed, skipped: skipped);
  }

  /// Đường nhanh cho tài liệu HOÀN TOÀN MỚI của một trang (máy mới kéo lần đầu, Q362): chưa có ở không gian nào, không có thao tác chờ,
  /// không bị xóa và đọc được thì ghi cả lô. Trả mã tài liệu đã ghi; mọi trường hợp khác đi đường từng mục như cũ.
  Future<Set<String>> _applyNew(String entity, List<DocSnap> page) async {
    final docs = [for (final d in page) if (d.data['purged'] != true) d];
    if (docs.isEmpty) return const {};
    try {
      // Giao dịch con: lô hỏng (ví dụ một tài liệu làm vỡ ràng buộc) thì hoàn lại riêng lô này rồi ghi từng mục.
      final done = await db.transaction(() => switch (entity) {
            'notes' => _newNotes(docs),
            'events' => _newRevisioned(docs, 'event', db.eventRows, db.eventRows.id, (d, rev) => eventFromPayload({...d.data, 'id': d.id}, revision: rev), db.events.insertAll),
            'tasks' => _newRevisioned(docs, 'task', db.taskRows, db.taskRows.id, (d, rev) => taskFromPayload({...d.data, 'id': d.id}, revision: rev), db.tasks.insertAll),
            'eventNotes' => _newLinks(docs),
            _ => Future.value(<String>{}),
          });
      if (done.isNotEmpty) await db.syncDeferred.removeAll(entity, done.toList());
      return done;
    } on Exception catch (e) {
      // Hết chỗ: SQLite đã hủy cả giao dịch của trang, ghi từng mục tiếp là ghi lẻ ngoài giao dịch.
      if (isDiskFull(e)) rethrow;
      return const {};
    }
  }

  /// Mã (trong [ids]) đã có trong bảng, ở BẤT KỲ không gian nào: trùng với không gian khác phải đi đường từng mục để bị từ chối đúng cách.
  Future<Set<String>> _known(TableInfo<Table, dynamic> table, GeneratedColumn<String> column, List<String> ids) async => {
        for (final r in await (db.selectOnly(table)
              ..addColumns([column])
              ..where(column.isIn(ids)))
            .get())
          r.read(column)!,
      };

  Future<Set<String>> _pending(String entity, List<String> ids) async => {
        for (final r in await (db.select(db.outboxRows)..where((t) => t.workspaceId.equals(db.workspaceId) & t.entity.equals(entity) & t.entityId.isIn(ids))).get()) r.entityId,
      };

  Future<Set<String>> _newNotes(List<DocSnap> docs) async {
    final ids = [for (final d in docs) d.id];
    final taken = {...await _known(db.noteRows, db.noteRows.id, ids), ...await _pending('note', ids)};
    final wantFolders = {for (final d in docs) if (d.data['folderId'] case final String f when f.isNotEmpty) f};
    final wantTags = {for (final d in docs) if (d.data['tagIds'] case final List<Object?> l) ...l.whereType<String>()};
    final folders = {for (final r in await (db.select(db.folderRows)..where((t) => t.id.isIn(wantFolders) & t.workspaceId.equals(db.workspaceId))).get()) r.id};
    final tags = {for (final r in await (db.select(db.tagRows)..where((t) => t.id.isIn(wantTags) & t.workspaceId.equals(db.workspaceId))).get()) r.id};
    final records = <NoteRecord>[];
    for (final d in docs) {
      final data = d.data, rev = data['revision'];
      if (taken.contains(d.id) || (isSyncExcluded?.call('note', d.id) ?? false) || rev is! int || data['title'] is! String && data['title'] != null) continue;
      if (_missingRefs(data, folders, tags)) continue; // đường từng mục ghi và nhớ tải lại
      try {
        records.add(_noteRecord(d.id, data, rev, existing: null, folderIds: folders, tagIds: tags));
      } catch (_) {
        // tài liệu hỏng: đường từng mục đếm nó là bị bỏ qua
      }
    }
    await db.notes.insertAll(records);
    return {for (final r in records) r.id};
  }

  Future<Set<String>> _newRevisioned<T>(List<DocSnap> docs, String entity, TableInfo<Table, dynamic> table, GeneratedColumn<String> column, T Function(DocSnap d, int revision) parse, Future<void> Function(List<T>) insert) async {
    final ids = [for (final d in docs) d.id];
    final taken = {...await _known(table, column, ids), ...await _pending(entity, ids)};
    final items = <T>[];
    final done = <String>{};
    for (final d in docs) {
      final rev = d.data['revision'];
      if (taken.contains(d.id) || rev is! int || d.data['title'] is! String) continue;
      try {
        items.add(parse(d, rev));
        done.add(d.id);
      } catch (_) {}
    }
    await insert(items);
    return done;
  }

  Future<Set<String>> _newLinks(List<DocSnap> docs) async {
    final links = <String, ({String doc, EventNoteLink link})>{};
    final repeated = <String>{}; // hai tài liệu cùng khóa: để đường từng mục ghi theo thứ tự, bản sau thắng
    for (final d in docs) {
      final eventId = d.data['eventId'], occ = d.data['occurrenceUtc'], noteId = d.data['noteId'];
      if (eventId is! String || eventId.isEmpty || noteId is! String || noteId.isEmpty || (occ != null && occ is! String)) continue;
      final at = occ == null ? null : DateTime.tryParse(occ as String)?.toUtc();
      if (occ != null && at == null) continue;
      final link = EventNoteLink(eventId: eventId, occurrenceStartUtc: at, noteId: noteId);
      final key = eventNoteKey(link);
      if (links.containsKey(key)) repeated.add(key);
      links[key] = (doc: d.id, link: link);
    }
    links.removeWhere((key, _) => repeated.contains(key));
    if (links.isEmpty) return const {};
    final eventIds = [for (final x in links.values) x.link.eventId];
    final noteIds = [for (final x in links.values) x.link.noteId];
    final events = {for (final r in await (db.select(db.eventRows)..where((t) => t.id.isIn(eventIds) & t.workspaceId.equals(db.workspaceId))).get()) r.id};
    final notes = {for (final r in await (db.selectOnly(db.noteRows)..addColumns([db.noteRows.id])..where(db.noteRows.id.isIn(noteIds) & db.noteRows.workspaceId.equals(db.workspaceId))).get()) r.read(db.noteRows.id)!};
    final linked = await _known(db.eventNoteRows, db.eventNoteRows.eventId, eventIds);
    final pending = await _pending('event_note', links.keys.toList());
    final ready = [
      for (final e in links.entries)
        if (!pending.contains(e.key) && !linked.contains(e.value.link.eventId) && events.contains(e.value.link.eventId) && notes.contains(e.value.link.noteId)) e.value,
    ];
    await db.eventNotes.upsertAll([for (final x in ready) x.link]);
    return {for (final x in ready) x.doc};
  }

  NoteRecord _noteRecord(String id, Map<String, Object?> data, int rev, {required NoteRecord? existing, required Set<String> folderIds, required Set<String> tagIds}) {
    final folderId = data['folderId'] is String ? data['folderId']! as String : '';
    final wantTags = [for (final t in (data['tagIds'] as List? ?? const [])) if (t is String) t];
    final doc = documentFromPayload({...data, 'id': id, 'folderId': folderIds.contains(folderId) ? folderId : ''}, revision: rev);
    final trashed = data['trashedAt'];
    return NoteRecord(
      doc: doc,
      updatedAt: (data['updatedAt'] as DateTime?) ?? DateTime.now().toUtc(),
      pinned: existing?.pinned ?? false, // ghim là của riêng máy này
      colorIndex: data['colorIndex'] is int ? data['colorIndex']! as int : 0,
      icon: data['icon'] is String ? data['icon']! as String : '',
      authorId: existing?.authorId ?? (data['updatedBy'] is String ? data['updatedBy']! as String : ''),
      deletedAt: trashed is DateTime ? trashed.toUtc() : null,
      deletedBy: trashed is DateTime && data['deletedBy'] is String ? data['deletedBy']! as String : '',
      tagIds: [for (final t in wantTags) if (tagIds.contains(t)) t],
    );
  }

  /// Thử lại các tài liệu đã bị bỏ qua vì thao tác chờ: hết thao tác thì áp dụng bản từ xa HIỆN CÓ (đọc trực tiếp, không phụ thuộc con trỏ).
  /// Tài liệu không còn trên máy chủ thì quên; mất mạng thì giữ nguyên danh sách và báo [RemoteUnavailable].
  Future<({int applied, int removed})> _retryDeferred(String entity) async {
    var applied = 0, removed = 0;
    final waiting = [
      for (final key in [entity, if (entity == 'notes') SyncDeferredDao.noteRefs])
        for (final id in await db.syncDeferred.all(key)) (key, id),
    ];
    for (final (key, id) in waiting) {
      final owner = _outboxEntity[entity];
      if (owner != null && await db.outbox.hasOps(owner, id)) continue;
      final path = '$_base/$entity/$id';
      Map<String, Object?>? data;
      try {
        data = await store.get(path);
        // Liên kết chờ một ghi chú, sự kiện đã xóa hẳn thì không bao giờ gắn được: coi như đã gỡ, không đọc lại ở mọi lượt sau.
        if (entity == 'eventNotes' && data != null && data['purged'] != true && await _linkIsDead(data)) data = {...data, 'purged': true};
      } on DocUnavailable {
        throw const RemoteUnavailable();
      }
      if (data == null) {
        await db.syncDeferred.remove(key, id);
        continue;
      }
      await db.transaction(() async {
        _checkCancelled();
        try {
          final o = await _apply(entity, DocSnap(path: path, data: data!), force: true);
          if (o == _Outcome.applied || o == _Outcome.partial) applied++;
          if (o == _Outcome.partial) {
            // Lại có bản mới hơn mà vẫn thiếu: nhớ tiếp cho lượt sau.
            await db.syncDeferred.add(SyncDeferredDao.noteRefs, id);
            if (key != SyncDeferredDao.noteRefs) await db.syncDeferred.remove(key, id);
            return;
          }
          if (o == _Outcome.removed) removed++;
          if (o != _Outcome.deferred && o != _Outcome.skipped) await db.syncDeferred.remove(key, id);
        } on Exception catch (e) {
          if (isDiskFull(e)) rethrow;
          await db.syncDeferred.remove(key, id); // tài liệu hỏng: không thử lại mãi
        }
      });
    }
    return (applied: applied, removed: removed);
  }

  /// Đầu liên kết không có ở máy này VÀ máy chủ ghi là đã xóa hẳn. Máy chủ chưa có tài liệu thì có thể sắp tới nên vẫn chờ.
  Future<bool> _linkIsDead(Map<String, Object?> link) async {
    Future<bool> purged(String path) async => (await store.get(path))?['purged'] == true;
    final eventId = link['eventId'], noteId = link['noteId'];
    if (eventId is! String || eventId.isEmpty || noteId is! String || noteId.isEmpty) return false;
    return await db.notes.byId(noteId) == null && await purged('$_base/notes/$noteId') || await db.events.byId(eventId) == null && await purged('$_base/events/$eventId');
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
      // Máy khác xóa hẳn khi chưa biết liên kết vừa gắn ở máy này thì không gỡ giúp được.
      await db.eventNotes.deleteForNote(id);
      if (existing == null) return _Outcome.unchanged;
      await db.notes.purge(id);
      return _Outcome.removed;
    }
    if (!force && existing != null && existing.doc.revision == rev) return _Outcome.unchanged; // tiếng vọng của chính mình / đã có bản này
    final folderId = data['folderId'] is String ? data['folderId']! as String : '';
    final folderOk = folderId.isNotEmpty && (await (db.select(db.folderRows)..where((t) => t.id.equals(folderId) & t.workspaceId.equals(db.workspaceId))).getSingleOrNull()) != null;
    final wantTags = [for (final t in (data['tagIds'] as List? ?? const [])) if (t is String) t];
    final haveTags = wantTags.isEmpty ? const <String>{} : {for (final r in await (db.select(db.tagRows)..where((t) => t.id.isIn(wantTags) & t.workspaceId.equals(db.workspaceId))).get()) r.id};
    await db.notes.upsert(_noteRecord(id, data, rev, existing: existing, folderIds: {if (folderOk) folderId}, tagIds: haveTags));
    // Thẻ, thư mục tạo trên máy khác giữa lúc kéo: ghi chú giữ số revision này nên không nhớ thì không bao giờ gắn lại (Q370).
    // Mỗi bản chỉ tải lại một lần: tham chiếu tới thứ đã xóa thật thì thôi.
    return (!force || existing?.doc.revision != rev) && _missingRefs(data, {if (folderOk) folderId}, haveTags) ? _Outcome.partial : _Outcome.applied;
  }

  /// Thư mục, thẻ mà lượt kéo này thấy đã xóa hẳn: ghi chú còn trỏ tới chúng thì không cần chờ (máy mới kéo lần đầu khỏi đọc lại từng ghi chú).
  final _purgedRefs = <String>{};

  bool _missingRefs(Map<String, Object?> data, Set<String> folders, Set<String> tags) {
    bool missing(Object? id, Set<String> have) => id is String && id.isNotEmpty && !have.contains(id) && !_purgedRefs.contains(id);
    final wanted = data['tagIds'];
    return missing(data['folderId'], folders) || wanted is List && wanted.any((t) => missing(t, tags));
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
    final shown = await _tagName(id, name);
    if (existing == null) {
      await db.tags.insert(Tag(id: id, name: shown, colorIndex: color, count: 0));
    } else if (!force && existing.name == shown && existing.colorIndex == color) {
      return _Outcome.unchanged;
    } else {
      await db.tags.update(id, name: shown, colorIndex: color);
      if (existing.name != shown) await db.tags.releaseName(existing.name);
    }
    return _Outcome.applied;
  }

  /// Tên để lưu cho thẻ [id] có tên [name] trên máy chủ. Trên máy tên thẻ là duy nhất, mà hai máy có thể cùng tạo một tên khi chưa đồng bộ:
  /// giữ cả hai (bỏ một là ghi chú mất thẻ), thẻ có mã nhỏ hơn giữ tên gốc, thẻ kia kèm đuôi lấy từ mã nên máy nào cũng ra như nhau.
  /// Đuôi chỉ là cách hiện trên máy, không gửi đi (Q370).
  Future<String> _tagName(String id, String name) async {
    Future<TagRow?> holder(String n) => (db.select(db.tagRows)..where((t) => t.workspaceId.equals(db.workspaceId) & t.name.equals(n) & t.id.equals(id).not())).getSingleOrNull();
    final other = await holder(name);
    if (other == null) return name;
    // Tên kèm đuôi có thể cũng đã có người dùng: lấy đuôi dài thêm tới khi trống, không thì chèn vỡ ràng buộc và thẻ bị bỏ qua.
    Future<String> suffixed(String of) async {
      for (var n = 4;; n += 4) {
        final candidate = TagsDao.suffixed(name, of, n);
        final taken = await (db.select(db.tagRows)..where((t) => t.workspaceId.equals(db.workspaceId) & t.name.equals(candidate) & t.id.equals(of).not())).getSingleOrNull();
        if (taken == null || of.length <= n) return candidate;
      }
    }

    if (other.id.compareTo(id) < 0) return suffixed(id);
    await db.tags.update(other.id, name: await suffixed(other.id));
    return name;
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

/// [partial]: đã ghi nhưng thiếu thẻ hay thư mục chưa kéo về, lượt sau tải lại.
enum _Outcome { applied, partial, removed, skipped, deferred, unchanged }

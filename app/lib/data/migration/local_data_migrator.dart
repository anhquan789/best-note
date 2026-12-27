import 'dart:ui' show Locale;

import '../db/db_health.dart';
import '../../l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Variable;

import '../db/app_database.dart';
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../meeting/meeting_notes.dart';
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/note_attachment.dart';
import '../models/note_template.dart';
import '../models/tag.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
import 'local_migration_store.dart';

/// Tiến độ một lô: [stage] (folders, tags, templates, notes, events, eventNotes, tasks), [done]/[total] bản ghi của chặng đó đã xử lý.
class LocalMigrationProgress {
  const LocalMigrationProgress(this.stage, this.done, this.total);
  final String stage;
  final int done, total;
}

/// Gọi sau mỗi lô đã cam kết; ném lỗi ở đây = ngắt lượt (test giả lập tắt app).
typedef LocalMigrationHook = Future<void> Function(LocalMigrationProgress progress);

/// Số liệu để hỏi người dùng trước khi đưa: ghi chú (kể cả khóa, không tính thùng rác), việc, sự kiện.
class LocalMigrationPreview {
  const LocalMigrationPreview(this.notes, this.tasks, this.events);
  final int notes, tasks, events;
}

class LocalMigrationReport {
  int folders = 0, tags = 0, templates = 0, notes = 0, events = 0, tasks = 0, eventNotes = 0, attachments = 0;

  /// Ghi chú đang khóa: được SAO sang DB tài khoản dạng "chỉ ở máy này" (không vào outbox, không đồng bộ; không tính trong [notes]).
  final lockedNoteIds = <String>[];

  /// Ghi chú trong thùng rác: không sang (vẫn ở DB `local`).
  int trashedNotes = 0;

  /// Bản ghi đã có sẵn ở tài khoản (mã trùng) nên bỏ qua, không ghi đè.
  int skippedExisting = 0;

  /// Bản ghi đọc không được, dạng `entity:id`.
  final broken = <String>[];

  /// Đã chạy hết mọi chặng (không bị ngắt).
  bool complete = false;

  /// Dừng giữa chừng vì hạn mức/hàng đợi gửi đầy (xem `pauseWhen`); chạy lại sẽ tiếp, không nhân đôi.
  bool paused = false;

  bool get isEmpty => folders + tags + templates + notes + events + tasks + eventNotes + attachments + trashedNotes + lockedNoteIds.length + skippedExisting + broken.length == 0;
}

/// Ảnh chụp trạng thái cho màn Cài đặt "Dữ liệu trên máy này": [state] null = chưa đưa (hoặc dấu thuộc tài khoản khác); [undoDaysLeft] làm tròn lên.
class LocalDataStatus {
  const LocalDataStatus({required this.preview, required this.state, required this.canUndo, required this.undoDaysLeft});
  final LocalMigrationPreview preview;
  final LocalMigrationState? state;
  final bool canUndo;
  final int undoDaysLeft;
}

/// Hàng đợi gửi đã đầy (từ [limit] thao tác chờ trở lên): dùng làm `pauseWhen` để đưa theo lô nhỏ và không dồn hạn mức ngày của máy chủ (MIGRATION-DESIGN §3.5).
///
/// Chỉ dừng khi đồng bộ đang chạy ([syncing]): đồng bộ tắt/chưa đủ điều kiện thì hàng đợi không bao giờ vơi, dừng chỉ làm kẹt (MIGRATION-DESIGN 3.6: bản ghi cứ vào outbox và chờ).
Future<bool> outboxBacklogFull(AppDatabase db, {int limit = 400, bool syncing = true}) async => syncing && (await db.outbox.counts()).pending >= limit;

/// Kết quả hoàn tác: [removed] bản ghi đã gỡ, [keptEdited] bản ghi giữ lại vì người dùng đã sửa sau khi đưa (hoặc còn được dùng).
class LocalMigrationUndoReport {
  int removed = 0, keptEdited = 0;
}

class _Paused implements Exception {
  const _Paused();
}

/// Đưa dữ liệu của DB `local` (tạo khi chưa đăng nhập) vào DB của tài khoản [uid] (MIGRATION-DESIGN phương án A, lát M1).
///
/// Ghi qua DAO + [OutboxRecorder] của DB tài khoản đúng như repository làm, nên bản ghi vào Drift VÀ hàng đợi gửi (đồng bộ tắt thì chờ trong outbox).
/// Giữ nguyên mã (chạy lại không nhân đôi, liên kết không phải ánh xạ lại); bản đã có ở tài khoản không bị ghi đè; DB `local` KHÔNG bị sửa/xóa.
/// Ghi chú khóa được sao sang tài khoản nhưng KHÔNG vào outbox (chỉ ở máy này); ghi chú trong thùng rác ở lại `local`.
class LocalDataMigrator {
  LocalDataMigrator({
    required this.source,
    required this.target,
    required this.uid,
    required this.outbox,
    required this.isLocked,
    required this.store,
    this.batchSize = 50,
    this.onBatch,
    this.pauseWhen,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AppDatabase source, target;
  final String uid;
  final OutboxRecorder outbox;
  final bool Function(String noteId) isLocked;
  final LocalMigrationStore store;
  final int batchSize;
  final LocalMigrationHook? onBatch;

  /// Hỏi TRƯỚC mỗi lô: true = dừng (hàng đợi gửi đầy / máy chủ báo hết hạn mức). Lượt đưa ghi `paused` rồi trả về, lần sau tiếp.
  final Future<bool> Function()? pauseWhen;
  final DateTime Function() _now;
  LocalMigrationHook? _onProgress;
  var _ledger = <String>[];

  /// Hoàn tác được trong số ngày này kể từ lúc đưa xong (chốt MIGRATION-DESIGN §7.5).
  static const undoDays = 7;

  static const _localAuthor = 'local';
  String _who(String s) => s == _localAuthor ? uid : s;

  /// Người tạo mẫu trên máy: rỗng (chưa đăng nhập), hoặc chữ giao diện mà bản trước Q281 đã ghi nhầm, đều là của người đang đưa dữ liệu vào.
  static final _legacyCreators = {'', for (final code in const ['vi', 'en', 'ja']) lookupAppLocalizations(Locale(code)).commentsMe};
  String _creator(String s) => _legacyCreators.contains(s) ? uid : _who(s);

  /// Số bản ghi của `local` và mốc sửa mới nhất của ghi chú: "dáng" dùng để biết sau này có gì mới.
  Future<(int, int)> _stamp() async {
    final w = [Variable<String>(source.workspaceId)];
    var count = 0;
    for (final t in ['folders', 'tags', 'templates', 'notes', 'events', 'tasks']) {
      count += (await source.customSelect('SELECT COUNT(*) AS c FROM $t WHERE workspace_id = ?', variables: w).getSingle()).read<int>('c');
    }
    final newest = (await source.customSelect('SELECT MAX(updated_at) AS m FROM notes WHERE workspace_id = ?', variables: w).getSingle()).read<int?>('m') ?? 0;
    return (count, newest);
  }

  /// Có nên hỏi "Đưa dữ liệu trên máy này vào tài khoản?" không: `local` có dữ liệu và (chưa từng xử lý, hoặc đã xử lý cho CHÍNH tài khoản này
  /// mà `local` có bản ghi mới). Đã xử lý cho tài khoản khác thì không hỏi (dữ liệu `local` có thể là của người khác dùng chung máy).
  Future<bool> shouldPrompt() async {
    final (count, newest) = await _stamp();
    if (count == 0) return false;
    final mark = await store.read();
    if (mark == null) return true;
    if (mark.uidHash != hashUid(uid)) return false;
    if (mark.state == LocalMigrationState.inProgress || mark.state == LocalMigrationState.paused) return true; // lượt dở (bị ngắt/dừng vì hạn mức): hỏi để tiếp tục
    return count > mark.sourceCount || newest > mark.sourceNewestMs;
  }

  /// Số liệu hiện có trong `local` để hiện ở hộp hỏi.
  Future<LocalMigrationPreview> preview() async {
    Future<int> n(String table, [String where = '']) async =>
        (await source.customSelect('SELECT COUNT(*) AS c FROM $table WHERE workspace_id = ? $where', variables: [Variable<String>(source.workspaceId)]).getSingle()).read<int>('c');
    return LocalMigrationPreview(await n('notes', 'AND deleted_at IS NULL'), await n('tasks'), await n('events'));
  }

  /// "Không đưa": ghi dấu đã xử lý cho tài khoản này (không hỏi lại tới khi `local` có bản ghi mới). Không đụng DB `local`.
  Future<void> decline() async {
    final (count, newest) = await _stamp();
    await store.write(LocalMigrationMark(uidHash: hashUid(uid), state: LocalMigrationState.declined, sourceCount: count, sourceNewestMs: newest, doneAtMs: _now().toUtc().millisecondsSinceEpoch));
  }

  /// [onProgress] nhận cùng tiến độ với `onBatch` của hàm dựng (dùng cho giao diện); ném lỗi ở đây cũng ngắt lượt.
  Future<LocalMigrationReport> run({LocalMigrationHook? onProgress}) async {
    _onProgress = onProgress;
    final r = LocalMigrationReport();
    final (count, newest) = await _stamp();
    final h = hashUid(uid);
    final before = await store.read();
    final resuming = before != null && before.uidHash == h && (before.state == LocalMigrationState.inProgress || before.state == LocalMigrationState.paused);
    _ledger = resuming ? [...await store.readLedger()] : <String>[];
    await store.writeLedger(_ledger);
    await store.write(LocalMigrationMark(uidHash: h, state: LocalMigrationState.inProgress, sourceCount: count, sourceNewestMs: newest, doneAtMs: null));

    try {
      await _folders(r);
      await _tags(r);
      await _templates(r);
      final migratedNotes = await _notes(r);
      await _events(r);
      await _eventNotes(r, migratedNotes);
      await _tasks(r);
      await _attachments(r, {...migratedNotes, ...r.lockedNoteIds});
    } on _Paused {
      r.paused = true;
      await store.write(LocalMigrationMark(uidHash: h, state: LocalMigrationState.paused, sourceCount: count, sourceNewestMs: newest, doneAtMs: null));
      return r;
    }

    r.complete = true;
    await store.write(LocalMigrationMark(uidHash: h, state: LocalMigrationState.done, sourceCount: count, sourceNewestMs: newest, doneAtMs: _now().toUtc().millisecondsSinceEpoch));
    return r;
  }

  Future<LocalDataStatus> status() async {
    final mark = await store.read();
    final mine = mark != null && mark.uidHash == hashUid(uid);
    final undo = await canUndo();
    var left = 0;
    if (undo) {
      final age = _now().toUtc().millisecondsSinceEpoch - mark!.doneAtMs!;
      left = ((const Duration(days: undoDays).inMilliseconds - age) / Duration.millisecondsPerDay).ceil();
    }
    return LocalDataStatus(preview: await preview(), state: !mine || mark.state == LocalMigrationState.declined ? null : mark.state, canUndo: undo, undoDaysLeft: left);
  }

  void _made(String entity, String id) {
    final k = '$entity:$id';
    if (!_ledger.contains(k)) _ledger.add(k);
  }

  /// Còn hoàn tác được không: lượt đưa của CHÍNH tài khoản này đã xong, chưa quá [undoDays] ngày, và sổ còn bản ghi.
  Future<bool> canUndo() async {
    final mark = await store.read();
    if (mark == null || mark.uidHash != hashUid(uid) || mark.state != LocalMigrationState.done || mark.doneAtMs == null) return false;
    final age = _now().toUtc().millisecondsSinceEpoch - mark.doneAtMs!;
    if (age >= const Duration(days: undoDays).inMilliseconds) return false;
    return (await store.readLedger()).isNotEmpty;
  }

  /// Hoàn tác: gỡ khỏi tài khoản các bản ghi do lượt đưa tạo mà người dùng CHƯA sửa (revision còn 1; thư mục/thẻ/mẫu còn nguyên tên, không còn ghi chú nào ngoài
  /// lượt này dùng). Bản đã gửi lên máy chủ thì xếp lệnh xóa; chưa gửi thì hủy thao tác tạo. DB `local` không bị đụng. Xong thì ghi dấu "đã xử lý" (không hỏi lại ngay).
  Future<LocalMigrationUndoReport> undo() async {
    final r = LocalMigrationUndoReport();
    if (!await canUndo()) return r;
    final ids = <String, List<String>>{};
    for (final e in await store.readLedger()) {
      final k = e.indexOf(':');
      if (k > 0) (ids[e.substring(0, k)] ??= []).add(e.substring(k + 1));
    }
    final removedNotes = <String>{};
    await target.transaction(() async {
      for (final id in ids['task'] ?? const <String>[]) {
        final t = await target.tasks.byId(id);
        if (t == null) continue;
        if (t.revision != 1) {
          r.keptEdited++;
          continue;
        }
        await target.tasks.delete(id);
        await _forget('task', id, 1);
        r.removed++;
      }
      for (final id in ids['event'] ?? const <String>[]) {
        final e = await target.events.byId(id);
        if (e == null) continue;
        if (e.revision != 1) {
          r.keptEdited++;
          continue;
        }
        await _dropLinks(await target.eventNotes.forEvent(id));
        await target.events.delete(id);
        await _forget('event', id, 1);
        r.removed++;
      }
      for (final id in ids['note'] ?? const <String>[]) {
        final n = await target.notes.byId(id);
        if (n == null) continue;
        if (n.doc.revision != 1) {
          r.keptEdited++;
          continue;
        }
        final mine = {for (final e in ids['attachment'] ?? const <String>[]) e};
        if ((await target.attachments.forNote(id)).any((a) => !mine.contains(a.id))) {
          r.keptEdited++; // người dùng đã đính kèm tệp sau khi đưa: giữ ghi chú và tệp
          continue;
        }
        await _dropLinks(await target.eventNotes.forNote(id));
        await target.attachments.deleteForNote(id);
        await target.notes.purge(id);
        await _forget('note', id, 1, send: !isLocked(id));
        removedNotes.add(id);
        r.removed++;
      }
      final left = await target.notes.listActive();
      for (final id in ids['folder'] ?? const <String>[]) {
        final mine = (await target.folders.all()).where((f) => f.id == id).firstOrNull;
        if (mine == null) continue;
        final orig = (await source.folders.all()).where((f) => f.id == id).firstOrNull;
        final unchanged = orig != null && orig.name == mine.name && orig.colorIndex == mine.colorIndex;
        if (!unchanged || left.any((n) => n.doc.folderId == id)) {
          r.keptEdited++;
          continue;
        }
        await target.folders.delete(id);
        await _forget('folder', id, -1);
        r.removed++;
      }
      for (final id in ids['tag'] ?? const <String>[]) {
        final mine = (await target.tags.all()).where((t) => t.id == id).firstOrNull;
        if (mine == null) continue;
        final orig = (await source.tags.all()).where((t) => t.id == id).firstOrNull;
        final unchanged = orig != null && orig.name == mine.name && orig.colorIndex == mine.colorIndex;
        if (!unchanged || left.any((n) => n.tagIds.contains(id))) {
          r.keptEdited++;
          continue;
        }
        await target.tags.delete(id);
        await _forget('tag', id, -1);
        r.removed++;
      }
      for (final id in ids['template'] ?? const <String>[]) {
        final mine = await target.templates.byId(id);
        if (mine == null) continue;
        final orig = await source.templates.byId(id);
        if (orig == null || orig.name != mine.name || orig.description != mine.description || orig.blocks.length != mine.blocks.length) {
          r.keptEdited++;
          continue;
        }
        await target.templates.delete(id);
        await _forget('template', id, -1);
        r.removed++;
      }
    });
    final (count, newest) = await _stamp();
    await store.writeLedger(const []);
    await store.write(LocalMigrationMark(uidHash: hashUid(uid), state: LocalMigrationState.declined, sourceCount: count, sourceNewestMs: newest, doneAtMs: _now().toUtc().millisecondsSinceEpoch));
    return r;
  }

  Future<void> _dropLinks(List<EventNoteLink> links) async {
    for (final l in links) {
      await target.eventNotes.deleteLink(l.eventId, l.occurrenceStartUtc);
      await _forget('event_note', eventNoteKey(l), -1);
    }
  }

  /// Bản chưa gửi (còn thao tác tạo chờ) thì hủy thao tác; đã gửi thì xếp lệnh xóa. [send] false: bản chỉ ở máy này (ghi chú khóa), không có gì để xóa ở máy chủ.
  Future<void> _forget(String entity, String id, int baseRevision, {bool send = true}) async {
    if (await target.outbox.hasUnsentCreate(entity, id)) {
      await target.outbox.removeForEntity(entity, id);
    } else if (send) {
      await outbox.record(entity: entity, entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: baseRevision);
    }
  }

  /// Chia [items] thành lô; mỗi lô một giao dịch trên DB tài khoản, rồi báo tiến độ.
  Future<void> _batches<T>(String stage, List<T> items, Future<void> Function(T item) each) async {
    for (var i = 0; i < items.length; i += batchSize) {
      if (await pauseWhen?.call() ?? false) throw const _Paused();
      final chunk = items.skip(i).take(batchSize).toList();
      await target.transaction(() async {
        for (final it in chunk) {
          await each(it);
        }
      });
      await store.writeLedger(_ledger);
      final p = LocalMigrationProgress(stage, i + chunk.length, items.length);
      await onBatch?.call(p);
      await _onProgress?.call(p);
    }
  }

  Future<List<String>> _ids(String table, {String where = '', String order = 'rowid'}) async => [
        for (final row in await source.customSelect('SELECT id FROM $table WHERE workspace_id = ? $where ORDER BY $order', variables: [Variable<String>(source.workspaceId)]).get()) row.read<String>('id'),
      ];

  Future<void> _folders(LocalMigrationReport r) async {
    List<Folder> all;
    try {
      all = await source.folders.all();
    } catch (e) {
      if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
      r.broken.add('folder:*');
      return;
    }
    final have = {for (final f in await target.folders.all()) f.id};
    await _batches('folders', all, (f) async {
      if (have.contains(f.id)) {
        r.skippedExisting++;
        return;
      }
      await target.folders.insert(f);
      await outbox.record(entity: 'folder', entityId: f.id, kind: OutboxKind.create, payload: folderPayload(f), baseRevision: -1);
      _made('folder', f.id);
      r.folders++;
    });
  }

  Future<void> _tags(LocalMigrationReport r) async {
    List<Tag> all;
    try {
      all = await source.tags.all();
    } catch (e) {
      if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
      r.broken.add('tag:*');
      return;
    }
    final have = {for (final t in await target.tags.all()) t.id};
    final names = {for (final t in await target.tags.all()) t.name};
    await _batches('tags', all, (t) async {
      if (have.contains(t.id) || names.contains(t.name)) {
        r.skippedExisting++;
        return;
      }
      await target.tags.insert(t);
      await outbox.record(entity: 'tag', entityId: t.id, kind: OutboxKind.create, payload: tagPayload(t), baseRevision: -1);
      _made('tag', t.id);
      r.tags++;
    });
  }

  Future<void> _templates(LocalMigrationReport r) async {
    List<NoteTemplate> all;
    try {
      all = await source.templates.all();
    } catch (e) {
      if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
      r.broken.add('template:*');
      return;
    }
    final have = {for (final t in await target.templates.all()) t.id};
    await _batches('templates', all, (t) async {
      if (have.contains(t.id)) {
        r.skippedExisting++;
        return;
      }
      final mine = NoteTemplate(id: t.id, name: t.name, description: t.description, icon: t.icon, colorIndex: t.colorIndex, blocks: t.blocks, custom: t.custom, createdBy: _creator(t.createdBy));
      await target.templates.insert(mine);
      await outbox.record(entity: 'template', entityId: mine.id, kind: OutboxKind.create, payload: templatePayload(mine), baseRevision: -1);
      _made('template', mine.id);
      r.templates++;
    });
  }

  /// Trả về tập mã ghi chú CÓ ở tài khoản sau lượt này (vừa đưa hoặc đã có), để các liên kết chỉ trỏ vào ghi chú có thật.
  Future<Set<String>> _notes(LocalMigrationReport r) async {
    final ids = await _ids('notes', order: 'updated_at, id');
    final trashed = {
      for (final row in await source.customSelect('SELECT id FROM notes WHERE workspace_id = ? AND deleted_at IS NOT NULL', variables: [Variable<String>(source.workspaceId)]).get()) row.read<String>('id'),
    };
    final work = <String>[], lockedIds = <String>[];
    for (final id in ids) {
      if (trashed.contains(id)) {
        r.trashedNotes++;
      } else if (isLocked(id)) {
        lockedIds.add(id);
      } else {
        work.add(id);
      }
    }
    final folderIds = {for (final f in await target.folders.all()) f.id};
    final tagIds = {for (final t in await target.tags.all()) t.id};
    final present = <String>{};
    await _batches('notes', work, (id) async {
      if (await target.notes.byId(id) != null) {
        present.add(id);
        r.skippedExisting++;
        return;
      }
      NoteRecord? rec;
      try {
        rec = await source.notes.byId(id);
      } catch (e) {
        if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
        r.broken.add('note:$id');
        return;
      }
      if (rec == null) return;
      final doc = rec.doc.copyWith(revision: 1, folderId: folderIds.contains(rec.doc.folderId) ? rec.doc.folderId : '');
      final tags = [for (final t in rec.tagIds) if (tagIds.contains(t)) t];
      await target.notes.insert(NoteRecord(doc: doc, updatedAt: rec.updatedAt, pinned: rec.pinned, colorIndex: rec.colorIndex, icon: rec.icon, authorId: _who(rec.authorId), tagIds: tags));
      // Thẻ, màu, biểu tượng đi CÙNG thao tác tạo: xếp thành cập nhật riêng thì được gộp vào lệnh tạo làm máy chủ tính thêm lần sửa (revision 2, 3),
      // và hoàn tác sẽ coi ghi chú chưa đụng tới là "đã sửa" (Q229).
      await outbox.record(
        entity: 'note',
        entityId: id,
        kind: OutboxKind.create,
        payload: {
          ...documentPayload(doc),
          if (tags.isNotEmpty) 'tagIds': tags,
          if (rec.colorIndex != 0) 'colorIndex': rec.colorIndex,
          if (rec.icon.isNotEmpty) 'icon': rec.icon,
        },
        baseRevision: 0,
      );
      present.add(id);
      _made('note', id);
      r.notes++;
    });
    await _lockedCopies(r, lockedIds, folderIds, tagIds);
    return present;
  }

  /// Ghi chú khóa: sao nguyên bản sang DB tài khoản để dùng được ở tài khoản, KHÔNG xếp thao tác outbox (không rời máy; `syncExcludedProvider` cũng chặn theo mã).
  Future<void> _lockedCopies(LocalMigrationReport r, List<String> ids, Set<String> folderIds, Set<String> tagIds) async {
    await _batches('notes', ids, (id) async {
      r.lockedNoteIds.add(id);
      if (await target.notes.byId(id) != null) {
        r.skippedExisting++;
        return;
      }
      NoteRecord? rec;
      try {
        rec = await source.notes.byId(id);
      } catch (e) {
        if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
        r.lockedNoteIds.remove(id);
        r.broken.add('note:$id');
        return;
      }
      if (rec == null) {
        r.lockedNoteIds.remove(id);
        return;
      }
      final doc = rec.doc.copyWith(revision: 1, folderId: folderIds.contains(rec.doc.folderId) ? rec.doc.folderId : '');
      await target.notes.insert(NoteRecord(doc: doc, updatedAt: rec.updatedAt, pinned: rec.pinned, colorIndex: rec.colorIndex, icon: rec.icon, authorId: _who(rec.authorId), tagIds: [for (final t in rec.tagIds) if (tagIds.contains(t)) t]));
      _made('note', id);
    });
  }

  Future<void> _events(LocalMigrationReport r) async {
    final ids = await _ids('events');
    await _batches('events', ids, (id) async {
      if (await target.events.byId(id) != null) {
        r.skippedExisting++;
        return;
      }
      CalendarEvent? e;
      try {
        e = await source.events.byId(id);
      } catch (e) {
        if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
        r.broken.add('event:$id');
        return;
      }
      if (e == null) {
        r.broken.add('event:$id'); // mã lấy từ nguồn mà đọc không ra: dòng thiếu thời gian (Q328), phải đếm chứ không bỏ im
        return;
      }
      final mine = e.copyWith(revision: 1, attendees: [for (final a in e.attendees) _who(a)]);
      await target.events.upsert(mine);
      await outbox.record(entity: 'event', entityId: id, kind: OutboxKind.create, payload: eventSyncPayload(mine), baseRevision: 0);
      _made('event', id);
      r.events++;
    });
  }

  Future<void> _eventNotes(LocalMigrationReport r, Set<String> notesHere) async {
    final links = await source.eventNotes.all();
    final eventIds = {for (final e in await target.events.all()) e.id};
    await _batches('eventNotes', links, (l) async {
      if (!notesHere.contains(l.noteId) || !eventIds.contains(l.eventId)) return;
      if (await target.eventNotes.find(l.eventId, l.occurrenceStartUtc) != null) {
        r.skippedExisting++;
        return;
      }
      await target.eventNotes.upsert(l);
      await outbox.record(entity: 'event_note', entityId: eventNoteKey(l), kind: OutboxKind.create, payload: eventNotePayload(l), baseRevision: 0);
      r.eventNotes++;
    });
  }

  Future<void> _tasks(LocalMigrationReport r) async {
    final ids = await _ids('tasks');
    await _batches('tasks', ids, (id) async {
      if (await target.tasks.byId(id) != null) {
        r.skippedExisting++;
        return;
      }
      DayTask? t;
      try {
        t = await source.tasks.byId(id);
      } catch (e) {
        if (isDiskFull(e)) rethrow; // không phải bản ghi hỏng: dừng và nói hết chỗ (Q361)
        r.broken.add('task:$id');
        return;
      }
      if (t == null) {
        r.broken.add('task:$id'); // mã lấy từ nguồn mà đọc không ra: dòng thiếu thời gian (Q328), phải đếm chứ không bỏ im
        return;
      }
      final mine = t.copyWith(revision: 1, assigneeId: _who(t.assigneeId));
      await target.tasks.upsert(mine);
      await outbox.record(entity: 'task', entityId: id, kind: OutboxKind.create, payload: taskSyncPayload(mine), baseRevision: 0);
      _made('task', id);
      r.tasks++;
    });
  }

  /// Tệp đính kèm chưa đồng bộ được (cần Storage/Blaze): sao bản ghi cùng đường dẫn tệp cục bộ, KHÔNG xếp thao tác gửi.
  Future<void> _attachments(LocalMigrationReport r, Set<String> notesHere) async {
    final all = [for (final n in notesHere) ...await source.attachments.forNote(n)];
    await _batches('attachments', all, (a) async {
      if (await target.attachments.byId(a.id) != null) {
        r.skippedExisting++;
        return;
      }
      await target.attachments.insert(NoteAttachment(id: a.id, noteId: a.noteId, name: a.name, sizeBytes: a.sizeBytes, addedBy: _who(a.addedBy), addedAt: a.addedAt, status: a.status, localPath: a.localPath));
      _made('attachment', a.id);
      r.attachments++;
    });
  }
}

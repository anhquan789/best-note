import '../notes/note_actions.dart' show duplicateNote;
import '../models/stored_texts.dart';
import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../../core/utils/note_style.dart';
import '../db/note_record.dart';
import '../db/outbox_op.dart';
import '../repositories/note_actions_repository.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';

/// Thao tác ghi chú trong Drift. Ghim là dữ liệu riêng của người dùng nên không đổi revision và không vào outbox;
/// các thao tác còn lại tăng revision (cùng quy ước máy chủ) và xếp một thao tác `update`.
class DriftNoteActionsRepository implements NoteActionsRepository {
  DriftNoteActionsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox, StoredTexts Function()? texts}) : texts = texts ?? (() => StoredTexts.vi);
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;

  /// Chữ lưu theo ngôn ngữ lúc nhân đôi (mặc định tiếng Việt).
  final StoredTexts Function() texts;
  final String Function() newId;
  final OutboxRecorder? outbox;

  Future<NoteRecord> _active(String id) async {
    final n = await db.notes.byId(id);
    if (n == null || n.isTrashed) throw const NoteActionException(NoteActionError.notFound);
    return n;
  }

  Future<void> _bump(String id) => db.customUpdate('UPDATE notes SET revision = revision + 1 WHERE id = ?', variables: [Variable<String>(id)], updates: {db.noteRows});

  @override
  Future<void> pin(String id) => db.transaction(() async {
        final n = await _active(id);
        if (n.pinned) return;
        final pinned = (await db.notes.listActive()).where((e) => e.pinned).length;
        if (pinned >= NoteActionsRepository.maxPinned) throw const NoteActionException.pinLimit();
        await db.notes.setPinned(id, true);
      });

  @override
  Future<void> unpin(String id) => db.transaction(() async {
        await _active(id);
        await db.notes.setPinned(id, false);
      });

  @override
  Future<void> moveToFolder(String id, String folderId) => db.transaction(() async {
        final n = await _active(id);
        // Giữ nguyên không phải là đổi: gửi đi thì đè mất thay đổi thật của máy khác (Q377). Cũng vậy với thẻ và kiểu bên dưới.
        if (n.doc.folderId == folderId) return;
        await db.notes.moveToFolder(id, folderId);
        await _bump(id);
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: {'folderId': folderId}, baseRevision: n.doc.revision, baseDoc: await noteBaseDoc(db, n.doc));
      });

  @override
  Future<void> setTags(String id, List<String> tagIds) => db.transaction(() async {
        final n = await _active(id);
        final tags = tagIds.toSet().toList();
        if (tags.length == n.tagIds.length && tags.every(n.tagIds.contains)) return;
        await db.notes.setTags(id, tags);
        await _bump(id);
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: {'tagIds': tags}, baseRevision: n.doc.revision, baseDoc: await noteBaseDoc(db, n.doc));
      });

  @override
  Future<void> setStyle(String id, {required int colorIndex, required String icon}) => db.transaction(() async {
        final n = await _active(id);
        final s = normalizeNoteStyle(colorIndex, icon);
        final changed = <String, Object?>{if (s.colorIndex != n.colorIndex) 'colorIndex': s.colorIndex, if (s.icon != n.icon) 'icon': s.icon};
        if (changed.isEmpty) return;
        await db.notes.setStyle(id, s.colorIndex, s.icon);
        await _bump(id);
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: changed, baseRevision: n.doc.revision, baseDoc: await noteBaseDoc(db, n.doc));
      });

  @override
  Future<String> duplicate(String id) => db.transaction(() async {
        final n = await _active(id);
        final copy = duplicateNote(n, newId: newId, now: now(), actorId: actorId(), texts: texts());
        await db.notes.insert(copy);
        await outbox?.record(entity: 'note', entityId: copy.doc.id, kind: OutboxKind.create, payload: noteCreatePayload(copy), baseRevision: 0);
        return copy.doc.id;
      });

  @override
  Future<void> trash(String id) => db.transaction(() async {
        final n = await db.notes.byId(id);
        if (n == null) throw const NoteActionException(NoteActionError.notFound);
        if (n.isTrashed) return;
        final at = now().toUtc(), by = actorId();
        await db.notes.softDelete(id, by: by, at: at);
        await db.notes.setPinned(id, false);
        await _bump(id);
        await outbox?.record(entity: 'note', entityId: id, kind: OutboxKind.update, payload: {'deletedAt': at.toIso8601String(), 'deletedBy': by}, baseRevision: n.doc.revision, baseDoc: await noteBaseDoc(db, n.doc));
      });
}

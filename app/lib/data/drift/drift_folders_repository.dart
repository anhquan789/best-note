import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../models/folder.dart';
import '../repositories/folders_repository.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
import 'record_id.dart';

/// Thư mục lưu trong Drift. Giờ qua [now] (không gọi đồng hồ hệ thống trực tiếp); id sinh bởi [newId].
class DriftFoldersRepository implements FoldersRepository {
  DriftFoldersRepository(this.db, {required this.now, required this.actorId, this.newId = newRecordId, this.outbox});
  final AppDatabase db;
  final DateTime Function() now;

  /// Người thực hiện thao tác, ghi vào `deletedBy` của ghi chú bị chuyển vào thùng rác.
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<List<Folder>> load() => db.folders.all();

  @override
  Future<Folder> create(String name, int colorIndex) => db.transaction(() async {
        final f = Folder(id: newId(), name: name, count: 0, colorIndex: colorIndex);
        await db.folders.insert(f);
        await outbox?.record(entity: 'folder', entityId: f.id, kind: OutboxKind.create, payload: folderPayload(f), baseRevision: -1);
        return f;
      });

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => db.transaction(() async {
        final found = (await db.folders.all()).where((f) => f.id == id);
        if (found.isEmpty) return;
        final cur = found.first;
        // Chỉ gửi trường người dùng thật sự đổi (Q380), để không đè phần máy khác vừa đổi.
        final changed = <String, Object?>{if (name != cur.name) 'name': name, if (colorIndex != cur.colorIndex) 'colorIndex': colorIndex};
        if (changed.isEmpty) return;
        await db.folders.update(id, name: name, colorIndex: colorIndex);
        await outbox?.record(entity: 'folder', entityId: id, kind: OutboxKind.update, payload: {'id': id, ...changed}, baseRevision: -1);
      });

  @override
  Future<void> reorder(List<String> idsInOrder) => db.transaction(() async {
        final all = await db.folders.all();
        final known = idsInOrder.where((id) => all.any((f) => f.id == id)).toSet().toList();
        final order = [...known, for (final f in all) if (!known.contains(f.id)) f.id];
        for (var i = 0; i < order.length; i++) {
          await (db.update(db.folderRows)..where((t) => t.id.equals(order[i]) & t.workspaceId.equals(db.workspaceId))).write(FolderRowsCompanion(position: Value(i)));
        }
        if (order.isNotEmpty) await outbox?.record(entity: 'folders', entityId: 'order', kind: OutboxKind.update, payload: {'ids': order}, baseRevision: -1);
      });

  @override
  Future<void> delete(String id, {required bool notesToTrash}) => db.transaction(() async {
        if (!(await db.folders.all()).any((f) => f.id == id)) return;
        // Mọi ghi chú trong thư mục bị đổi (ra khỏi thư mục / vào thùng rác): revision +1, đúng như máy chủ khi áp dụng thao tác xóa thư mục.
        await db.customUpdate('UPDATE notes SET revision = revision + 1 WHERE folder_id = ?', variables: [Variable<String>(id)], updates: {db.noteRows});
        if (notesToTrash) {
          await (db.update(db.noteRows)..where((t) => t.folderId.equals(id) & t.deletedAt.isNull() & t.workspaceId.equals(db.workspaceId))).write(NoteRowsCompanion(deletedAt: Value(now().toUtc()), deletedBy: Value(actorId())));
        }
        await db.folders.delete(id);
        await outbox?.record(entity: 'folder', entityId: id, kind: OutboxKind.delete, payload: {'notesToTrash': notesToTrash}, baseRevision: -1);
      });
}

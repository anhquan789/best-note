import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../models/folder.dart';
import '../repositories/folders_repository.dart';
import '../sync/outbox_recorder.dart';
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
  Future<Folder> create(String name, int colorIndex) async {
    final f = Folder(id: newId(), name: name, count: 0, colorIndex: colorIndex);
    await db.folders.insert(f);
    return f;
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => db.folders.update(id, name: name, colorIndex: colorIndex);

  @override
  Future<void> reorder(List<String> idsInOrder) => db.transaction(() async {
        final all = await db.folders.all();
        final known = idsInOrder.where((id) => all.any((f) => f.id == id)).toSet().toList();
        final order = [...known, for (final f in all) if (!known.contains(f.id)) f.id];
        for (var i = 0; i < order.length; i++) {
          await (db.update(db.folderRows)..where((t) => t.id.equals(order[i]))).write(FolderRowsCompanion(position: Value(i)));
        }
      });

  @override
  Future<void> delete(String id, {required bool notesToTrash}) => db.transaction(() async {
        if (notesToTrash) {
          await (db.update(db.noteRows)..where((t) => t.folderId.equals(id) & t.deletedAt.isNull())).write(NoteRowsCompanion(deletedAt: Value(now().toUtc()), deletedBy: Value(actorId())));
        }
        await db.folders.delete(id);
      });
}

import 'package:drift/drift.dart';

import '../../models/folder.dart';
import '../app_database.dart';

class FoldersDao {
  FoldersDao(this._db);
  final AppDatabase _db;

  Expression<bool> _ws($FolderRowsTable t) => t.workspaceId.equals(_db.workspaceId);

  Future<void> insert(Folder folder) async {
    final pos = await _nextPosition();
    await _db.into(_db.folderRows).insert(FolderRowsCompanion.insert(workspaceId: _db.workspaceId, id: folder.id, name: folder.name, colorIndex: Value(folder.colorIndex), position: pos));
  }

  Future<int> _nextPosition() async {
    final max = await (_db.selectOnly(_db.folderRows)..where(_db.folderRows.workspaceId.equals(_db.workspaceId))..addColumns([_db.folderRows.position.max()])).map((r) => r.read(_db.folderRows.position.max())).getSingle();
    return (max ?? -1) + 1;
  }

  /// Theo thứ tự tạo; `count` = số ghi chú còn hoạt động (không tính thùng rác).
  Future<List<Folder>> all() async {
    final active = _db.noteRows.id.count(filter: _db.noteRows.deletedAt.isNull());
    final q = (_db.select(_db.folderRows)..where(_ws)).join([leftOuterJoin(_db.noteRows, _db.noteRows.folderId.equalsExp(_db.folderRows.id))])
      ..addColumns([active])
      ..groupBy([_db.folderRows.id])
      ..orderBy([OrderingTerm.asc(_db.folderRows.position)]);
    return [
      for (final r in await q.get())
        Folder(id: r.readTable(_db.folderRows).id, name: r.readTable(_db.folderRows).name, colorIndex: r.readTable(_db.folderRows).colorIndex, count: r.read(active) ?? 0),
    ];
  }

  Future<void> update(String id, {String? name, int? colorIndex}) async {
    if (name == null && colorIndex == null) return;
    await (_db.update(_db.folderRows)..where((t) => t.id.equals(id) & _ws(t))).write(FolderRowsCompanion(name: Value.absentIfNull(name), colorIndex: Value.absentIfNull(colorIndex)));
  }

  /// Khóa ngoài `ON DELETE SET NULL` đưa ghi chú trong thư mục về "không thư mục".
  Future<int> delete(String id) => (_db.delete(_db.folderRows)..where((t) => t.id.equals(id) & _ws(t))).go();
}

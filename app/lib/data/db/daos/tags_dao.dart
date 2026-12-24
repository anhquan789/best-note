import 'package:drift/drift.dart';

import '../../models/tag.dart';
import '../app_database.dart';

class TagsDao {
  TagsDao(this._db);
  final AppDatabase _db;

  Expression<bool> _ws($TagRowsTable t) => t.workspaceId.equals(_db.workspaceId);

  Future<void> insert(Tag tag) async {
    final max = await (_db.selectOnly(_db.tagRows)..where(_db.tagRows.workspaceId.equals(_db.workspaceId))..addColumns([_db.tagRows.position.max()])).map((r) => r.read(_db.tagRows.position.max())).getSingle();
    await _db.into(_db.tagRows).insert(TagRowsCompanion.insert(workspaceId: _db.workspaceId, id: tag.id, name: tag.name, colorIndex: Value(tag.colorIndex), position: (max ?? -1) + 1));
  }

  /// Theo thứ tự tạo; `count` = số ghi chú còn hoạt động dùng thẻ (không tính thùng rác).
  Future<List<Tag>> all() async {
    final used = _db.noteRows.id.count();
    final q = (_db.select(_db.tagRows)..where(_ws)).join([
      leftOuterJoin(_db.noteTagRows, _db.noteTagRows.tagId.equalsExp(_db.tagRows.id)),
      leftOuterJoin(_db.noteRows, _db.noteRows.id.equalsExp(_db.noteTagRows.noteId) & _db.noteRows.deletedAt.isNull()),
    ])
      ..addColumns([used])
      ..groupBy([_db.tagRows.id])
      ..orderBy([OrderingTerm.asc(_db.tagRows.position)]);
    return [
      for (final r in await q.get())
        Tag(id: r.readTable(_db.tagRows).id, name: r.readTable(_db.tagRows).name, colorIndex: r.readTable(_db.tagRows).colorIndex, count: r.read(used) ?? 0),
    ];
  }

  Future<void> update(String id, {String? name, int? colorIndex}) async {
    if (name == null && colorIndex == null) return;
    await (_db.update(_db.tagRows)..where((t) => t.id.equals(id) & _ws(t))).write(TagRowsCompanion(name: Value.absentIfNull(name), colorIndex: Value.absentIfNull(colorIndex)));
  }

  /// Khóa ngoài `ON DELETE CASCADE` gỡ thẻ khỏi mọi ghi chú.
  Future<int> delete(String id) => (_db.delete(_db.tagRows)..where((t) => t.id.equals(id) & _ws(t))).go();
}

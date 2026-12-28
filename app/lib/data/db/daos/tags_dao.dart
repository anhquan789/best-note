import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../models/tag.dart';
import '../../providers/tags_providers.dart' show maxTagName;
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
  Future<int> delete(String id) => _db.transaction(() async {
        final gone = await (_db.select(_db.tagRows)..where((t) => t.id.equals(id) & _ws(t))).getSingleOrNull();
        if (gone == null) return 0;
        final n = await (_db.delete(_db.tagRows)..where((t) => t.id.equals(id) & _ws(t))).go();
        await releaseName(gone.name);
        return n;
      });

  /// Tên hiện trên máy của thẻ [id] khi tên [name] đã có thẻ khác giữ: kèm đuôi [n] ký tự cuối của mã (cắt [name] để không quá dài).
  static String suffixed(String name, String id, int n) {
    final tail = ' (${id.length <= n ? id : id.substring(id.length - n)})';
    return '${String.fromCharCodes(name.runes.take(math.max(0, maxTagName - tail.length)))}$tail';
  }

  /// Tên [name] vừa trống (thẻ giữ nó bị xóa, đổi tên, gộp): thẻ trùng tên đang phải kèm đuôi lấy lại tên gốc, mã nhỏ nhất trước như lúc
  /// chia tên. Chỉ đổi cách hiện trên máy này, không gửi đi: máy chủ vẫn giữ tên gốc, máy khác tự làm y như vậy.
  Future<void> releaseName(String name) async {
    final rows = await (_db.select(_db.tagRows)..where(_ws)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    if (rows.any((r) => r.name == name)) return;
    for (final r in rows) {
      for (var n = 4; n < r.id.length + 4; n += 4) {
        if (r.name == suffixed(name, r.id, n)) return update(r.id, name: name);
      }
    }
  }
}

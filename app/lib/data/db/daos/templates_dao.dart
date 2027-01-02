import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/note_template.dart';
import '../app_database.dart';

class TemplatesDao {
  TemplatesDao(this._db);
  final AppDatabase _db;

  Expression<bool> _ws($TemplateRowsTable t) => t.workspaceId.equals(_db.workspaceId);

  Future<void> insert(NoteTemplate t) async {
    final max = await (_db.selectOnly(_db.templateRows)..where(_db.templateRows.workspaceId.equals(_db.workspaceId))..addColumns([_db.templateRows.position.max()])).map((r) => r.read(_db.templateRows.position.max())).getSingle();
    await _db.into(_db.templateRows).insert(TemplateRowsCompanion.insert(
      workspaceId: _db.workspaceId,
      id: t.id,
      name: t.name,
      description: Value(t.description),
      icon: Value(t.icon),
      colorIndex: Value(t.colorIndex),
      createdBy: Value(t.createdBy),
      blocksJson: jsonEncode([for (final b in t.blocks) {'k': b.kind.index, 't': b.text, ...b.extras}]),
      position: (max ?? -1) + 1,
    ));
  }

  Future<List<NoteTemplate>> all() async {
    final rows = await (_db.select(_db.templateRows)..where(_ws)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    return [
      for (final r in rows)
        NoteTemplate(
          id: r.id,
          name: r.name,
          description: r.description,
          icon: r.icon,
          colorIndex: r.colorIndex,
          createdBy: r.createdBy,
          custom: true,
          blocks: _blocks(r.blocksJson),
        ),
    ];
  }

  /// Dữ liệu hỏng thì mẫu rỗng, loại khối lạ thì là đoạn văn: một mẫu lạ không được làm đổ cả danh sách mẫu (Q328).
  static List<TemplateBlock> _blocks(String json) {
    Object? raw;
    try {
      raw = jsonDecode(json);
    } on FormatException {
      return const [];
    }
    return [
      for (final b in raw is List ? raw : const [])
        if (b is Map) TemplateBlock.fromWire({...b, 'text': b['t']}, kind: b['k'] is int && (b['k'] as int) >= 0 && (b['k'] as int) < TemplateBlockKind.values.length ? TemplateBlockKind.values[b['k'] as int] : TemplateBlockKind.paragraph),
    ];
  }

  Future<NoteTemplate?> byId(String id) async => (await all()).where((t) => t.id == id).firstOrNull;

  /// Thêm hoặc ghi đè theo id (dùng khi kéo mẫu từ máy chủ về). Mẫu mới vào [position] nếu có, không thì cuối danh sách; mẫu đã có giữ vị trí cũ
  /// trừ khi [position] được cho.
  Future<void> upsert(NoteTemplate t, {int? position}) async {
    final exists = await (_db.select(_db.templateRows)..where((r) => r.id.equals(t.id) & _ws(r))).getSingleOrNull() != null;
    final blocks = jsonEncode([for (final b in t.blocks) {'k': b.kind.index, 't': b.text, ...b.extras}]);
    if (exists) {
      await (_db.update(_db.templateRows)..where((r) => r.id.equals(t.id) & _ws(r))).write(TemplateRowsCompanion(
        name: Value(t.name),
        description: Value(t.description),
        icon: Value(t.icon),
        colorIndex: Value(t.colorIndex),
        createdBy: Value(t.createdBy),
        blocksJson: Value(blocks),
        position: Value.absentIfNull(position),
      ));
      return;
    }
    final max = await (_db.selectOnly(_db.templateRows)..where(_db.templateRows.workspaceId.equals(_db.workspaceId))..addColumns([_db.templateRows.position.max()])).map((r) => r.read(_db.templateRows.position.max())).getSingle();
    await _db.into(_db.templateRows).insert(TemplateRowsCompanion.insert(
      workspaceId: _db.workspaceId,
      id: t.id,
      name: t.name,
      description: Value(t.description),
      icon: Value(t.icon),
      colorIndex: Value(t.colorIndex),
      createdBy: Value(t.createdBy),
      blocksJson: blocks,
      position: position ?? (max ?? -1) + 1,
    ));
  }

  Future<void> restyle(String id, {required String description, required String icon, required int colorIndex}) =>
      (_db.update(_db.templateRows)..where((t) => t.id.equals(id) & t.workspaceId.equals(_db.workspaceId)))
          .write(TemplateRowsCompanion(description: Value(description), icon: Value(icon), colorIndex: Value(colorIndex)));

  Future<void> rename(String id, String name) => (_db.update(_db.templateRows)..where((t) => t.id.equals(id) & _ws(t))).write(TemplateRowsCompanion(name: Value(name)));

  Future<int> delete(String id) => (_db.delete(_db.templateRows)..where((t) => t.id.equals(id) & _ws(t))).go();
}

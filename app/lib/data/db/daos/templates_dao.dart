import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/note_template.dart';
import '../app_database.dart';

class TemplatesDao {
  TemplatesDao(this._db);
  final AppDatabase _db;

  Future<void> insert(NoteTemplate t) async {
    final max = await (_db.selectOnly(_db.templateRows)..addColumns([_db.templateRows.position.max()])).map((r) => r.read(_db.templateRows.position.max())).getSingle();
    await _db.into(_db.templateRows).insert(TemplateRowsCompanion.insert(
      id: t.id,
      name: t.name,
      description: Value(t.description),
      icon: Value(t.icon),
      colorIndex: Value(t.colorIndex),
      createdBy: Value(t.createdBy),
      blocksJson: jsonEncode([for (final b in t.blocks) {'k': b.kind.index, 't': b.text}]),
      position: (max ?? -1) + 1,
    ));
  }

  Future<List<NoteTemplate>> all() async {
    final rows = await (_db.select(_db.templateRows)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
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
          blocks: [for (final b in (jsonDecode(r.blocksJson) as List).cast<Map<String, dynamic>>()) TemplateBlock(TemplateBlockKind.values[b['k'] as int], b['t'] as String)],
        ),
    ];
  }

  Future<void> rename(String id, String name) => (_db.update(_db.templateRows)..where((t) => t.id.equals(id))).write(TemplateRowsCompanion(name: Value(name)));

  Future<int> delete(String id) => (_db.delete(_db.templateRows)..where((t) => t.id.equals(id))).go();
}

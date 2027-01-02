import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';
import 'migration_test.dart' show columnsByTable;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 11 (cột base_doc của outbox)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(11));
  });

  test('DB tạo mới: outbox có cột base_doc (bản gốc chung của ghi chú), có thể rỗng', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect((await columnsByTable(db))['outbox'], contains('base_doc'));
    await db.outbox.enqueue(OutboxOp(opId: 'a', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
    await db.outbox.enqueue(OutboxOp(opId: 'b', entity: 'note', entityId: 'n2', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0, baseDoc: '{"id":"n2"}'));
    final byId = {for (final o in await db.outbox.byStatus(OutboxStatus.pending)) o.opId: o};
    expect(byId['a']!.baseDoc, isNull);
    expect(byId['b']!.baseDoc, '{"id":"n2"}');
  });

  test('nâng cấp v10 → v11: thao tác outbox cũ giữ nguyên, base_doc rỗng (rơi về gộp hai bên) và dùng được ngay', () async {
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.outbox.enqueue(OutboxOp(opId: 'cu', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{"id":"n1"}', baseRevision: 4, createdAt: t0));
    await first.close();
    raw.execute('ALTER TABLE outbox DROP COLUMN base_doc'); // DB giả lập v10 chưa có cột
    raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // cột của v12: DB giả lập cũ chưa có
    raw.execute('PRAGMA user_version = 10');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    final old = (await db.outbox.byStatus(OutboxStatus.pending)).single;
    expect((old.opId, old.baseRevision, old.baseDoc), ('cu', 4, null));
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
    await db.outbox.enqueue(OutboxOp(opId: 'moi', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 5, createdAt: t0, baseDoc: '{"x":1}'));
    expect((await db.outbox.byStatus(OutboxStatus.pending)).last.baseDoc, '{"x":1}');
  });
}

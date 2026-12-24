import 'package:best_note/data/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';
import 'migration_test.dart' show columnsByTable;

/// Q161: bảng `sync_deferred` (tài liệu bị bỏ qua khi kéo, chờ thử lại) và `sync_log` (nhật ký đồng bộ).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 14', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(14));
  });

  test('DB tạo mới có hai bảng với đúng cột', () async {
    final cols = await columnsByTable(memoryDb());
    expect(cols['sync_deferred'], {'workspace_id', 'entity', 'doc_id'});
    expect(cols['sync_log'], {'id', 'at_us', 'kind', 'entity', 'entity_id', 'detail'});
  });

  test('sync_deferred: thêm (idempotent), liệt kê theo bộ sưu tập, xóa', () async {
    final db = memoryDb();
    await db.syncDeferred.add('notes', 'a');
    await db.syncDeferred.add('notes', 'a');
    await db.syncDeferred.add('notes', 'b');
    await db.syncDeferred.add('folders', 'f');
    expect((await db.syncDeferred.all('notes'))..sort(), ['a', 'b']);
    await db.syncDeferred.remove('notes', 'a');
    expect(await db.syncDeferred.all('notes'), ['b']);
    expect(await db.syncDeferred.all('folders'), ['f']);
    await db.syncDeferred.clear();
    expect(await db.syncDeferred.all('notes'), isEmpty);
  });

  test('nâng cấp v13 → v14: dữ liệu cũ nguyên vẹn, có hai bảng mới và ghi được', () async {
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.notes.upsert(note('cu'));
    await first.close();
    raw.execute('DROP TABLE sync_deferred');
    raw.execute('DROP TABLE sync_log');
    raw.execute('PRAGMA user_version = 13');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    expect((await db.notes.byId('cu'))!.doc.title, 'Họp kế hoạch');
    final cols = await columnsByTable(db);
    expect(cols['sync_deferred'], isNotNull);
    expect(cols['sync_log'], isNotNull);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
    await db.syncDeferred.add('notes', 'x');
    await db.syncLog.add('auto_merged', 'note', 'n1');
    expect((await db.syncLog.recent()).single.entityId, 'n1');
  });
}

import 'package:best_note/data/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'migration_test.dart' show columnsByTable;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 8 (bản hiện tại được kiểm ở note_blocks_style_table_test)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(8));
  });

  test('DB tạo mới có bảng note_attachments với đủ cột và chỉ mục theo ghi chú', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final cols = await columnsByTable(db);
    expect(cols['note_attachments'], {'id', 'note_id', 'name', 'size_bytes', 'local_path', 'status', 'added_by', 'added_at'});
    final idx = [for (final r in await db.raw("select name from sqlite_master where type='index' and tbl_name='note_attachments'")) r['name']];
    expect(idx, contains('idx_note_attachments_note'));
  });

  test('nâng cấp v7 → v8: dữ liệu cũ giữ nguyên, bảng note_attachments mới rỗng', () async {
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.raw('select 1');
    await first.customStatement("INSERT INTO notes (workspace_id, id, title, updated_at) VALUES ('p_local', 'n1', 'Cũ', 1)");
    await first.close();
    raw.execute('DROP TABLE note_attachments');
    raw.execute('ALTER TABLE note_blocks DROP COLUMN highlight'); // cột của v9: DB giả lập v7 chưa có
    raw.execute('ALTER TABLE notes DROP COLUMN icon'); // cột của v10: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE outbox DROP COLUMN base_doc'); // cột của v11: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // cột của v12: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE tasks DROP COLUMN remind_minutes');
    raw.execute('PRAGMA user_version = 7');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    expect((await db.raw('select title from notes')).single['title'], 'Cũ');
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('select * from note_attachments'), isEmpty);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
  });
}

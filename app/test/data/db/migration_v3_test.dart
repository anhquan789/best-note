import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migration_test.dart' show columnsByTable;

/// Lược đồ phiên bản 2 (đã phát hành): v1 + cột `rrule`, `exdates` của sự kiện. KHÔNG sửa khi đổi schema.
const _v2 = '''
CREATE TABLE folders (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, color_index INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL);
CREATE TABLE tags (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL UNIQUE, color_index INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL);
CREATE TABLE notes (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, folder_id TEXT REFERENCES folders (id) ON DELETE SET NULL, pinned INTEGER NOT NULL DEFAULT 0, color_index INTEGER NOT NULL DEFAULT 0, author_id TEXT NOT NULL DEFAULT '', revision INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL, deleted_at INTEGER, deleted_by TEXT NOT NULL DEFAULT '');
CREATE TABLE note_blocks (note_id TEXT NOT NULL REFERENCES notes (id) ON DELETE CASCADE, position INTEGER NOT NULL, block_id TEXT NOT NULL, kind INTEGER NOT NULL, body TEXT NOT NULL DEFAULT '', done INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (note_id, position));
CREATE TABLE note_tags (note_id TEXT NOT NULL REFERENCES notes (id) ON DELETE CASCADE, tag_id TEXT NOT NULL REFERENCES tags (id) ON DELETE CASCADE, PRIMARY KEY (note_id, tag_id));
CREATE TABLE templates (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', icon TEXT NOT NULL DEFAULT '', color_index INTEGER NOT NULL DEFAULT 0, created_by TEXT NOT NULL DEFAULT '', blocks_json TEXT NOT NULL, position INTEGER NOT NULL);
CREATE TABLE events (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, color_index INTEGER NOT NULL DEFAULT 0, note_id TEXT NOT NULL DEFAULT '', revision INTEGER NOT NULL DEFAULT 0, all_day INTEGER NOT NULL, start_date INTEGER, end_date INTEGER, start_utc INTEGER, end_utc INTEGER, tz TEXT, rrule TEXT, exdates TEXT);
CREATE TABLE tasks (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, done INTEGER NOT NULL DEFAULT 0, revision INTEGER NOT NULL DEFAULT 0, due_date INTEGER, due_utc INTEGER, tz TEXT);
CREATE TABLE members (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, initial TEXT NOT NULL, color_index INTEGER NOT NULL DEFAULT 0, email TEXT, role INTEGER NOT NULL);
CREATE INDEX idx_events_start_utc ON events (start_utc);
CREATE INDEX idx_events_start_date ON events (start_date);
CREATE INDEX idx_tasks_due_utc ON tasks (due_utc);
CREATE INDEX idx_tasks_due_date ON tasks (due_date);
CREATE INDEX idx_notes_folder ON notes (folder_id);
CREATE INDEX idx_notes_deleted_at ON notes (deleted_at);
CREATE INDEX idx_note_tags_tag ON note_tags (tag_id);
INSERT INTO folders VALUES ('f1','Họp hằng tuần',1,0);
INSERT INTO notes VALUES ('n1','Họp kế hoạch','f1',1,3,'u1',7,1790000000,NULL,'');
INSERT INTO note_blocks VALUES ('n1',0,'b1',0,'Mục tiêu 🎯',0);
INSERT INTO events VALUES ('e1','Họp tuần',2,'n1',9,0,NULL,NULL,1790000000,1790003600,'Asia/Tokyo','FREQ=WEEKLY','');
INSERT INTO tasks VALUES ('k1','Gửi báo giá',1,5,NULL,1790000000,'Asia/Ho_Chi_Minh');
''';

AppDatabase openV2Seeded() {
  final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
    raw.execute(_v2);
    raw.execute('PRAGMA user_version = 2');
  }));
  addTearDown(db.close);
  return db;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 3 (bản hiện tại được kiểm ở migration_v4_test)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(3));
  });

  test('nâng cấp v2 → v3 giữ nguyên dữ liệu cũ và tạo bảng outbox rỗng', () async {
    final db = openV2Seeded();
    expect((await db.notes.byId('n1'))!.doc.title, 'Họp kế hoạch');
    expect((await db.notes.byId('n1'))!.doc.blocks.single.text, 'Mục tiêu 🎯');
    expect((await db.events.byId('e1'))!.rrule, 'FREQ=WEEKLY');
    expect((await db.tasks.byId('k1'))!.revision, 5);
    expect((await db.folders.all()).single.name, 'Họp hằng tuần');
    expect((await db.outbox.counts()).total, 0);
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
  });

  test('sau nâng cấp: outbox dùng được ngay và có chỉ mục theo thực thể', () async {
    final db = openV2Seeded();
    await db.outbox.enqueue(OutboxOp(opId: 'a', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 7, createdAt: DateTime.utc(2026, 11, 20)));
    expect((await db.outbox.counts()).pending, 1);
    final idx = (await db.raw("select name from sqlite_master where type='index'")).map((r) => r['name']).toSet();
    expect(idx, contains('idx_outbox_entity'));
    expect(idx, containsAll(['idx_events_start_utc', 'idx_notes_folder', 'idx_note_tags_tag']));
  });

  test('DB nâng cấp từ v2 có cùng cột với DB tạo mới (migration không lệch schema)', () async {
    final migrated = openV2Seeded();
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    expect(await columnsByTable(migrated), await columnsByTable(fresh));
  });
}

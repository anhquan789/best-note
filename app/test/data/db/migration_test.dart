import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// Lược đồ phiên bản 1 (bản đặc tả của DB đầu tiên được phát hành). KHÔNG sửa khi đổi schema: mỗi phiên bản mới
/// thêm một bước migration và một bộ kiểm tương tự, còn đây giữ nguyên để chứng minh người dùng cũ nâng cấp không mất dữ liệu.
const _v1 = '''
CREATE TABLE folders (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, color_index INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL);
CREATE TABLE tags (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL UNIQUE, color_index INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL);
CREATE TABLE notes (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, folder_id TEXT REFERENCES folders (id) ON DELETE SET NULL, pinned INTEGER NOT NULL DEFAULT 0, color_index INTEGER NOT NULL DEFAULT 0, author_id TEXT NOT NULL DEFAULT '', revision INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL, deleted_at INTEGER, deleted_by TEXT NOT NULL DEFAULT '');
CREATE TABLE note_blocks (note_id TEXT NOT NULL REFERENCES notes (id) ON DELETE CASCADE, position INTEGER NOT NULL, block_id TEXT NOT NULL, kind INTEGER NOT NULL, body TEXT NOT NULL DEFAULT '', done INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (note_id, block_id));
CREATE TABLE note_tags (note_id TEXT NOT NULL REFERENCES notes (id) ON DELETE CASCADE, tag_id TEXT NOT NULL REFERENCES tags (id) ON DELETE CASCADE, PRIMARY KEY (note_id, tag_id));
CREATE TABLE templates (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', icon TEXT NOT NULL DEFAULT '', color_index INTEGER NOT NULL DEFAULT 0, created_by TEXT NOT NULL DEFAULT '', blocks_json TEXT NOT NULL, position INTEGER NOT NULL);
CREATE TABLE events (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, color_index INTEGER NOT NULL DEFAULT 0, note_id TEXT NOT NULL DEFAULT '', revision INTEGER NOT NULL DEFAULT 0, all_day INTEGER NOT NULL, start_date INTEGER, end_date INTEGER, start_utc INTEGER, end_utc INTEGER, tz TEXT);
CREATE TABLE tasks (id TEXT NOT NULL PRIMARY KEY, title TEXT NOT NULL, done INTEGER NOT NULL DEFAULT 0, revision INTEGER NOT NULL DEFAULT 0, due_date INTEGER, due_utc INTEGER, tz TEXT);
CREATE TABLE members (id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, initial TEXT NOT NULL, color_index INTEGER NOT NULL DEFAULT 0, email TEXT, role INTEGER NOT NULL);
CREATE INDEX idx_events_start_utc ON events (start_utc);
CREATE INDEX idx_events_start_date ON events (start_date);
CREATE INDEX idx_tasks_due_utc ON tasks (due_utc);
CREATE INDEX idx_tasks_due_date ON tasks (due_date);
CREATE INDEX idx_notes_folder ON notes (folder_id);
CREATE INDEX idx_notes_deleted_at ON notes (deleted_at);
CREATE INDEX idx_note_tags_tag ON note_tags (tag_id);
''';

// Dữ liệu người dùng cũ: đủ mọi bảng, có Unicode và cả hai dạng sự kiện/việc. Thời điểm là giây Unix (Drift lưu DateTime như vậy).
final _t = DateTime.utc(2026, 10, 21, 7, 30).millisecondsSinceEpoch ~/ 1000;
final _day = DateTime.utc(2026, 10, 28).millisecondsSinceEpoch ~/ 1000;
final _seed = '''
INSERT INTO folders VALUES ('f1','Họp hằng tuần',1,0);
INSERT INTO tags VALUES ('t1','kế-hoạch',2,0), ('t2','設計',3,1);
INSERT INTO notes VALUES ('n1','Họp kế hoạch quý 4','f1',1,3,'u1',7,$_t,NULL,''), ('n2','顧客インタビュー',NULL,0,5,'u2',2,$_t,$_t,'u3');
INSERT INTO note_blocks VALUES ('n1',0,'b1',0,'Mục tiêu 🎯',0), ('n1',1,'b2',2,'Chốt phạm vi',1), ('n2',0,'b1',1,'田中さん',0);
INSERT INTO note_tags VALUES ('n1','t1'), ('n1','t2');
INSERT INTO templates VALUES ('m1','Họp tuần','Mẫu','calendar',2,'u1','[{"k":0,"t":"Họp tuần"},{"k":3,"t":"Chốt việc"}]',0);
INSERT INTO events VALUES ('e1','Sự kiện có giờ',2,'n1',9,0,NULL,NULL,$_t,${_t + 3600},'Asia/Tokyo'), ('e2','休み',4,'',3,1,$_day,${_day + 86400},NULL,NULL,NULL);
INSERT INTO tasks VALUES ('k1','Gửi báo giá',1,5,NULL,$_t,'Asia/Ho_Chi_Minh'), ('k2','提出',0,2,$_day,NULL,NULL);
INSERT INTO members VALUES ('u1','Quân Phạm','Q',0,'quan@example.com',0), ('u5','佐藤 健','佐',2,NULL,4);
''';

AppDatabase openV1Seeded() {
  final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
    raw.execute(_v1);
    raw.execute(_seed);
    raw.execute('PRAGMA user_version = 1');
  }));
  addTearDown(db.close);
  return db;
}

Future<Map<String, Set<String>>> columnsByTable(AppDatabase db) async {
  final out = <String, Set<String>>{};
  final tables = await db.raw("select name from sqlite_master where type='table' and name not like 'sqlite_%'");
  for (final t in tables) {
    final name = t['name']! as String;
    out[name] = {for (final c in await db.raw('pragma table_info($name)')) c['name']! as String};
  }
  return out;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // test so sánh hai DB trong một tiến trình

  test('schemaVersion hiện tại >= 2 (có ít nhất một migration thật để kiểm)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(2));
  });

  test('nâng cấp từ v1 lên bản mới nhất giữ nguyên toàn bộ dữ liệu của mọi bảng', () async {
    final db = openV1Seeded();
    final n1 = (await db.notes.byId('n1'))!;
    expect((n1.doc.title, n1.doc.folderId, n1.doc.revision, n1.pinned, n1.colorIndex, n1.authorId), ('Họp kế hoạch quý 4', 'f1', 7, true, 3, 'u1'));
    expect([...n1.tagIds]..sort(), ['t1', 't2']);
    expect(n1.doc.blocks.map((b) => (b.id, b.text, b.done)), [('b1', 'Mục tiêu 🎯', false), ('b2', 'Chốt phạm vi', true)]);
    expect((await db.notes.listTrashed()).single.id, 'n2');
    expect((await db.notes.byId('n2'))!.deletedBy, 'u3');
    expect((await db.folders.all()).single.name, 'Họp hằng tuần');
    expect((await db.tags.all()).map((t) => t.name), ['kế-hoạch', '設計']);
    expect((await db.templates.all()).single.blocks.length, 2);
    final e1 = (await db.events.byId('e1'))!;
    expect((e1.startUtc, e1.tz, e1.noteId, e1.revision), (DateTime.utc(2026, 10, 21, 7, 30), 'Asia/Tokyo', 'n1', 9));
    final CalendarEvent e2 = (await db.events.byId('e2'))!;
    expect((e2.allDay, e2.startDate, e2.endDate), (true, DateTime.utc(2026, 10, 28), DateTime.utc(2026, 10, 29)));
    expect((await db.tasks.byId('k1'))!.done, isTrue);
    expect((await db.tasks.byId('k2'))!.dueDate, DateTime.utc(2026, 10, 28));
    expect((await db.members.all()).map((m) => m.id), ['u1', 'u5']);
    final ver = await db.raw('pragma user_version');
    expect(ver.first['user_version'], db.schemaVersion);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
  });

  test('sau nâng cấp: có cột mới (rrule, exdates) mặc định NULL và vẫn có đủ chỉ mục', () async {
    final db = openV1Seeded();
    final cols = await columnsByTable(db);
    expect(cols['events'], containsAll(['rrule', 'exdates']));
    final row = (await db.raw("select rrule, exdates from events where id='e1'")).single;
    expect((row['rrule'], row['exdates']), (null, null));
    final idx = (await db.raw("select name from sqlite_master where type='index'")).map((r) => r['name']).toSet();
    expect(idx, containsAll(['idx_events_start_utc', 'idx_events_start_date', 'idx_tasks_due_utc', 'idx_tasks_due_date', 'idx_notes_folder', 'idx_notes_deleted_at', 'idx_note_tags_tag']));
  });

  test('DB nâng cấp có cùng cột với DB tạo mới ở v2 (migration không lệch schema)', () async {
    final migrated = openV1Seeded();
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    expect(await columnsByTable(migrated), await columnsByTable(fresh));
  });

  test('sau nâng cấp khóa ngoài được bật và vẫn đúng hành vi', () async {
    final db = openV1Seeded();
    await expectLater(db.notes.moveToFolder('n1', 'khong-co'), throwsA(anything));
    await db.folders.delete('f1');
    expect((await db.notes.byId('n1'))!.doc.folderId, '');
  });

  test('DB mới hơn app (user_version 99): từ chối mở, không sửa gì', () async {
    final raw = sql.sqlite3.openInMemory();
    raw.execute('PRAGMA user_version = 99');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(() async => db.close().catchError((_) {}));
    await expectLater(db.folders.all(), throwsA(anything));
    expect(raw.select('pragma user_version').first['user_version'], 99);
  });

  test('file schema của mọi phiên bản 1..n nằm trong repo và khớp DB thật ở phiên bản mới nhất', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final latest = db.schemaVersion;
    Map<String, Set<String>> read(int v) {
      final f = File('drift_schemas/drift_schema_v$v.json');
      expect(f.existsSync(), isTrue, reason: 'thiếu ${f.path}: chạy `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas`');
      final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      return {
        for (final e in (json['entities'] as List).cast<Map<String, dynamic>>())
          if (e['type'] == 'table') (e['data'] as Map)['name'] as String: {for (final c in ((e['data'] as Map)['columns'] as List)) (c as Map)['name'] as String},
      };
    }

    for (var v = 1; v <= latest; v++) {
      read(v);
    }
    expect(read(latest), await columnsByTable(db));
    expect(read(1)['events'], isNot(contains('rrule')));
    expect(read(2)['events'], containsAll(['rrule', 'exdates']));
  });
}

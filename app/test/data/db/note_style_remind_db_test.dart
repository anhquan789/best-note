import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';

/// Lược đồ v10: cột `notes.icon` (biểu tượng ghi chú) và `tasks.remind_minutes` (nhắc việc có hạn), migration v9 → v10.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 10 (bản hiện tại được kiểm ở migration_v11_test)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(10));
  });

  test('DB tạo mới: notes.icon mặc định rỗng không null; tasks.remind_minutes cho phép null', () async {
    final db = memoryDb();
    final notes = {for (final c in await db.raw('pragma table_info(notes)')) c['name']! as String: c};
    expect(notes['icon']!['notnull'], 1);
    expect(notes['icon']!['dflt_value'], "''");
    final tasks = {for (final c in await db.raw('pragma table_info(tasks)')) c['name']! as String: c};
    expect(tasks['remind_minutes']!['notnull'], 0);
  });

  test('biểu tượng ghi chú khứ hồi qua DAO (insert, upsert, danh sách)', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1').copyWith(icon: 'star'));
    expect((await db.notes.byId('n1'))!.icon, 'star');
    await db.notes.upsert(note('n1').copyWith(icon: 'globe', colorIndex: 2));
    final n = (await db.notes.listActive()).single;
    expect((n.icon, n.colorIndex), ('globe', 2));
  });

  test('mức nhắc của việc khứ hồi qua DAO: null mặc định, 15 lưu được, đổi và bỏ được', () async {
    final db = memoryDb();
    await db.tasks.upsert(DayTask.dated(id: 'a', title: 'A', dueDate: DateTime.utc(2026, 12, 5)));
    await db.tasks.upsert(DayTask.timed(id: 'b', title: 'B', dueUtc: DateTime.utc(2026, 12, 5, 3), tz: 'Asia/Ho_Chi_Minh', remindMinutes: 15));
    expect((await db.tasks.byId('a'))!.remindMinutes, isNull);
    expect((await db.tasks.byId('b'))!.remindMinutes, 15);
    await db.tasks.upsert((await db.tasks.byId('b'))!.copyWith(remindMinutes: 60));
    expect((await db.tasks.byId('b'))!.remindMinutes, 60);
    await db.tasks.upsert((await db.tasks.byId('b'))!.copyWith(clearRemind: true));
    expect((await db.tasks.byId('b'))!.remindMinutes, isNull);
  });

  test('payload của việc mang mức nhắc khi có, bỏ khóa khi không', () {
    final withRemind = taskPayload(DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 12, 5), remindMinutes: 15));
    expect(withRemind['remindMinutes'], 15);
    expect(taskPayload(DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 12, 5))).containsKey('remindMinutes'), isFalse);
  });

  test('nâng cấp v9 → v10: ghi chú và việc cũ giữ nguyên (biểu tượng rỗng, không nhắc), ghi được dữ liệu mới', () async {
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.notes.insert(note('n1', title: 'Cũ', colorIndex: 3));
    await first.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc cũ', dueDate: DateTime.utc(2026, 12, 5)));
    await first.close();
    raw.execute('ALTER TABLE notes DROP COLUMN icon');
    raw.execute('ALTER TABLE outbox DROP COLUMN base_doc'); // cột của v11: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // cột của v12: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE tasks DROP COLUMN remind_minutes');
    raw.execute('PRAGMA user_version = 9');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    final n = (await db.notes.byId('n1'))!;
    expect((n.doc.title, n.colorIndex, n.icon), ('Cũ', 3, ''));
    expect((await db.tasks.byId('k1'))!.remindMinutes, isNull);
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    await db.tasks.upsert((await db.tasks.byId('k1'))!.copyWith(remindMinutes: 0));
    expect((await db.tasks.byId('k1'))!.remindMinutes, 0);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
  });
}

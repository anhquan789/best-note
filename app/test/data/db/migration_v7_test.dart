import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'migration_test.dart' show columnsByTable;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 7 (bản hiện tại được kiểm ở migration_v8_test)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(7));
  });

  test('DB tạo mới có bảng event_notes (sự kiện, lần xảy ra, ghi chú) và khóa chính theo (sự kiện, lần xảy ra)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final cols = await columnsByTable(db);
    expect(cols['event_notes'], {'event_id', 'occurrence_ms', 'note_id'});
    final pk = [for (final c in await db.raw('pragma table_info(event_notes)')) if ((c['pk'] as int) > 0) c['name']];
    expect(pk, containsAll(['event_id', 'occurrence_ms']));
  });

  test('nâng cấp v6 → v7: dữ liệu cũ giữ nguyên, bảng event_notes mới rỗng và dùng được ngay', () async {
    // DB đang ở phiên bản 6: tạo lược đồ mới nhất, bỏ bảng event_notes, đặt user_version = 6 rồi mở lại để chạy migration.
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc cũ', dueDate: DateTime.utc(2026, 11, 20), revision: 3));
    await first.close();
    raw.execute('DROP TABLE note_attachments'); // bảng của v8: DB giả lập v6 chưa có
    raw.execute('ALTER TABLE note_blocks DROP COLUMN highlight'); // cột của v9: DB giả lập v6 chưa có
    raw.execute('ALTER TABLE notes DROP COLUMN icon'); // cột của v10: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE outbox DROP COLUMN base_doc'); // cột của v11: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // cột của v12: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE tasks DROP COLUMN remind_minutes');
    raw.execute('DROP TABLE event_notes');
    raw.execute('PRAGMA user_version = 6');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    expect((await db.tasks.byId('k1'))!.revision, 3);
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
    final repo = DriftEventNotesRepository(db);
    expect(await repo.load(), isEmpty);
    await repo.link(const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'));
    expect((await repo.load()).single.noteId, 'n1');
  });
}

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';
import 'migration_test.dart' show columnsByTable;

/// Lát 5 (Q159): bảng `sync_cursors` lưu con trỏ kéo về theo từng bộ sưu tập.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 13 (bảng sync_cursors)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(13));
  });

  test('DB tạo mới có bảng sync_cursors với cột entity, updated_at_us, doc_id', () async {
    final db = memoryDb();
    expect((await columnsByTable(db))['sync_cursors'], {'workspace_id', 'entity', 'updated_at_us', 'doc_id'});
  });

  test('con trỏ: chưa có thì null; đặt rồi đọc lại đúng (giữ độ chính xác micro giây); đặt lại thì ghi đè; mỗi bộ sưu tập một con trỏ', () async {
    final db = memoryDb();
    expect(await db.syncCursors.get('notes'), isNull);
    final t = DateTime.utc(2026, 12, 16, 8, 30, 15, 123, 456);
    await db.syncCursors.set('notes', DocCursor(t, 'n42'));
    await db.syncCursors.set('folders', DocCursor(DateTime.utc(2026, 1, 1), 'f1'));
    final c = (await db.syncCursors.get('notes'))!;
    expect(c.updatedAt, t);
    expect(c.updatedAt.microsecond, 456);
    expect(c.docId, 'n42');
    await db.syncCursors.set('notes', DocCursor(t.add(const Duration(seconds: 1)), 'n43'));
    expect((await db.syncCursors.get('notes'))!.docId, 'n43');
    expect((await db.syncCursors.get('folders'))!.docId, 'f1');
  });

  test('xóa con trỏ (đổi tài khoản/đặt lại đồng bộ): kéo lại từ đầu', () async {
    final db = memoryDb();
    await db.syncCursors.set('notes', DocCursor(DateTime.utc(2026), 'x'));
    await db.syncCursors.clear();
    expect(await db.syncCursors.get('notes'), isNull);
  });

  test('nâng cấp v12 → v13: dữ liệu cũ giữ nguyên, có bảng sync_cursors và ghi được', () async {
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.notes.upsert(note('cu'));
    await first.close();
    raw.execute('DROP TABLE sync_cursors'); // DB giả lập v12 chưa có bảng
    raw.execute('PRAGMA user_version = 12');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    expect((await db.notes.byId('cu'))!.doc.title, 'Họp kế hoạch');
    expect((await columnsByTable(db))['sync_cursors'], isNotNull);
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
    await db.syncCursors.set('notes', DocCursor(DateTime.utc(2026), 'a'));
    expect((await db.syncCursors.get('notes'))!.docId, 'a');
  });
}

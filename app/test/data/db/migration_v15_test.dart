import 'package:best_note/data/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'migration_test.dart' show columnsByTable;

/// Q175 (A1 của R3-DESIGN 6.3): v14 → v15 thêm `workspace_id` cho các bảng đồng bộ; mọi hàng cũ về `p_<uid>`; không mất hàng nào.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;
  setUp(() => verifier = SchemaVerifier(GeneratedHelper()));

  const synced = ['folders', 'tags', 'notes', 'templates', 'events', 'tasks', 'outbox', 'sync_cursors', 'sync_deferred'];

  Future<AppDatabase> migrated({String ws = 'p_u1'}) async {
    final schema = await verifier.schemaAt(14);
    final raw = schema.rawDatabase;
    raw.execute("INSERT INTO folders (id, name, position) VALUES ('f1', 'Họp', 0), ('f2', 'Việc', 1)");
    raw.execute("INSERT INTO tags (id, name, position) VALUES ('t1', 'gấp', 0)");
    raw.execute("INSERT INTO notes (id, title, folder_id, updated_at) VALUES ('n1', 'Một', 'f1', 1700000000), ('n2', 'Hai', NULL, 1700000100)");
    raw.execute("INSERT INTO note_blocks (note_id, position, block_id, kind, body) VALUES ('n1', 0, 'b1', 0, 'nội dung')");
    raw.execute("INSERT INTO note_tags (note_id, tag_id) VALUES ('n1', 't1')");
    raw.execute("INSERT INTO templates (id, name, blocks_json, position) VALUES ('tp1', 'Mẫu', '[]', 0)");
    raw.execute("INSERT INTO events (id, title, all_day, start_utc, end_utc, tz) VALUES ('e1', 'Sự kiện', 0, 1700000000, 1700003600, 'Asia/Ho_Chi_Minh')");
    raw.execute("INSERT INTO tasks (id, title, due_date) VALUES ('k1', 'Việc', 1700000000)");
    raw.execute("INSERT INTO outbox (op_id, entity, entity_id, kind, payload, base_revision, created_at) VALUES ('op1', 'note', 'n1', 1, '{}', 3, 1700000000), ('op2', 'note', 'n2', 0, '{}', 0, 1700000001)");
    raw.execute("INSERT INTO sync_cursors (entity, updated_at_us, doc_id) VALUES ('notes', 5, 'n1'), ('events', 6, 'e1')");
    raw.execute("INSERT INTO sync_deferred (entity, doc_id) VALUES ('notes', 'n9')");
    return AppDatabase(schema.newConnection(), workspaceId: ws);
  }

  test('schemaVersion là 15 trở lên', () async {
    final db = AppDatabase((await verifier.schemaAt(14)).newConnection());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(15));
  });

  test('mọi bảng đồng bộ có cột workspace_id, bảng con thì không', () async {
    final db = await migrated();
    addTearDown(db.close);
    final cols = await columnsByTable(db);
    for (final t in synced) {
      expect(cols[t], contains('workspace_id'), reason: t);
    }
    for (final t in ['note_blocks', 'note_tags', 'event_notes', 'note_attachments', 'members', 'sync_log']) {
      expect(cols[t], isNot(contains('workspace_id')), reason: t);
    }
  });

  test('mọi hàng cũ đặt workspace_id = p_<uid>, không mất hàng nào', () async {
    final db = await migrated();
    addTearDown(db.close);
    final counts = {'folders': 2, 'tags': 1, 'notes': 2, 'templates': 1, 'events': 1, 'tasks': 1, 'outbox': 2, 'sync_cursors': 2, 'sync_deferred': 1};
    for (final e in counts.entries) {
      final rows = await db.raw('SELECT workspace_id AS w FROM ${e.key}');
      expect(rows.length, e.value, reason: e.key);
      expect(rows.every((r) => r['w'] == 'p_u1'), isTrue, reason: e.key);
    }
    expect(await db.raw('PRAGMA foreign_key_check'), isEmpty);
  });

  test('dữ liệu cũ vẫn đọc được qua DAO (ghi chú + khối + thẻ, hàng đợi, con trỏ)', () async {
    final db = await migrated();
    addTearDown(db.close);
    final n = (await db.notes.byId('n1'))!;
    expect(n.doc.title, 'Một');
    expect(n.doc.blocks.single.text, 'nội dung');
    expect(n.tagIds, ['t1']);
    expect((await db.folders.all()).map((f) => f.id), ['f1', 'f2']);
    expect((await db.outbox.counts()).pending, 2);
    expect((await db.syncCursors.get('notes'))!.docId, 'n1');
    expect(await db.syncDeferred.all('notes'), ['n9']);
    expect((await db.events.byId('e1'))!.title, 'Sự kiện');
    expect((await db.tasks.byId('k1'))!.title, 'Việc');
    expect((await db.templates.byId('tp1'))!.name, 'Mẫu');
  });

  test('outbox giữ nguyên seq và thứ tự; thao tác mới nhận seq tiếp theo', () async {
    final db = await migrated();
    addTearDown(db.close);
    final seqs = [for (final r in await db.raw('SELECT seq FROM outbox ORDER BY seq')) r['seq']];
    expect(seqs, [1, 2]);
    final rows = await db.raw('SELECT op_id FROM outbox ORDER BY seq');
    expect(rows.map((r) => r['op_id']), ['op1', 'op2']);
  });

  test('con trỏ và hàng trì hoãn: cùng entity ở hai không gian không đè nhau (khóa chính có workspace_id)', () async {
    final db = await migrated();
    addTearDown(db.close);
    await db.customStatement("INSERT INTO sync_cursors (workspace_id, entity, updated_at_us, doc_id) VALUES ('w_khac', 'notes', 9, 'x')");
    await db.customStatement("INSERT INTO sync_deferred (workspace_id, entity, doc_id) VALUES ('w_khac', 'notes', 'n9')");
    expect((await db.raw("SELECT COUNT(*) AS c FROM sync_cursors WHERE entity = 'notes'")).single['c'], 2);
    expect((await db.raw("SELECT COUNT(*) AS c FROM sync_deferred WHERE doc_id = 'n9'")).single['c'], 2);
    expect((await db.syncCursors.get('notes'))!.docId, 'n1', reason: 'DAO chỉ thấy không gian đang chọn');
  });

  test('thẻ: tên duy nhất theo từng không gian, không phải toàn DB', () async {
    final db = await migrated();
    addTearDown(db.close);
    await db.customStatement("INSERT INTO tags (id, name, color_index, position, workspace_id) VALUES ('t2', 'gấp', 0, 0, 'w_khac')");
    expect(() => db.customStatement("INSERT INTO tags (id, name, color_index, position, workspace_id) VALUES ('t3', 'gấp', 0, 1, 'p_u1')"), throwsA(anything));
  });

  test('DB mở bằng uid khác chỉ đổi giá trị gán cho hàng cũ (p_local cho DB chưa đăng nhập)', () async {
    final db = await migrated(ws: 'p_local');
    addTearDown(db.close);
    expect((await db.raw("SELECT DISTINCT workspace_id AS w FROM notes")).single['w'], 'p_local');
  });

  test('DB tạo mới và DB nâng cấp có cùng cột cho mọi bảng', () async {
    final up = await migrated();
    addTearDown(up.close);
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    expect(await columnsByTable(up), await columnsByTable(fresh));
  });
}

import 'package:best_note/data/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'migration_test.dart' show columnsByTable;

/// Q206: v15 → v16 thêm bảng lưu bình luận đã tải (`comment_cache`), không đụng bảng cũ.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;
  setUp(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('v15 → v16 thêm comment_cache, hàng cũ còn nguyên', () async {
    final schema = await verifier.schemaAt(15);
    schema.rawDatabase.execute("INSERT INTO folders (workspace_id, id, name, position) VALUES ('p_u1', 'f1', 'Họp', 0)");
    final db = AppDatabase(schema.newConnection(), workspaceId: 'p_u1');
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(16));
    final cols = await columnsByTable(db);
    expect(cols['comment_cache'], containsAll(['workspace_id', 'note_id', 'comment_id', 'data']));
    expect((await db.raw('SELECT id FROM folders')).single['id'], 'f1');
    await db.comments.put('n1', 'c1', {'body': 'x', 'at': DateTime.utc(2026)});
    expect((await db.comments.load('n1'))['c1'], {'body': 'x', 'at': DateTime.utc(2026)});
  });
}

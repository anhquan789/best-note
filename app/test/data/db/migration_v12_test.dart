import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';
import 'migration_test.dart' show columnsByTable;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion không thấp hơn 12 (cột spans của note_blocks)', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, greaterThanOrEqualTo(12));
  });

  test('DB tạo mới: note_blocks có cột spans; định dạng chữ trong dòng lưu và đọc lại đúng', () async {
    final db = memoryDb();
    expect((await columnsByTable(db))['note_blocks'], contains('spans'));
    final spans = [const StyleSpan(0, 3, styleBold), const StyleSpan(4, 7, styleItalic | styleUnderline)];
    await db.notes.upsert(note('n1', blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'abc def ghi', spans: spans), const DocBlock(id: 'b2', kind: DocBlockKind.task, text: 'Việc')]));
    final r = (await db.notes.byId('n1'))!;
    expect(r.doc.blocks[0].spans, spans);
    expect(r.doc.blocks[1].spans, isEmpty);
  });

  test('định dạng chữ bị cắt theo độ dài chữ khi đọc (dữ liệu lệch không làm sập)', () async {
    final db = memoryDb();
    await db.notes.upsert(note('n1', blocks: [const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'abc')]));
    await db.customStatement("UPDATE note_blocks SET spans = '[[0,99,1]]' WHERE block_id = 'b1'");
    expect((await db.notes.byId('n1'))!.doc.blocks.single.spans, [const StyleSpan(0, 3, styleBold)]);
    await db.customStatement("UPDATE note_blocks SET spans = 'hỏng' WHERE block_id = 'b1'");
    expect((await db.notes.byId('n1'))!.doc.blocks.single.spans, isEmpty);
  });

  test('nâng cấp v11 → v12: ghi chú cũ giữ nguyên chữ, spans rỗng, và ghi được định dạng mới', () async {
    final raw = sql.sqlite3.openInMemory();
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.notes.upsert(note('cu', blocks: [const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Họp kế hoạch', highlight: 2)]));
    await first.close();
    raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // DB giả lập v11 chưa có cột
    raw.execute('PRAGMA user_version = 11');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    final old = (await db.notes.byId('cu'))!.doc.blocks.single;
    expect((old.text, old.highlight), ('Họp kế hoạch', 2));
    expect(old.spans, isEmpty);
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
    await db.notes.upsert(note('cu', blocks: [const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Họp kế hoạch', spans: [StyleSpan(0, 3, styleBold)])]));
    expect((await db.notes.byId('cu'))!.doc.blocks.single.spans, [const StyleSpan(0, 3, styleBold)]);
  });
}

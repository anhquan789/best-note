import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/utils/note_table.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';

/// Lưu kiểu chữ, tô sáng và bảng của khối trong Drift (cột mới `highlight`, bảng lưu JSON ở `body`), migration v8 → v9 và tương thích bản cũ.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const blocks = [
    DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Tiêu đề'),
    DocBlock(id: 'b', kind: DocBlockKind.subheading, text: 'Phụ', highlight: 2),
    DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: 'Nội dung', highlight: 5),
    DocBlock(id: 'd', kind: DocBlockKind.mono, text: 'flutter test\n--coverage'),
    DocBlock(id: 'e', kind: DocBlockKind.task, text: 'Việc', done: true, highlight: 1),
    DocBlock(id: 'f', kind: DocBlockKind.table, cells: [
      ['Hạng mục', 'Giá'],
      ['In ấn', '45.000'],
      ['日本語', '😀'],
    ], headerRow: false),
  ];

  test('khứ hồi qua DB: kiểu chữ, tô sáng, việc xong, bảng (ô, hàng tiêu đề) và thứ tự khối', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1', blocks: blocks));
    final back = (await db.notes.byId('n1'))!.doc.blocks;
    expect([for (final b in back) (b.id, b.kind, b.text, b.done, b.highlight)], [
      ('a', DocBlockKind.heading, 'Tiêu đề', false, 0),
      ('b', DocBlockKind.subheading, 'Phụ', false, 2),
      ('c', DocBlockKind.paragraph, 'Nội dung', false, 5),
      ('d', DocBlockKind.mono, 'flutter test\n--coverage', false, 0),
      ('e', DocBlockKind.task, 'Việc', true, 1),
      ('f', DocBlockKind.table, '', false, 0),
    ]);
    expect(back[5].cells, blocks[5].cells);
    expect(back[5].headerRow, isFalse);
  });

  test('upsert thay toàn bộ khối: đổi tô sáng và sửa ô bảng được lưu', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1', blocks: blocks));
    final edited = [blocks[0], blocks[1].copyWith(highlight: 0), blocks[5].copyWith(cells: setCell(blocks[5].cells, 1, 1, '99.000'), headerRow: true)];
    await db.notes.upsert(note('n1', blocks: edited));
    final back = (await db.notes.byId('n1'))!.doc.blocks;
    expect(back.length, 3);
    expect(back[1].highlight, 0);
    expect(back[2].cells[1][1], '99.000');
    expect(back[2].headerRow, isTrue);
  });

  test('bảng được lưu trong cột body dạng JSON mà decodeTable đọc được (không cần cột riêng cho ô)', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1', blocks: [blocks[5]]));
    final row = (await db.raw("select kind, body from note_blocks where block_id = 'f'")).single;
    expect(row['kind'], DocBlockKind.table.index);
    expect(decodeTable(row['body']! as String).cells, blocks[5].cells);
  });

  test('chỉ số kiểu khối cũ không đổi (dữ liệu đã lưu vẫn đọc đúng): heading 0, paragraph 1, task 2; kiểu mới ở cuối', () {
    expect(DocBlockKind.heading.index, 0);
    expect(DocBlockKind.paragraph.index, 1);
    expect(DocBlockKind.task.index, 2);
    expect(DocBlockKind.values.skip(3).map((k) => k.name), ['subheading', 'mono', 'table']);
  });

  test('ghi chú rỗng chữ nhưng có bảng có nội dung không bị coi là rỗng', () {
    const d = NoteDocument(id: 'n', title: '', blocks: [
      DocBlock(id: 't', kind: DocBlockKind.table, cells: [
        ['x'],
      ]),
    ]);
    expect(d.isEmpty, isFalse);
    const e = NoteDocument(id: 'n', title: '', blocks: [DocBlock(id: 't', kind: DocBlockKind.table, cells: [[''], ['']])]);
    expect(e.isEmpty, isTrue);
  });

  group('migration v8 → v9', () {
    test('schemaVersion không thấp hơn 9 (bản hiện tại được kiểm ở note_style_remind_db_test)', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(db.schemaVersion, greaterThanOrEqualTo(9));
    });

    test('DB tạo mới có cột highlight (mặc định 0) ở note_blocks', () async {
      final db = memoryDb();
      final cols = {for (final c in await db.raw('pragma table_info(note_blocks)')) c['name']! as String: c};
      expect(cols.keys, containsAll(['note_id', 'position', 'block_id', 'kind', 'body', 'done', 'highlight']));
      expect(cols['highlight']!['dflt_value'], '0');
      expect(cols['highlight']!['notnull'], 1);
    });

    test('nâng cấp v8 → v9: khối cũ giữ nguyên (tô sáng 0), ghi chú mới lưu được tô sáng và bảng', () async {
      final raw = sql.sqlite3.openInMemory();
      final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
      await first.notes.insert(note('n1', title: 'Cũ', blocks: [
        const DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Mục'),
        const DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Việc', done: true),
      ]));
      await first.close();
      raw.execute('ALTER TABLE note_blocks DROP COLUMN highlight');
      raw.execute('ALTER TABLE notes DROP COLUMN icon'); // cột của v10: DB giả lập cũ chưa có
      raw.execute('ALTER TABLE outbox DROP COLUMN base_doc'); // cột của v11: DB giả lập cũ chưa có
      raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // cột của v12: DB giả lập cũ chưa có
      raw.execute('ALTER TABLE tasks DROP COLUMN remind_minutes');
      raw.execute('PRAGMA user_version = 8');
      final db = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(db.close);
      final old = (await db.notes.byId('n1'))!.doc;
      expect(old.title, 'Cũ');
      expect([for (final b in old.blocks) (b.id, b.kind, b.text, b.done, b.highlight)], [('a', DocBlockKind.heading, 'Mục', false, 0), ('b', DocBlockKind.task, 'Việc', true, 0)]);
      expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
      await db.notes.insert(note('n2', blocks: blocks));
      expect((await db.notes.byId('n2'))!.doc.blocks[1].highlight, 2);
      expect(await db.raw('pragma foreign_key_check'), isEmpty);
    });

    test('drift_schema_v9.json có trong repo và khớp cột note_blocks của DB thật', () async {
      final f = File('drift_schemas/drift_schema_v9.json');
      expect(f.existsSync(), isTrue, reason: 'chạy `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas`');
      final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final t = (json['entities'] as List).cast<Map<String, dynamic>>().firstWhere((e) => e['type'] == 'table' && (e['data'] as Map)['name'] == 'note_blocks')['data'] as Map;
      final inJson = {for (final c in (t['columns'] as List)) (c as Map)['name'] as String};
      final db = memoryDb();
      final inDb = {for (final c in await db.raw('pragma table_info(note_blocks)')) c['name']! as String};
      // Cột thêm sau v9 (v12: spans) không có trong file v9.
      expect(inJson, inDb.difference({'spans'}));
    });
  });
}

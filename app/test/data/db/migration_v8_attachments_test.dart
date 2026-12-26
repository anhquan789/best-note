import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';

/// Migration v7 → v8 (bảng `note_attachments`, WP-02): dữ liệu cũ giữ nguyên, tạo được tệp đính kèm sau khi nâng,
/// và `drift_schemas/drift_schema_v8.json` khớp DB thật (cột, kiểu, ràng buộc, chỉ mục) của bảng mới.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final nov2 = DateTime.utc(2026, 11, 2, 2);

  /// DB đã có dữ liệu ở nhiều bảng, rồi lùi về dạng v7 (chưa có `note_attachments`) và mở lại để chạy bước nâng cấp.
  Future<AppDatabase> openUpgradedFromV7(sql.Database raw, {bool closeRaw = true}) async {
    final first = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await first.raw('select 1');
    await first.folders.insert(folder('f1', name: 'Họp hằng tuần'));
    await first.tags.insert(tag('t1', 'kế-hoạch'));
    await first.notes.insert(note('n1', title: 'Họp kế hoạch quý 4', folderId: 'f1', pinned: true, tagIds: ['t1'], colorIndex: 3));
    await first.notes.insert(note('n2', title: '設計メモ'));
    await first.events.upsert(CalendarEvent.timed(id: 'e1', title: 'Họp tuần', startUtc: nov2, endUtc: nov2.add(const Duration(hours: 1)), tz: 'Asia/Tokyo', revision: 4));
    await first.eventNotes.upsert(const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'));
    await first.customStatement("INSERT INTO outbox (workspace_id, op_id, entity, entity_id, kind, payload, base_revision, created_at) VALUES ('p_local', 'op1', 'note', 'n1', 1, '{}', 1, 1)");
    await first.close();
    raw.execute('DROP TABLE note_attachments');
    raw.execute('ALTER TABLE note_blocks DROP COLUMN highlight'); // cột của v9: DB giả lập v7 chưa có
    raw.execute('ALTER TABLE notes DROP COLUMN icon'); // cột của v10: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE outbox DROP COLUMN base_doc'); // cột của v11: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE note_blocks DROP COLUMN spans'); // cột của v12: DB giả lập cũ chưa có
    raw.execute('ALTER TABLE tasks DROP COLUMN remind_minutes');
    raw.execute('PRAGMA user_version = 7');
    final db = AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: closeRaw));
    addTearDown(db.close);
    return db;
  }

  test('nâng cấp v7 → v8: dữ liệu cũ ở mọi bảng giữ nguyên, phiên bản lên 8, không lỗi khóa ngoại', () async {
    final raw = sql.sqlite3.openInMemory();
    final db = await openUpgradedFromV7(raw);
    final n1 = (await db.notes.byId('n1'))!;
    expect((n1.doc.title, n1.doc.folderId, n1.pinned, n1.colorIndex), ('Họp kế hoạch quý 4', 'f1', true, 3));
    expect(n1.tagIds, ['t1']);
    expect((await db.notes.byId('n2'))!.doc.title, '設計メモ');
    expect((await db.folders.all()).single.name, 'Họp hằng tuần');
    expect((await db.tags.all()).single.name, 'kế-hoạch');
    final e1 = (await db.events.byId('e1'))!;
    expect((e1.title, e1.tz, e1.revision), ('Họp tuần', 'Asia/Tokyo', 4));
    expect((await db.eventNotes.all()).single.noteId, 'n1');
    expect((await db.raw("select entity_id from outbox where op_id = 'op1'")).single['entity_id'], 'n1');
    expect((await db.raw('pragma user_version')).first['user_version'], db.schemaVersion);
    expect(await db.raw('select * from note_attachments'), isEmpty);
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
  });

  test('sau nâng cấp: tạo, đọc, đổi trạng thái và xóa được tệp đính kèm; xóa ghi chú kéo theo tệp (cascade)', () async {
    final db = await openUpgradedFromV7(sql.sqlite3.openInMemory());
    final a = NoteAttachment(id: 'a1', noteId: 'n1', name: 'bao-cao.pdf', sizeBytes: 2048, addedBy: 'u1', addedAt: DateTime.utc(2026, 12, 4, 7), localPath: '/tmp/bao-cao.pdf');
    await db.attachments.insert(a);
    await db.attachments.insert(NoteAttachment(id: 'a2', noteId: 'n1', name: 'anh.png', sizeBytes: 10, addedBy: 'u1', addedAt: DateTime.utc(2026, 12, 4, 8)));
    expect((await db.attachments.forNote('n1')).map((x) => x.id), ['a1', 'a2']);
    final back = (await db.attachments.byId('a1'))!;
    expect((back.name, back.sizeBytes, back.status, back.localPath, back.addedAt), ('bao-cao.pdf', 2048, AttachmentStatus.local, '/tmp/bao-cao.pdf', DateTime.utc(2026, 12, 4, 7)));
    await db.attachments.setStatus('a2', AttachmentStatus.failed);
    expect((await db.attachments.byId('a2'))!.status, AttachmentStatus.failed);
    expect(await db.attachments.delete('a1'), 1);
    await db.notes.purge('n1');
    expect(await db.attachments.forNote('n1'), isEmpty, reason: 'xóa vĩnh viễn ghi chú xóa luôn dòng đính kèm (ON DELETE CASCADE)');
    expect(await db.raw('pragma foreign_key_check'), isEmpty);
  });

  test('tệp đính kèm không gắn được vào ghi chú không tồn tại (ràng buộc khóa ngoại được bật sau nâng cấp)', () async {
    final db = await openUpgradedFromV7(sql.sqlite3.openInMemory());
    await expectLater(db.attachments.insert(NoteAttachment(id: 'x', noteId: 'khong-co', name: 'a.pdf', sizeBytes: 1, addedBy: 'u1', addedAt: DateTime.utc(2026))), throwsA(anything));
  });

  test('mở lại DB đã v8: không chạy lại bước nâng cấp, tệp đính kèm còn nguyên', () async {
    final raw = sql.sqlite3.openInMemory();
    final db = await openUpgradedFromV7(raw, closeRaw: false);
    await db.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n1', name: 'bao-cao.pdf', sizeBytes: 1, addedBy: 'u1', addedAt: DateTime.utc(2026, 12, 4)));
    await db.close();
    final again = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(again.close);
    expect((await again.attachments.forNote('n1')).single.id, 'a1');
    expect((await again.raw('pragma user_version')).first['user_version'], again.schemaVersion);
  });

  group('drift_schema_v8.json khớp DB thật', () {
    late Map<String, dynamic> table;
    late List<Map<String, dynamic>> entities;
    late AppDatabase db;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final json = jsonDecode(File('drift_schemas/drift_schema_v8.json').readAsStringSync()) as Map<String, dynamic>;
      entities = (json['entities'] as List).cast<Map<String, dynamic>>();
      table = entities.firstWhere((e) => e['type'] == 'table' && (e['data'] as Map)['name'] == 'note_attachments')['data'] as Map<String, dynamic>;
    });

    test('từng cột của note_attachments: tên, kiểu SQLite và NOT NULL đúng như file schema', () async {
      final info = {for (final c in await db.raw('pragma table_info(note_attachments)')) c['name']! as String: c};
      final cols = (table['columns'] as List).cast<Map<String, dynamic>>();
      expect(cols.map((c) => c['name']).toSet(), info.keys.toSet());
      const sqlType = {'string': 'TEXT', 'int': 'INTEGER', 'dateTime': 'INTEGER'};
      for (final c in cols) {
        final i = info[c['name']]!;
        expect(i['type'], sqlType[c['moor_type']], reason: 'kiểu cột ${c['name']}');
        expect(i['notnull'] == 1, !(c['nullable'] as bool), reason: 'NOT NULL cột ${c['name']}');
      }
    });

    test('khóa chính, khóa ngoại về notes (cascade) và giá trị mặc định khớp file schema', () async {
      final pk = [for (final c in await db.raw('pragma table_info(note_attachments)')) if (c['pk'] != 0) c['name']];
      expect(pk, (table['explicit_pk'] as List?) ?? ['id']);
      final fk = (await db.raw('pragma foreign_key_list(note_attachments)')).single;
      expect((fk['table'], fk['from'], fk['to'], fk['on_delete']), ('notes', 'note_id', 'id', 'CASCADE'));
      final defaults = {for (final c in await db.raw('pragma table_info(note_attachments)')) c['name']! as String: c['dflt_value']};
      expect(defaults['local_path'], "''");
      expect(defaults['status'], '0');
      expect(defaults['added_by'], "''");
    });

    test('chỉ mục của note_attachments trong file schema đều có trong DB, và ngược lại', () async {
      final inJson = {for (final e in entities) if (e['type'] == 'index' && (e['data'] as Map)['on'] == entities.firstWhere((t) => t['type'] == 'table' && (t['data'] as Map)['name'] == 'note_attachments')['id']) (e['data'] as Map)['name'] as String};
      final inDb = {for (final r in await db.raw("select name from sqlite_master where type='index' and tbl_name='note_attachments' and name not like 'sqlite_%'")) r['name']! as String};
      expect(inJson, {'idx_note_attachments_note'});
      expect(inDb, inJson);
    });

    test('mọi bảng và chỉ mục trong file schema v8 có trong DB, không thừa không thiếu', () async {
      final tables = {for (final e in entities) if (e['type'] == 'table') (e['data'] as Map)['name'] as String};
      final idx = {for (final e in entities) if (e['type'] == 'index') (e['data'] as Map)['name'] as String};
      final dbTables = {for (final r in await db.raw("select name from sqlite_master where type='table' and name not like 'sqlite_%'")) r['name']! as String};
      final dbIdx = {for (final r in await db.raw("select name from sqlite_master where type='index' and name not like 'sqlite_%'")) r['name']! as String};
      // Bảng thêm SAU v8 (v13: sync_cursors; v14: sync_deferred, sync_log) không thuộc file schema v8 nên không tính là thừa; mọi bảng của v8 vẫn phải có đủ và đúng.
      const addedAfterV8 = {'sync_cursors', 'sync_deferred', 'sync_log', 'comment_cache'};
      expect(dbTables.difference(addedAfterV8), tables);
      expect(dbIdx, idx);
    });
  });
}

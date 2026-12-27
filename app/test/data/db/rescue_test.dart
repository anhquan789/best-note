import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/rescue.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q329: tệp hỏng một phần thì vẫn lưu ra được phần còn đọc, không đụng tới tệp gốc.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir, temp;
  final now = DateTime.utc(2026, 12, 27, 3);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('rescue');
    temp = Directory('${dir.path}/tmp')..createSync();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// [notes] ghi chú mỗi cái một đoạn chữ, một sự kiện và một việc (việc thuộc ghi chú n2) ở không gian cá nhân; một ghi chú ở không gian chung.
  Future<File> build(int notes) async {
    final f = File('${dir.path}/a.sqlite');
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    String seq(String select) => 'WITH RECURSIVE c(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM c WHERE i < $notes) $select FROM c';
    await db.customStatement("INSERT INTO notes (id, title, updated_at, workspace_id) ${seq("SELECT 'n' || i, 'tieu-de-' || i, 1700000000, 'p_u1'")}");
    await db.customStatement("INSERT INTO note_blocks (note_id, position, block_id, kind, body) ${seq("SELECT 'n' || i, 0, 'b' || i, 0, 'noi-dung-' || i || '-' || printf('%0200d', i)")}");
    await db.customStatement("INSERT INTO events (id, title, all_day, start_utc, end_utc, tz, workspace_id) VALUES ('e1', 'hop-quy', 0, 1700000000, 1700003600, 'UTC', 'p_u1')");
    await db.customStatement("INSERT INTO tasks (id, title, done, due_date, note_id, workspace_id) VALUES ('t1', 'viec-cua-n2', 0, 1700000000, 'n2', 'p_u1')");
    await db.customStatement("INSERT INTO notes (id, title, updated_at, workspace_id) VALUES ('s1', 'ghi-chu-nhom', 1700000000, 'w9')");
    await db.close();
    return f;
  }

  void damage(File f, double at) {
    final bytes = f.readAsBytesSync();
    final from = (bytes.length * at).round() ~/ 4096 * 4096;
    bytes.fillRange(from, from + 4096 * 4, 0xAB);
    f.writeAsBytesSync(bytes);
  }

  /// Chạy cứu và khẳng định tệp gốc còn y nguyên từng byte, không để lại bản chép nào.
  Future<Rescue> run(File f, {Set<String> locked = const {}}) async {
    final before = f.readAsBytesSync();
    final r = await rescueDatabase(f, tempDir: temp, lockedNoteIds: locked, now: now);
    expect(f.readAsBytesSync(), before);
    expect(temp.listSync(), isEmpty);
    expect(dir.listSync().map((e) => e.uri.pathSegments.lastWhere((s) => s.isNotEmpty)).toSet(), {'a.sqlite', 'tmp'});
    return r;
  }

  String body(Rescue r) => utf8.decode(r.file!.bytes, allowMalformed: true); // zip không nén

  test('tệp lành: đủ mọi không gian', () async {
    final r = await run(await build(30));
    expect((r.notes, r.events, r.tasks, r.unreadable, r.locked, r.partial), (31, 1, 1, 0, 0, 0));
    expect(body(r), allOf(contains('noi-dung-30-'), contains('hop-quy'), contains('viec-cua-n2'), contains('ghi-chu-nhom'), contains('ca-nhan/'), contains('khong-gian-chung-1/')));
    expect(body(r), isNot(contains('p_u1')), reason: 'đường dẫn không chứa mã tài khoản');
  });

  for (final at in [0.3, 0.5, 0.7]) {
    test('hỏng ở $at tệp: lấy được phần còn lại và đếm được phần mất', () async {
      final f = await build(2000);
      damage(f, at);
      final r = await run(f);
      expect(r.notes, inExclusiveRange(1000, 2002));
      expect(r.unreadable + r.partial, greaterThan(0));
      expect(body(r), allOf(contains('noi-dung-1-'), contains('noi-dung-2000-')), reason: 'cả hai phía chỗ hỏng');
    });
  }

  test('ghi chú đang khóa: không đưa nội dung và việc của nó vào tệp', () async {
    final r = await run(await build(5), locked: {'n2'});
    expect((r.notes, r.tasks, r.locked), (5, 0, 2));
    expect(body(r), allOf(isNot(contains('noi-dung-2-')), isNot(contains('tieu-de-2')), isNot(contains('viec-cua-n2'))));
  });

  test('tệp không còn là SQLite: không có gì để lưu, tệp giữ nguyên', () async {
    final f = File('${dir.path}/a.sqlite')..writeAsBytesSync(List.filled(8192, 0xAB));
    final r = await run(f);
    expect(r.file, isNull);
    expect(r.notes, 0);
  });

  test('gói cứu có nhiều không gian nhập lại được: đủ ghi chú, sự kiện, việc; ghi chú trong thùng rác không sống dậy', () async {
    final f = await build(3);
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    await db.customStatement("INSERT INTO notes (id, title, updated_at, deleted_at, workspace_id) VALUES ('x', 'da-xoa', 1700000000, 1700000000, 'p_u1')");
    await db.close();
    final r = await run(f);
    final back = parseNoteImport(r.file!.fileName, r.file!.bytes);
    expect([for (final n in back.notes) n.title]..sort(), ['ghi-chu-nhom', 'tieu-de-1', 'tieu-de-2', 'tieu-de-3']);
    expect([for (final e in back.events) e.title], ['hop-quy']);
    expect([for (final t in back.tasks) t.title], ['viec-cua-n2']);
    expect(back.trashed, 1);
  });
}

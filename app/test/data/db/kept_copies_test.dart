import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/database_file_name.dart';
import 'package:best_note/data/db/kept_copies.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/rescue.dart';
import 'package:best_note/data/db/set_aside.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q340: các bản dữ liệu hỏng được giữ lại (`*.damaged-*`): liệt kê theo tài khoản, đọc lại, xóa. Tệp thật.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  final sep = Platform.pathSeparator;
  final mine = databaseFileNameFor('u1');
  final theirs = databaseFileNameFor('u2');

  setUp(() {
    dir = Directory.systemTemp.createTempSync('kept');
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  File file(String path) => File('${dir.path}$sep$path');

  Future<void> keep(String name, DateTime at, {int bytes = 10}) async {
    file(name).writeAsBytesSync(List.filled(bytes, 1));
    file('$name-wal').writeAsBytesSync(List.filled(5, 2));
    await setAsideDatabase(dir, name, now: at);
  }

  test('chỉ thấy bản của tài khoản đang mở, mới nhất trước, kèm ngày và dung lượng', () async {
    await keep(mine, DateTime.utc(2026, 12, 1, 8), bytes: 100);
    await keep(mine, DateTime.utc(2026, 12, 3, 9, 30), bytes: 200);
    await keep(theirs, DateTime.utc(2026, 12, 2));
    await keep(databaseFileNameFor('local'), DateTime.utc(2026, 12, 2));
    file('$mine.damaged-ghichu').writeAsStringSync('không phải thư mục');
    Directory('${dir.path}$sep$mine.damaged-rac').createSync();

    final got = await listKeptCopies(dir, mine);
    expect(got.map((c) => c.savedAt), [DateTime.utc(2026, 12, 3, 9, 30), DateTime.utc(2026, 12, 1, 8)]);
    expect(got.map((c) => c.bytes), [205, 105]);
    expect(got.every((c) => !c.moving && c.database != null), isTrue);
    expect((await listKeptCopies(dir, databaseFileNameFor('local'))).length, 1);
    expect(await listKeptCopies(Directory('${dir.path}${sep}khong-co'), mine), isEmpty);
  });

  test('xóa đúng một bản; tệp đang mở và bản khác còn nguyên', () async {
    await keep(mine, DateTime.utc(2026, 12, 1));
    await keep(mine, DateTime.utc(2026, 12, 2));
    file(mine).writeAsStringSync('đang mở');
    file('$mine-wal').writeAsStringSync('nhật ký đang mở');

    final got = await listKeptCopies(dir, mine);
    await deleteKeptCopy(got.first, mine);

    expect((await listKeptCopies(dir, mine)).map((c) => c.savedAt), [DateTime.utc(2026, 12, 1)]);
    expect(got.first.dir.existsSync(), isFalse);
    expect(file(mine).readAsStringSync(), 'đang mở');
    expect(file('$mine-wal').readAsStringSync(), 'nhật ký đang mở');
  });

  test('xóa hỏng giữa chừng: ném, bản vẫn còn trong danh sách, thử lại thì xóa hết', () async {
    await keep(mine, DateTime.utc(2026, 12, 1));
    final copy = (await listKeptCopies(dir, mine)).single;
    var n = 0;
    await expectLater(
      deleteKeptCopy(copy, mine, delete: (f) async => ++n == 2 ? throw FileSystemException('hỏng', f.path) : f.deleteSync()),
      throwsA(isA<FileSystemException>()),
    );
    final left = (await listKeptCopies(dir, mine)).single;
    await deleteKeptCopy(left, mine);
    expect(await listKeptCopies(dir, mine), isEmpty);
  });

  test('bản đang chuyển dở (.moving): liệt kê được nhưng không cho xóa', () async {
    final work = Directory('${dir.path}$sep$mine.damaged-20261201-000000.moving')..createSync();
    File('${work.path}$sep$mine').writeAsStringSync('dở');
    final copy = (await listKeptCopies(dir, mine)).single;
    expect(copy.moving, isTrue);
    await expectLater(deleteKeptCopy(copy, mine), throwsStateError);
    expect(File('${work.path}$sep$mine').existsSync(), isTrue);
  });

  test('không xóa thư mục không phải bản giữ lại của tài khoản này', () async {
    await keep(theirs, DateTime.utc(2026, 12, 1));
    final other = (await listKeptCopies(dir, theirs)).single;
    await expectLater(deleteKeptCopy(other, mine), throwsStateError);
    expect(other.database!.existsSync(), isTrue);
  });

  test('đọc lại được phần còn đọc của một bản giữ lại, chừa ghi chú khóa', () async {
    final db = AppDatabase(NativeDatabase(file(mine)), workspaceId: 'p_u1');
    for (final id in ['mo', 'khoa']) {
      await db.notes.insert(NoteRecord(doc: NoteDocument(id: id, title: id, revision: 1, blocks: const []), updatedAt: DateTime.utc(2026, 12, 1), authorId: 'u1'));
    }
    await db.close();
    await setAsideDatabase(dir, mine, now: DateTime.utc(2026, 12, 1));
    final copy = (await listKeptCopies(dir, mine)).single;
    final before = copy.database!.readAsBytesSync();

    final r = await rescueDatabase(copy.database!, tempDir: dir.createTempSync('tmp'), lockedNoteIds: {'khoa'}, now: DateTime.utc(2026, 12, 2));
    expect((r.notes, r.locked), (1, 1));
    expect(copy.database!.readAsBytesSync(), before);
  });
}

import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/db_health.dart';
import 'package:best_note/data/storage/orphan_attachment_sweeper.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

/// Q232: dọn một lần khi mở app các tệp đính kèm mồ côi (ghi chú bị xóa hẳn trước #597): chỉ xóa tệp trong kho đính kèm của app
/// mà không bản ghi nào (mọi không gian, mọi tài khoản trên máy) trỏ tới; tệp dưới 24 giờ giữ; lỗi đọc DB thì không xóa gì.
void main() {
  final now = DateTime.utc(2026, 12, 27, 12);
  late Directory docs, store;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('sweep_docs_');
    store = Directory(p.join(docs.path, 'attachments'))..createSync();
    addTearDown(() => docs.deleteSync(recursive: true));
  });

  File put(String name, {Duration age = const Duration(days: 3)}) {
    final f = File(p.join(store.path, name))..writeAsStringSync('x');
    f.setLastModifiedSync(now.subtract(age));
    return f;
  }

  /// Một tệp SQLite của một tài khoản, trong đó các bản ghi đính kèm trỏ tới [paths] (đủ loại trạng thái, ở các không gian khác nhau).
  Future<void> account(String file, List<String> paths, {String ws = 'p_a'}) async {
    final db = AppDatabase(NativeDatabase(File(p.join(docs.path, file))), workspaceId: ws);
    await db.customStatement('PRAGMA foreign_keys = OFF');
    var i = 0;
    for (final path in paths) {
      await db.customInsert(
        'INSERT INTO note_attachments (id, note_id, name, size_bytes, local_path, status, added_by, added_at) VALUES (?, ?, ?, 1, ?, ?, ?, 0)',
        variables: [
          Variable.withString('$file-${i++}'),
          Variable.withString('n$i'),
          Variable.withString('a'),
          Variable.withString(path),
          Variable.withInt(i % 3),
          Variable.withString('u'),
        ],
      );
    }
    await db.close();
  }

  OrphanAttachmentSweeper sweeper() => OrphanAttachmentSweeper(docsDir: docs, storeDir: store, now: () => now);

  test('xóa tệp mồ côi cũ; giữ tệp được bản ghi của MỌI tài khoản/không gian trỏ tới', () async {
    final mine = put('u1_mine.png'), other = put('u2_other.png'), shared = put('u3_shared.png'), orphan = put('u4_orphan.png'), orphan2 = put('u5_orphan.pdf');
    await account('best_note_a.sqlite', ['${store.path}/u1_mine.png']);
    await account('best_note_b.sqlite', ['${store.path}/u2_other.png'], ws: 'p_b');
    await account('best_note.sqlite', ['${store.path}/u3_shared.png', ''], ws: 'w1');
    final r = await sweeper().sweep();
    expect((r.done, r.removed), (true, 2));
    expect([mine, other, shared].every((f) => f.existsSync()), isTrue);
    expect([orphan, orphan2].any((f) => f.existsSync()), isFalse);
  });

  test('đọc cơ sở dữ liệu thật mà không đổi gì trong đó: số phiên bản cấu trúc còn nguyên, app mở lại được', () async {
    put('u1_orphan.png');
    await account('best_note_a.sqlite', []);
    final file = File(p.join(docs.path, 'best_note_a.sqlite'));
    int version() {
      final raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
      try {
        return raw.userVersion;
      } finally {
        raw.close();
      }
    }

    final before = file.readAsBytesSync(), was = version();
    expect(was, greaterThan(1));
    expect((await sweeper().sweep()).removed, 1);
    expect(version(), was, reason: 'ghi đè user_version thì lần mở sau chạy lại mọi bước nâng cấp');
    expect(listEquals(file.readAsBytesSync(), before), isTrue, reason: 'không ghi gì vào tệp');
    final again = AppDatabase(NativeDatabase(file), workspaceId: 'p_a');
    addTearDown(again.close);
    expect(await checkDatabase(again), isNull);
  });

  test('bản ghi lưu đường dẫn kho cũ (đổi thư mục app): so theo tên tệp, vẫn giữ', () async {
    final f = put('u1_a.png');
    await account('best_note_a.sqlite', ['/var/mobile/Containers/OLD-UUID/Documents/attachments/u1_a.png']);
    expect((await sweeper().sweep()).removed, 0);
    expect(f.existsSync(), isTrue);
  });

  test('tệp mới tạo dưới 24 giờ được giữ (vừa chọn, chưa kịp ghi bản ghi); đủ 24 giờ thì xóa', () async {
    final fresh = put('u1_fresh.png', age: const Duration(hours: 23)), old = put('u2_old.png', age: const Duration(hours: 25));
    await account('best_note_a.sqlite', []);
    final r = await sweeper().sweep();
    expect(r.removed, 1);
    expect(fresh.existsSync(), isTrue);
    expect(old.existsSync(), isFalse);
  });

  test('tệp đang chờ tải lên (trạng thái local) và tải lỗi (failed) vẫn có bản ghi nên được giữ', () async {
    final a = put('u1_wait.png'), b = put('u2_failed.png');
    await account('best_note_a.sqlite', ['${store.path}/u1_wait.png', '${store.path}/u2_failed.png']);
    expect((await sweeper().sweep()).removed, 0);
    expect(a.existsSync() && b.existsSync(), isTrue);
  });

  test('lỗi đọc một cơ sở dữ liệu: không xóa gì, báo chưa xong để thử lại lần mở sau', () async {
    final f = put('u1_orphan.png');
    await account('best_note_a.sqlite', []);
    File(p.join(docs.path, 'best_note_b.sqlite')).writeAsStringSync('không phải SQLite');
    final r = await sweeper().sweep();
    expect((r.done, r.removed), (false, 0));
    expect(f.existsSync(), isTrue);
  });

  test('có cơ sở dữ liệu hỏng đang được giữ lại (.damaged-*): không dọn, vì tệp có thể còn cần khôi phục', () async {
    final f = put('u1_orphan.png');
    await account('best_note_a.sqlite', []);
    Directory(p.join(docs.path, 'best_note.sqlite.damaged-20261201-000000')).createSync();
    final r = await sweeper().sweep();
    expect((r.done, r.removed), (false, 0));
    expect(f.existsSync(), isTrue);
  });

  test('thư mục con trong kho và tệp ngoài kho không bị đụng tới; chưa có kho thì xong, không làm gì', () async {
    Directory(p.join(store.path, 'sub')).createSync();
    final inSub = File(p.join(store.path, 'sub', 'x.png'))..writeAsStringSync('x');
    inSub.setLastModifiedSync(now.subtract(const Duration(days: 9)));
    final outside = File(p.join(docs.path, 'note.txt'))..writeAsStringSync('x');
    outside.setLastModifiedSync(now.subtract(const Duration(days: 9)));
    await account('best_note_a.sqlite', []);
    expect((await sweeper().sweep()).removed, 0);
    expect(inSub.existsSync() && outside.existsSync(), isTrue);
    store.deleteSync(recursive: true);
    final r = await sweeper().sweep();
    expect((r.done, r.removed), (true, 0));
  });

  group('lịch chạy khi mở app', () {
    testWidgets('không chạy ngay lúc mở app; chạy một lần sau độ trễ; xong thì không chạy lại', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var calls = 0;
      Future<SweepResult> run() async {
        calls++;
        return (done: true, removed: 3);
      }

      scheduleOrphanSweep(prefs, run, delay: const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 29));
      expect(calls, 0, reason: 'không làm chậm lúc mở app');
      await tester.pump(const Duration(seconds: 2));
      expect(calls, 1);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      scheduleOrphanSweep(prefs, run, delay: const Duration(seconds: 30));
      await tester.pump(const Duration(minutes: 5));
      expect(calls, 1, reason: 'đã dọn xong một lần thì thôi');
    });

    testWidgets('chưa xong hoặc lỗi thì lần mở sau thử lại', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var calls = 0;
      scheduleOrphanSweep(prefs, () async {
        calls++;
        return (done: false, removed: 0);
      }, delay: Duration.zero);
      await tester.pump(const Duration(seconds: 1));
      scheduleOrphanSweep(prefs, () async {
        calls++;
        throw StateError('x');
      }, delay: Duration.zero);
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 2);
    });
  });
}

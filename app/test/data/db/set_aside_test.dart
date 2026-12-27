import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/db_health.dart';
import 'package:best_note/data/db/rescue.dart';
import 'package:best_note/data/db/set_aside.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q336: tệp hỏng được đổi chỗ và giữ lại, không bao giờ xóa; đứt ở bất kỳ bước nào cũng không mất và không dính vào tệp mới.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const name = 'best_note_u1.sqlite';
  final now = DateTime.utc(2026, 12, 27, 3, 4, 5);
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('aside'));
  tearDown(() => dir.deleteSync(recursive: true));

  File file(String n) => File('${dir.path}/$n');

  /// Tệp hỏng thật, kèm nhật ký dở và wal.
  List<int> damaged() {
    final bytes = List<int>.filled(8192, 0xAB);
    file(name).writeAsBytesSync(bytes);
    file('$name-journal').writeAsStringSync('journal');
    file('$name-wal').writeAsStringSync('wal');
    return bytes;
  }

  List<String> entries() => [for (final e in dir.listSync()) e.uri.pathSegments.lastWhere((s) => s.isNotEmpty)]..sort();
  List<Directory> kept() => dir.listSync().whereType<Directory>().toList()..sort((a, b) => a.path.compareTo(b.path));

  void expectKept(Directory d, List<int> bytes) {
    expect(File('${d.path}/$name').readAsBytesSync(), bytes);
    expect(File('${d.path}/$name-journal').readAsStringSync(), 'journal');
    expect(File('${d.path}/$name-wal').readAsStringSync(), 'wal');
  }

  test('chuyển cả tệp phụ vào thư mục giữ lại; mở tệp mới được', () async {
    final bytes = damaged();
    await setAsideDatabase(dir, name, now: now);
    expect(entries(), ['$name.damaged-20261227-030405']);
    expectKept(kept().single, bytes);
    final db = AppDatabase(NativeDatabase(file(name)), workspaceId: 'p_u1');
    expect(await checkDatabase(db), isNull);
    expect(await db.knownWorkspaceIds(), isEmpty, reason: 'trống: không có gì để gửi hay xóa trên máy chủ, con trỏ kéo về làm lại từ đầu');
    await db.close();
    expectKept(kept().single, bytes);
  });

  test('làm hai lần trong cùng một giây: không đè bản giữ trước', () async {
    final first = damaged();
    await setAsideDatabase(dir, name, now: now);
    file(name).writeAsStringSync('lan-hai');
    await setAsideDatabase(dir, name, now: now);
    expect(kept().length, 2);
    expectKept(kept().first, first);
    expect(File('${kept().last.path}/$name').readAsStringSync(), 'lan-hai');
  });

  for (var fail = 0; fail < 3; fail++) {
    test('đổi tên lỗi ở bước ${fail + 1}: tệp cũ còn nguyên chỗ cũ', () async {
      final bytes = damaged();
      var i = 0;
      await expectLater(
        setAsideDatabase(dir, name, now: now, rename: (from, to) async {
          if (i++ == fail) throw const FileSystemException('full');
          await from.rename(to);
        }),
        throwsA(isA<FileSystemException>()),
      );
      expect(entries(), [name, '$name-journal', '$name-wal']);
      expect(file(name).readAsBytesSync(), bytes);
    });
  }

  for (var step = 0; step <= 3; step++) {
    test('app bị tắt sau $step lần đổi tên: mở lại thì hoặc làm nốt, hoặc còn nguyên như cũ', () async {
      final bytes = damaged();
      var i = 0;
      await expectLater(
        setAsideDatabase(dir, name, now: now, rename: (from, to) async {
          if (i++ == step) throw StateError('killed'); // không phải lỗi tệp: không có đoạn hoàn lại nào chạy
          await from.rename(to);
        }),
        throwsStateError,
      );
      await finishSetAside(dir, name);
      await finishSetAside(dir, name); // chạy lại không đổi gì
      if (step == 0) {
        expect(file(name).readAsBytesSync(), bytes, reason: 'chưa đổi gì: vẫn thấy màn báo');
        expect(entries(), [name, '$name-journal', '$name-wal']);
      } else {
        expect(entries(), ['$name.damaged-20261227-030405'], reason: 'làm nốt: không để nhật ký cũ cạnh tệp mới');
        expectKept(kept().single, bytes);
      }
    });
  }

  test('đã chuyển xong tệp chính nhưng chưa bỏ đuôi: không nuốt tệp mới tạo', () async {
    damaged();
    var i = 0;
    await setAsideDatabase(dir, name, now: now, rename: (from, to) async {
      if (i++ == 3) throw const FileSystemException('busy');
      await from.rename(to);
    });
    file(name).writeAsStringSync('tep-moi');
    await finishSetAside(dir, name);
    expect(file(name).readAsStringSync(), 'tep-moi');
    expect(entries(), [name, '$name.damaged-20261227-030405']);
  });

  test('chỉ còn việc bỏ đuôi mà không đổi được tên thư mục: vẫn mở được app, tệp mới còn nguyên', () async {
    final bytes = damaged();
    Future<void> cut(FileSystemEntity from, String to) async {
      if (from is Directory) throw const FileSystemException('busy');
      await from.rename(to);
    }

    await setAsideDatabase(dir, name, now: now, rename: cut);
    file(name).writeAsStringSync('tep-moi');
    await finishSetAside(dir, name, rename: cut); // không ném: mọi tệp cũ đã ở chỗ giữ lại
    expect(file(name).readAsStringSync(), 'tep-moi');
    expectKept(kept().single, bytes);
  });

  test('nhật ký cũ chưa chuyển được thì KHÔNG mở tệp mới cạnh nó', () async {
    final bytes = damaged();
    var i = 0;
    await expectLater(
      setAsideDatabase(dir, name, now: now, rename: (from, to) async {
        if (i++ == 1) throw StateError('killed');
        await from.rename(to);
      }),
      throwsStateError,
    );
    await expectLater(finishSetAside(dir, name, rename: (_, _) async => throw const FileSystemException('busy')), throwsA(isA<FileSystemException>()));
    expect(file(name).readAsBytesSync(), bytes);
    await finishSetAside(dir, name);
    expectKept(kept().single, bytes);
  });

  test('phần cứu đếm số thay đổi chưa gửi; không đọc được thì để trống', () async {
    final temp = Directory('${dir.path}/tmp')..createSync();
    final f = file('a.sqlite');
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    for (var i = 0; i < 3; i++) {
      await db.customStatement("INSERT INTO outbox (op_id, entity, entity_id, kind, payload, base_revision, created_at, workspace_id) VALUES ('o$i', 'note', 'n$i', 0, '{}', 0, 1700000000, 'p_u1')");
    }
    await db.close();
    expect((await rescueDatabase(f, tempDir: temp, lockedNoteIds: const {}, now: now)).unsent, 3);
    f.writeAsBytesSync(List.filled(8192, 0xAB));
    expect((await rescueDatabase(f, tempDir: temp, lockedNoteIds: const {}, now: now)).unsent, isNull);
  });
}

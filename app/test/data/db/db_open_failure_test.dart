import 'dart:io';
import 'dart:typed_data';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/database_gate.dart';
import 'package:best_note/core/widgets/trash_auto_purge.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/db_health.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/trash_purge_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

/// Q325: tệp cơ sở dữ liệu hỏng, mới hơn app hoặc nâng cấp dừng giữa chừng: không xóa, không ghi đè, nói rõ và thử lại được.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dbfail'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<File> healthy({int notes = 1}) async {
    final f = File('${dir.path}/a.sqlite');
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    await db.customStatement('WITH RECURSIVE c(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM c WHERE i < $notes) '
        "INSERT INTO notes (id, title, updated_at, workspace_id) SELECT 'n' || i, printf('%0200d', i), 1700000000, 'p_u1' FROM c");
    await db.close();
    return f;
  }

  Future<DbFailure?> check(File f) async {
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    try {
      return await checkDatabase(db);
    } finally {
      await db.close().catchError((Object _) {});
    }
  }

  void damage(File f, int from, int length) {
    final bytes = f.readAsBytesSync();
    bytes.fillRange(from, from + length, 0xAB);
    f.writeAsBytesSync(bytes);
  }

  /// Kiểm và khẳng định tệp còn y nguyên từng byte.
  Future<DbFailure?> checkUntouched(File f) async {
    final before = f.readAsBytesSync();
    final r = await check(f);
    expect(f.existsSync(), isTrue);
    expect(f.readAsBytesSync(), before);
    return r;
  }

  test('tệp lành thì không báo gì', () async => expect(await check(await healthy(notes: 50)), isNull));

  test('hỏng phần đầu tệp', () async {
    final f = await healthy(notes: 50);
    damage(f, 0, 100);
    expect(await checkUntouched(f), DbFailure.corrupt);
  });

  test('hỏng giữa tệp (mở được nhưng đọc tới trang hỏng mới lỗi)', () async {
    final f = await healthy(notes: 2000);
    damage(f, f.lengthSync() ~/ 2 ~/ 4096 * 4096, 4096 * 4);
    expect(await checkUntouched(f), DbFailure.corrupt);
  });

  test('một dòng trái ràng buộc không phải tệp hỏng: không khóa cả app', () async {
    final f = await healthy(notes: 50);
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    await db.customStatement('PRAGMA ignore_check_constraints = ON');
    await db.customStatement("UPDATE notes SET pinned = 7 WHERE id = 'n3'");
    await db.customStatement('PRAGMA ignore_check_constraints = OFF');
    final rows = await db.customSelect('PRAGMA quick_check(1)').get();
    expect(rows.single.data.values.first, isNot('ok'), reason: 'SQLite có báo dòng này');
    await db.close();
    expect(await check(f), isNull);
  });

  test('dữ liệu do bản app mới hơn tạo ra', () async {
    final f = await healthy();
    final db = AppDatabase(NativeDatabase(f), workspaceId: 'p_u1');
    await db.customStatement('PRAGMA user_version = 99');
    await db.close();
    expect(await checkUntouched(f), DbFailure.newer);
  });

  test('nâng cấp ném lỗi giữa chừng: không đổi gì, gỡ được nguyên nhân thì lần sau nâng cấp xong', () async {
    final f = File('${dir.path}/v14.sqlite');
    final raw = (await SchemaVerifier(GeneratedHelper()).schemaAt(14)).rawDatabase;
    raw.execute("INSERT INTO tags (id, name, position) VALUES ('t1', 'gấp', 0)");
    raw.execute('CREATE INDEX comment_cache ON tags (name)'); // bước 15→16 tạo bảng cùng tên sẽ ném, sau khi 14→15 đã chạy
    raw.execute("VACUUM INTO '${f.path}'");

    expect(await check(f), DbFailure.other);
    final after = sqliteColumns(f);
    expect(await after, (14, false), reason: 'phải còn nguyên bản 14');

    final fix = AppDatabase(NativeDatabase(f, enableMigrations: false), workspaceId: 'p_u1');
    await fix.customStatement('DROP INDEX comment_cache');
    await fix.close();
    expect(await check(f), isNull);
    expect(await sqliteColumns(f), (16, true));
  });

  test('phân loại lỗi hết chỗ trống', () {
    expect(classifyDbError(Exception('SqliteException(13): database or disk is full')), DbFailure.full);
    expect(classifyDbError(Exception('lạ')), DbFailure.other);
  });

  testWidgets('màn báo thay cho app, không đồng bộ; sửa xong bấm Thử lại thì vào được', (tester) async {
    late File f;
    late Uint8List good;
    await tester.runAsync(() async {
      f = await healthy();
      good = f.readAsBytesSync();
      damage(f, 0, 100);
    });
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      dbOnDiskProvider.overrideWithValue(true),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase(f)),
      syncBlockProvider.overrideWithValue(SyncBlock.none),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, builder: (context, child) => DatabaseGate(child: child!), home: const Scaffold(body: Text('HOME'))),
    ));
    await tester.pumpAndSettle();
    final vi = lookupAppLocalizations(const Locale('vi'));
    expect(find.text('HOME'), findsNothing);
    expect(find.text(vi.dbFailTitle), findsOneWidget);
    expect(find.text(vi.dbFailCorrupt), findsOneWidget);
    expect(c.read(syncEligibleProvider), isFalse);

    f.writeAsBytesSync(good);
    await tester.tap(find.byKey(const Key('db-retry')));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(c.read(syncEligibleProvider), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chưa mở được dữ liệu thì không tự dọn thùng rác; mở được rồi mới dọn', (tester) async {
    late File f;
    late Uint8List good;
    await tester.runAsync(() async {
      f = await healthy();
      good = f.readAsBytesSync();
      damage(f, 0, 100);
    });
    var runs = 0;
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      dbOnDiskProvider.overrideWithValue(true),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase(f)),
      trashAutoPurgeProvider.overrideWithValue(() async {
        runs++;
        return 0;
      }),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const TrashAutoPurge(child: SizedBox())));
    await tester.pumpAndSettle();
    expect(c.read(databaseStateProvider).failure, DbFailure.corrupt);
    expect(runs, 0);
    f.writeAsBytesSync(good);
    c.read(databaseStateProvider.notifier).retry();
    await tester.pumpAndSettle();
    expect(runs, 1);
    await tester.pumpWidget(const SizedBox());
  });
}

/// (user_version, bảng tags đã có cột workspace_id chưa), đọc mà không cho drift nâng cấp.
Future<(int, bool)> sqliteColumns(File f) async {
  final db = AppDatabase(NativeDatabase(f, enableMigrations: false), workspaceId: 'p_u1');
  try {
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    final cols = await db.customSelect("SELECT name FROM pragma_table_info('tags')").get();
    return (v.data.values.first! as int, cols.any((r) => r.data['name'] == 'workspace_id'));
  } finally {
    await db.close();
  }
}

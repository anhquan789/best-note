import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/db_health.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'leave_harness.dart' show Owner;

/// Q361: hết chỗ THẬT của SQLite trên DB trong bộ nhớ (`PRAGMA max_page_count`), không đụng tệp nào.
Future<void> fillDisk(AppDatabase db) async {
  await db.customStatement('CREATE TABLE IF NOT EXISTS filler(b BLOB)');
  final pages = (await db.customSelect('PRAGMA page_count').get()).single.data.values.single as int;
  await db.customStatement('PRAGMA max_page_count = ${pages + 1}');
  for (var size = 4096; size > 0; size ~/= 2) {
    try {
      for (var i = 0; i < 1000; i++) {
        await db.customStatement('INSERT INTO filler VALUES (zeroblob($size))');
      }
    } catch (e) {
      if (classifyDbError(e) != DbFailure.full) rethrow;
    }
  }
}

/// Giải phóng chỗ. Không xóa bảng độn: chỗ trống người dùng dọn ra cũng không làm dữ liệu khác nhỏ lại.
Future<void> freeDisk(AppDatabase db) async {
  await db.customStatement('PRAGMA max_page_count = 1000000000');
}

/// Lặp [op] tới khi nó ném lỗi (bảng nhỏ còn chỗ trong trang đang có thì vẫn ghi được vài lần). Trả lỗi và số lần đã xong.
Future<({Object error, int done})> untilFails(Future<void> Function(int i) op, {int max = 400}) async {
  for (var i = 0; i < max; i++) {
    try {
      await op(i);
    } catch (e) {
      return (error: e, done: i);
    }
  }
  throw StateError('ghi $max lần vẫn còn chỗ');
}

/// Container dùng kho Drift thật (như bản cài), DB trong bộ nhớ.
ProviderContainer realContainer([List<dynamic> extra = const []]) => ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(Owner.new),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.memory()),
      ...extra.cast(),
    ]);

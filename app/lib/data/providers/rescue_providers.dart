import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;

import '../../core/state/app_state.dart' show clockProvider;
import '../db/database_file_name.dart';
import '../db/rescue.dart';
import '../db/set_aside.dart';
import 'database_providers.dart';
import 'export_providers.dart';
import 'note_lock_providers.dart';

/// Thư mục chứa tệp cơ sở dữ liệu; test ghi đè bằng thư mục thật của máy chạy test.
final databaseDirProvider = Provider<Future<Directory> Function()>((_) => getApplicationDocumentsDirectory);

/// Đọc phần còn đọc được của tệp dữ liệu hỏng (Q329). Mọi ghi chú đang đặt khóa bị bỏ: ở màn này không mở khóa được.
final rescueRunnerProvider = Provider<Future<Rescue> Function()>((ref) => () async {
      final dir = await ref.read(databaseDirProvider)();
      return rescueDatabase(
        File(p.join(dir.path, databaseFileNameFor(ref.read(currentUserIdProvider)))),
        tempDir: await ref.read(exportTempDirProvider)(),
        lockedNoteIds: {for (final e in ref.read(noteLockSettingsProvider).entries) if (e.value.enabled) e.key},
        now: ref.read(clockProvider)(),
      );
    });

/// Đổi chỗ tệp hỏng rồi mở tệp mới, trống (Q336). Ném khi không đổi được (tệp cũ còn nguyên, màn báo vẫn đứng).
final startFreshProvider = Provider<Future<void> Function()>((ref) => () async {
      final dir = await ref.read(databaseDirProvider)();
      final name = databaseFileNameFor(ref.read(currentUserIdProvider));
      await ref.read(baseDatabaseProvider).close().catchError((Object _) {}); // tệp chưa mở được thì đóng cũng ném
      await setAsideDatabase(dir, name, now: ref.read(clockProvider)());
      ref.invalidate(baseDatabaseProvider);
    });

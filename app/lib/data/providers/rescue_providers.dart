import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;

import '../../core/state/app_state.dart' show clockProvider, viewerTzProvider;
import '../db/database_file_name.dart';
import '../db/kept_copies.dart';
import '../db/rescue.dart';
import '../db/set_aside.dart';
import 'database_providers.dart';
import 'export_providers.dart';
import 'note_lock_providers.dart';

/// Thư mục chứa tệp cơ sở dữ liệu; test ghi đè bằng thư mục thật của máy chạy test.
final databaseDirProvider = Provider<Future<Directory> Function()>((_) => getApplicationDocumentsDirectory);

/// Đọc phần còn đọc được của một tệp dữ liệu (tệp hỏng đang mở, Q329, hay bản giữ lại, Q340). Mọi ghi chú đang đặt khóa bị bỏ:
/// ở đây không mở khóa được.
final rescueFileProvider = Provider<Future<Rescue> Function(File)>((ref) => (source) async => rescueDatabase(
      source,
      tempDir: await ref.read(exportTempDirProvider)(),
      lockedNoteIds: {for (final e in ref.read(noteLockSettingsProvider).entries) if (e.value.enabled) e.key},
      now: ref.read(clockProvider)(),
      zone: ref.read(viewerTzProvider),
    ));

final rescueRunnerProvider = Provider<Future<Rescue> Function()>((ref) => () async {
      final dir = await ref.read(databaseDirProvider)();
      return ref.read(rescueFileProvider)(File(p.join(dir.path, databaseFileNameFor(ref.read(currentUserIdProvider)))));
    });

/// Bản tệp hỏng được giữ lại CỦA TÀI KHOẢN ĐANG MỞ (Q340). Đổi bản (bắt đầu lại, xóa) thì nơi đổi gọi `invalidate`.
final keptCopiesProvider = FutureProvider<List<KeptCopy>>(retry: (_, _) => null, (ref) async {
  final name = databaseFileNameFor(ref.watch(currentUserIdProvider));
  return listKeptCopies(await ref.watch(databaseDirProvider)(), name);
});

/// Cách xóa một tệp; test ghi đè để dựng lỗi giữa chừng.
final keptFileDeleteProvider = Provider<DeleteFile>((_) => defaultDeleteFile);

final deleteKeptCopyProvider = Provider<Future<void> Function(KeptCopy)>(
    (ref) => (copy) => deleteKeptCopy(copy, databaseFileNameFor(ref.read(currentUserIdProvider)), delete: ref.read(keptFileDeleteProvider)));

/// Đổi chỗ tệp hỏng rồi mở tệp mới, trống (Q336). Ném khi không đổi được (tệp cũ còn nguyên, màn báo vẫn đứng).
final startFreshProvider = Provider<Future<void> Function()>((ref) => () async {
      final dir = await ref.read(databaseDirProvider)();
      final name = databaseFileNameFor(ref.read(currentUserIdProvider));
      await ref.read(baseDatabaseProvider).close().catchError((Object _) {}); // tệp chưa mở được thì đóng cũng ném
      await setAsideDatabase(dir, name, now: ref.read(clockProvider)());
      ref.invalidate(baseDatabaseProvider);
      ref.invalidate(keptCopiesProvider);
    });

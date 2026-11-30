import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../db/open_database.dart';

/// Bật repository thật cục bộ (Drift). Mặc định chỉ bản release; test ghi đè để chạy nhánh thật trên DB trong bộ nhớ.
final useLocalDataProvider = Provider<bool>((_) => kReleaseMode);

/// Người dùng hiện tại (ghi vào `deletedBy`, tác giả). TODO(M1): lấy từ Firebase Auth; tới lúc đó là một người dùng cục bộ duy nhất.
final currentUserIdProvider = Provider<String>((_) => 'local');

/// DB cục bộ dùng chung cho mọi repository thật. Release mở file SQLite trong thư mục dữ liệu app; debug/test dùng bộ nhớ. Đóng khi provider bị hủy.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(ref.watch(useLocalDataProvider) && kReleaseMode ? openAppDatabase() : NativeDatabase.memory());
  ref.onDispose(db.close);
  return db;
});

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../db/open_database.dart';

/// DB cục bộ dùng chung cho mọi repository thật. Release mở file SQLite trong thư mục dữ liệu app; debug/test dùng bộ nhớ. Đóng khi provider bị hủy.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(kReleaseMode ? openAppDatabase() : NativeDatabase.memory());
  ref.onDispose(db.close);
  return db;
});

// coverage:ignore-file
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_file_name.dart';
import 'set_aside.dart';

/// Mở file SQLite thật trong thư mục dữ liệu của app (chỉ chạy trên thiết bị; test dùng DB trong bộ nhớ).
QueryExecutor openAppDatabase([String uid = 'local']) => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final name = databaseFileNameFor(uid);
      await finishSetAside(dir, name);
      return NativeDatabase.createInBackground(File(p.join(dir.path, name)));
    });

/// Mở DB `local` (tạo khi chưa đăng nhập) CHỈ khi tệp đã có trên đĩa; chưa có thì null (không tạo tệp rỗng). Dùng cho bộ chuyển dữ liệu vào tài khoản.
Future<QueryExecutor?> openExistingLocalDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  await finishSetAside(dir, databaseFileNameFor('local'));
  final f = File(p.join(dir.path, databaseFileNameFor('local')));
  if (!await f.exists()) return null;
  return NativeDatabase.createInBackground(f);
}

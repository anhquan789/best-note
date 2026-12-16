// coverage:ignore-file
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_file_name.dart';

/// Mở file SQLite thật trong thư mục dữ liệu của app (chỉ chạy trên thiết bị; test dùng DB trong bộ nhớ).
QueryExecutor openAppDatabase([String uid = 'local']) => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(dir.path, databaseFileNameFor(uid))));
    });

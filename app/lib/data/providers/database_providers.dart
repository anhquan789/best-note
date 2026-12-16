import 'dart:async' show Zone;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart' show sessionProvider;
import '../../core/utils/ids.dart';
import '../db/app_database.dart';
import '../sync/outbox_recorder.dart';
import 'auth_providers.dart' show authRepositoryProvider;
import 'sync_providers.dart';
import '../db/open_database.dart';

/// Bật repository thật cục bộ (Drift). Mặc định chỉ bản release; test ghi đè để chạy nhánh thật trên DB trong bộ nhớ.
final useLocalDataProvider = Provider<bool>((_) => kReleaseMode);

/// Người dùng hiện tại (ghi vào `deletedBy`, tác giả): `uid` của Firebase Auth khi đã đăng nhập, ngược lại 'local' (phiên cục bộ).
/// Dựng lại mỗi khi trạng thái đăng nhập đổi.  DB cục bộ tách theo giá trị này (`appDatabaseProvider`).
final currentUserIdProvider = Provider<String>((ref) {
  ref.watch(sessionProvider.select((s) => s.signedIn));
  final id = ref.watch(authRepositoryProvider).currentUser?.id;
  return id == null || id.isEmpty ? 'local' : id;
});

/// Cách mở DB cho một người dùng (`uid`, hoặc 'local' khi chưa đăng nhập). Release mở tệp SQLite riêng của người đó trong thư mục
/// dữ liệu app; debug/test dùng bộ nhớ. Tách ra để test kiểm việc mở theo người dùng mà không chạm đĩa.
final appDatabaseOpenerProvider = Provider<QueryExecutor Function(String uid)>((ref) {
  final onDisk = ref.watch(useLocalDataProvider) && kReleaseMode;
  return (String uid) => onDisk ? openAppDatabase(uid) : NativeDatabase.memory();
});

/// DB cục bộ dùng chung cho mọi repository thật, **riêng cho từng người dùng** (SYNC-DESIGN lát 0): đổi tài khoản trên cùng máy thì
/// mở DB khác (mọi repository dựng lại theo) và đóng DB cũ, nên người sau không thấy dữ liệu của người trước. Đóng khi provider bị hủy.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  final db = AppDatabase(ref.watch(appDatabaseOpenerProvider)(uid));
  ref.onDispose(db.close);
  return db;
});

/// Tăng mỗi lần có ghi vào DB cục bộ (qua outbox). Danh sách ghi chú đọc lại khi số này đổi, nên ghi chú vừa tạo/sửa/xóa ở màn khác
/// hiện ngay khi quay về danh sách (danh sách nằm sẵn bên dưới màn tạo nên không tự dựng lại).
class LocalWriteTick extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final localWriteTickProvider = NotifierProvider<LocalWriteTick, int>(LocalWriteTick.new);

/// Xếp thao tác ghi vào outbox (cùng giao dịch với bản ghi) cho các repository Drift ở release; mã thao tác là UUID máy khách.
final Provider<OutboxRecorder> outboxRecorderProvider = Provider<OutboxRecorder>(
  (ref) => OutboxRecorder(ref.watch(appDatabaseProvider), now: () => DateTime.now().toUtc(), newOpId: newUuid, // Chạy ở zone gốc: `onRecorded` được gọi BÊN TRONG giao dịch của Drift; việc của bộ điều phối (truy vấn, hẹn giờ) phải ở ngoài zone giao dịch.
      onRecorded: () => Zone.root.run(() {
        ref.read(localWriteTickProvider.notifier).bump();
        ref.read(syncCoordinatorProvider).onLocalWrite();
      })),
);

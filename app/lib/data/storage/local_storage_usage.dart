import '../db/app_database.dart';
import '../db/outbox_op.dart';

/// Số liệu dung lượng và số bản ghi trong DB trên máy này (SCR-SET-STORAGE).
/// Chỉ phản ánh dữ liệu thật đang có; ảnh, tệp đính kèm và bộ nhớ đệm chưa tồn tại ở bản này nên không có số liệu.
class LocalStorageUsage {
  const LocalStorageUsage({required this.dbBytes, required this.notes, required this.trashedNotes, required this.events, required this.tasks, required this.pendingChanges});

  /// Kích thước DB = số trang × cỡ trang (không phụ thuộc đường dẫn file nên dùng được cả với DB trong bộ nhớ).
  final int dbBytes;

  /// Ghi chú còn dùng / đã xóa mềm (trong thùng rác), sự kiện, việc, và thay đổi đang chờ gửi (không tính xung đột/bị từ chối).
  final int notes, trashedNotes, events, tasks, pendingChanges;
}

Future<LocalStorageUsage> readLocalStorageUsage(AppDatabase db) async {
  Future<int> one(String sql) async => ((await db.raw(sql)).first.values.first as num).toInt();
  final pages = await one('PRAGMA page_count');
  final pageSize = await one('PRAGMA page_size');
  return LocalStorageUsage(
    dbBytes: pages * pageSize,
    notes: await one('SELECT COUNT(*) FROM notes WHERE deleted_at IS NULL'),
    trashedNotes: await one('SELECT COUNT(*) FROM notes WHERE deleted_at IS NOT NULL'),
    events: await one('SELECT COUNT(*) FROM events'),
    tasks: await one('SELECT COUNT(*) FROM tasks'),
    pendingChanges: await one('SELECT COUNT(*) FROM outbox WHERE status = ${OutboxStatus.pending.index}'),
  );
}

import 'package:drift/drift.dart';

import '../../firebase/doc_store.dart';
import '../app_database.dart';

/// Con trỏ kéo về theo bộ sưu tập (SYNC-DESIGN §3.1). Ghi cùng giao dịch Drift với trang vừa áp dụng nên mất nguồn giữa chừng
/// thì lần sau tiếp tục đúng chỗ.
class SyncCursorsDao {
  SyncCursorsDao(this._db);
  final AppDatabase _db;

  Future<DocCursor?> get(String entity) async {
    final r = await (_db.select(_db.syncCursorRows)..where((t) => t.entity.equals(entity) & t.workspaceId.equals(_db.workspaceId))).getSingleOrNull();
    return r == null ? null : DocCursor(DateTime.fromMicrosecondsSinceEpoch(r.updatedAtUs, isUtc: true), r.docId);
  }

  Future<void> set(String entity, DocCursor c) => _db.into(_db.syncCursorRows).insertOnConflictUpdate(
        SyncCursorRowsCompanion.insert(workspaceId: _db.workspaceId, entity: entity, updatedAtUs: c.updatedAt.toUtc().microsecondsSinceEpoch, docId: c.docId),
      );

  /// Xóa mọi con trỏ CỦA KHÔNG GIAN ĐANG CHỌN: lần kéo sau đọc lại từ đầu (đặt lại đồng bộ).
  Future<void> clear() => (_db.delete(_db.syncCursorRows)..where((t) => t.workspaceId.equals(_db.workspaceId))).go();
}

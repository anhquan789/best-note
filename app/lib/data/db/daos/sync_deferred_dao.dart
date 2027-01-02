import 'package:drift/drift.dart';

import '../app_database.dart';

/// Tài liệu từ xa đã bị bỏ qua khi kéo (bản cục bộ còn thao tác chờ) và cần thử lại (xem `PullEngine`).
class SyncDeferredDao {
  SyncDeferredDao(this._db);
  final AppDatabase _db;

  /// Khóa (thay cho tên bộ sưu tập) của ghi chú đã ghi nhưng thiếu thẻ hay thư mục chưa kéo về (Q370).
  static const noteRefs = 'noteRefs';

  Future<bool> has(String entity, String docId) async =>
      await (_db.select(_db.syncDeferredRows)..where((t) => t.workspaceId.equals(_db.workspaceId) & t.entity.equals(entity) & t.docId.equals(docId))).getSingleOrNull() != null;

  Future<void> add(String entity, String docId) => _db.into(_db.syncDeferredRows).insertOnConflictUpdate(SyncDeferredRowsCompanion.insert(workspaceId: _db.workspaceId, entity: entity, docId: docId));

  /// Như [remove] cho cả lô, một câu lệnh.
  Future<void> removeAll(String entity, List<String> ids) =>
      (_db.delete(_db.syncDeferredRows)..where((t) => t.entity.equals(entity) & t.docId.isIn(ids) & t.workspaceId.equals(_db.workspaceId))).go();

  Future<void> remove(String entity, String docId) => (_db.delete(_db.syncDeferredRows)..where((t) => t.workspaceId.equals(_db.workspaceId) & t.entity.equals(entity) & t.docId.equals(docId))).go();

  Future<List<String>> all(String entity) async => [for (final r in await (_db.select(_db.syncDeferredRows)..where((t) => t.workspaceId.equals(_db.workspaceId) & t.entity.equals(entity))).get()) r.docId];

  Future<void> clear() => (_db.delete(_db.syncDeferredRows)..where((t) => t.workspaceId.equals(_db.workspaceId))).go();
}

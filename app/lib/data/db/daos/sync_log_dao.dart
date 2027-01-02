import 'package:drift/drift.dart' show OrderingTerm, Value;


import '../app_database.dart';

/// Một dòng nhật ký đồng bộ: chỉ loại sự việc và mã bản ghi, không bao giờ có nội dung người dùng.
class SyncLogEntry {
  const SyncLogEntry({required this.at, required this.kind, required this.entity, required this.entityId, required this.detail});
  final DateTime at;
  final String kind, entity, entityId, detail;
}

class SyncLogDao {
  SyncLogDao(this._db);
  final AppDatabase _db;

  static const keep = 200;

  /// [detail] chỉ là mã kỹ thuật ngắn (ví dụ tên trường đã gộp), không phải nội dung.
  Future<void> add(String kind, String entity, String entityId, {String detail = '', DateTime? at}) async {
    await _db.into(_db.syncLogRows).insert(SyncLogRowsCompanion.insert(atUs: (at ?? DateTime.now()).toUtc().microsecondsSinceEpoch, kind: kind, entity: entity, entityId: entityId, detail: detail.isEmpty ? const Value.absent() : Value(detail)));
    await _db.customStatement('DELETE FROM sync_log WHERE id <= (SELECT MAX(id) FROM sync_log) - $keep');
  }

  /// Mới nhất trước.
  Future<List<SyncLogEntry>> recent({int limit = 50}) async => [
        for (final r in await (_db.select(_db.syncLogRows)
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(limit))
            .get())
          SyncLogEntry(at: DateTime.fromMicrosecondsSinceEpoch(r.atUs, isUtc: true), kind: r.kind, entity: r.entity, entityId: r.entityId, detail: r.detail),
      ];
}

// coverage:ignore-file
import 'package:cloud_firestore/cloud_firestore.dart' as fs;

import 'doc_store.dart';

/// [DocStore] thật trên plugin `cloud_firestore` (lớp mỏng: chuyển đổi kiểu và ánh xạ lỗi). Hợp đồng được kiểm bằng bản trong bộ nhớ và Emulator
/// qua REST (`test/data/firebase/*_contract.dart`); lớp này CHƯA được kiểm trên Firestore thật (cần Rules đã deploy bởi chủ dự án).
class PluginDocStore implements LiveDocStore, PagedDocStore {
  PluginDocStore([this._given]);
  final fs.FirebaseFirestore? _given;

  /// Lấy instance khi thật sự dùng: dựng kho (chọn cổng nào ở provider) không được đòi Firebase đã có app.
  late final fs.FirebaseFirestore _db = _given ?? fs.FirebaseFirestore.instance;

  /// Luôn đọc từ máy chủ, không bao giờ từ cache của plugin: khi mất mạng cache trả danh sách thiếu mà không báo lỗi, làm con trỏ kéo về vượt qua
  /// thay đổi chưa tải và làm sai quyết định xóa dữ liệu máy khi mất quyền. Mất mạng thì ném [DocUnavailable]; dữ liệu ngoại tuyến là việc của Drift.
  static const _server = fs.GetOptions(source: fs.Source.server);

  static Object? _out(Object? v) {
    if (v is fs.Timestamp) return v.toDate().toUtc();
    if (v is List) return [for (final e in v) _out(e)];
    if (v is Map) return {for (final e in v.entries) '${e.key}': _out(e.value)};
    return v;
  }

  static Object? _in(Object? v) {
    if (v is ServerTimestamp) return fs.FieldValue.serverTimestamp();
    if (v is DateTime) return fs.Timestamp.fromDate(v.toUtc());
    if (v is List) return [for (final e in v) _in(e)];
    if (v is Map) return {for (final e in v.entries) '${e.key}': _in(e.value)};
    return v;
  }

  static Map<String, Object?> _map(Map<String, dynamic> m) => {for (final e in m.entries) e.key: _out(e.value)};
  static Map<String, Object?> _enc(Map<String, Object?> m) => {for (final e in m.entries) e.key: _in(e.value)};

  Future<T> _guard<T>(String op, String path, Future<T> Function() body) async {
    try {
      return await body();
    } on fs.FirebaseException catch (e) {
      switch (e.code) {
        case 'unavailable':
        case 'deadline-exceeded':
        case 'network-request-failed':
        case 'aborted':
        case 'cancelled':
        case 'internal':
        case 'resource-exhausted': // hết hạn mức: chờ rồi thử lại, không được thành "bị từ chối"
          throw const DocUnavailable();
        case 'permission-denied':
        case 'unauthenticated':
          throw DocPermissionDenied(op: op, path: path);
        case 'invalid-argument':
          throw DocInvalid(path);
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, Object?>?> get(String path) => _guard('get', path, () async {
        final d = await _db.doc(path).get(_server);
        return d.exists ? _map(d.data()!) : null;
      });

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) => _guard('where', collectionPath, () async {
        final q = isEqualTo == null ? _db.collection(collectionPath).where(field, isNull: true) : _db.collection(collectionPath).where(field, isEqualTo: _in(isEqualTo));
        return [for (final d in (await q.get(_server)).docs) DocSnap(path: d.reference.path, data: _map(d.data()))];
      });

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) => _guard('pageByUpdated', collectionPath, () async {
        var q = _db.collection(collectionPath).orderBy('updatedAt').orderBy(fs.FieldPath.documentId);
        if (after != null) q = q.startAfter([fs.Timestamp.fromDate(after.updatedAt.toUtc()), after.docId]);
        return [for (final d in (await q.limit(limit).get(_server)).docs) DocSnap(path: d.reference.path, data: _map(d.data()))];
      });

  /// Nghe bộ sưu tập. Bản từ bộ nhớ tạm của plugin (có thể thiếu) và bản còn ghi dở (giờ máy chủ đang là null) bị bỏ qua; cần sự kiện đổi siêu dữ liệu để nhận bản máy chủ xác nhận.
  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) => _db
      .collection(collectionPath)
      .orderBy(fs.FieldPath.documentId)
      .limit(limit)
      .snapshots(includeMetadataChanges: true)
      .where((q) => !q.metadata.isFromCache && !q.metadata.hasPendingWrites)
      .map((q) => [for (final d in q.docs) DocSnap(path: d.reference.path, data: _map(d.data()))])
      .handleError((Object e) {
        final code = e is fs.FirebaseException ? e.code : '';
        if (code == 'permission-denied' || code == 'unauthenticated') throw DocPermissionDenied(op: 'watch', path: collectionPath);
        throw const DocUnavailable();
      });

  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) => _guard('pageById', collectionPath, () async {
        var q = _db.collection(collectionPath).orderBy(fs.FieldPath.documentId);
        if (afterId != null) q = q.startAfter([afterId]);
        return [for (final d in (await q.limit(limit).get(_server)).docs) DocSnap(path: d.reference.path, data: _map(d.data()))];
      });

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => _guard('list', collectionPath, () async {
        final q = await _db.collection(collectionPath).limit(limit).get(_server);
        return [for (final d in q.docs) DocSnap(path: d.reference.path, data: _map(d.data()))];
      });

  @override
  Future<void> commit(List<DocWrite> writes) => _guard('commit', writes.take(3).map((w) => w.path).join(', ') + (writes.length > 3 ? ' (+${writes.length - 3})' : ''), () async {
        final b = _db.batch();
        for (final w in writes) {
          if (w.isDelete) {
            b.delete(_db.doc(w.path));
          } else {
            b.set(_db.doc(w.path), _enc(w.data), fs.SetOptions(merge: w.merge));
          }
        }
        await b.commit();
      });

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => _guard('transaction', '', () => _db.runTransaction((tx) async => body(_Txn(_db, tx))));
}

class _Txn implements DocTxn {
  _Txn(this._db, this._tx);
  final fs.FirebaseFirestore _db;
  final fs.Transaction _tx;

  @override
  Future<Map<String, Object?>?> get(String path) async {
    final d = await _tx.get(_db.doc(path));
    return d.exists ? PluginDocStore._map(d.data()!) : null;
  }

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) => _tx.set(_db.doc(path), PluginDocStore._enc(data), fs.SetOptions(merge: merge));
}

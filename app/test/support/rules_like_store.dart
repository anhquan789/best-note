import 'package:best_note/data/firebase/doc_store.dart';

/// Kho bọc ngoài kiểm phần `casMeta` của Rules cho ghi chú, sự kiện, việc (`lastBumps` 1..100, `opIds` tối đa 20, revision nối tiếp) và từ chối
/// như Rules; lần bị từ chối ghi vào [refused].
class RulesLikeStore implements DocStore {
  RulesLikeStore(this.inner);
  final DocStore inner;
  final refused = <String>[];

  @override
  Future<Map<String, Object?>?> get(String path) => inner.get(path);
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => inner.list(collectionPath, limit: limit);
  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) => inner.where(collectionPath, field, isEqualTo);
  @override
  Future<void> commit(List<DocWrite> writes) => inner.commit(writes);
  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) => inner.pageByUpdated(collectionPath, after: after, limit: limit);
  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => inner.runTransaction((txn) => body(_Checked(txn, this)));
}

class _Checked implements DocTxn {
  _Checked(this.inner, this.store);
  final DocTxn inner;
  final RulesLikeStore store;
  final _seen = <String, Map<String, Object?>?>{};

  @override
  Future<Map<String, Object?>?> get(String path) async => _seen[path] = await inner.get(path);

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) {
    final parts = path.split('/');
    if (parts.length == 4 && const ['notes', 'events', 'tasks'].contains(parts[2])) {
      final bumps = data['lastBumps'], ids = data['opIds'], old = (_seen[path]?['revision'] as int?) ?? 0;
      if (bumps is! int || bumps < 1 || bumps > 100 || (ids is List && ids.length > 20) || data['revision'] != old + bumps) {
        store.refused.add('$path: revision $old → ${data['revision']}, lastBumps $bumps');
        throw DocPermissionDenied(op: 'write', path: path);
      }
    }
    inner.set(path, data, merge: merge);
  }
}

import 'dart:async';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';

import 'rules_check.dart';

/// Kho trong bộ nhớ mở THEO NGƯỜI DÙNG (như `EmulatorDocStore(asUid:)`): cùng dữ liệu với [inner], thêm quyền đọc, ghi theo vai của
/// `firestore.rules`. Hình dạng tài liệu do [InMemoryDocStore.defaultCheck] kiểm như mọi kho.
class RulesUserStore implements LiveDocStore, PagedDocStore {
  RulesUserStore(this.inner, this.uid, {RulesCheck? rules}) : rules = rules ?? _shared;
  static final _shared = RulesCheck.load();

  final InMemoryDocStore inner;
  final String uid;
  final RulesCheck rules;

  void _canRead(String path) {
    if (!rules.canRead(uid, path, inner.peek)) throw DocPermissionDenied(op: 'read', path: path);
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    _canRead(path);
    return inner.get(path);
  }

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    _canRead(collectionPath);
    return inner.where(collectionPath, field, isEqualTo);
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    _canRead(collectionPath);
    return inner.list(collectionPath, limit: limit);
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    _canRead(collectionPath);
    return inner.pageByUpdated(collectionPath, after: after, limit: limit);
  }

  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) async {
    _canRead(collectionPath);
    return inner.pageById(collectionPath, afterId: afterId, limit: limit);
  }

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) => rules.canRead(uid, collectionPath, inner.peek)
      ? inner.watch(collectionPath, limit: limit)
      : Stream.error(DocPermissionDenied(op: 'read', path: collectionPath));

  @override
  Future<void> commit(List<DocWrite> writes) {
    // Kiểm và ghi không có `await` xen giữa: quyền kiểm trên đúng dữ liệu lô sẽ ghi lên.
    final staged = <String, Map<String, Object?>?>{};
    Map<String, Object?>? current(String path) => staged.containsKey(path) ? staged[path] : inner.peek(path);
    final befores = <Map<String, Object?>?>[], afters = <Map<String, Object?>?>[];
    for (final w in writes) {
      final before = current(w.path);
      final after = w.isDelete ? null : <String, Object?>{if (w.merge) ...?before, ...w.data};
      befores.add(before);
      afters.add(after);
      staged[w.path] = after;
    }
    for (var i = 0; i < writes.length; i++) {
      final refusal = rules.denyWrite(uid, writes[i], befores[i], afters[i], inner.peek, current);
      if (refusal != null) return Future.error(DocPermissionDenied(op: 'write', path: '${writes[i].path} ($refusal)'));
    }
    return inner.commit(writes);
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    final txn = _UserTxn(this);
    final out = await body(txn);
    await commit(txn.writes);
    return out;
  }
}

class _UserTxn implements DocTxn {
  _UserTxn(this.store);
  final RulesUserStore store;
  final writes = <DocWrite>[];

  @override
  Future<Map<String, Object?>?> get(String path) => store.get(path);

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) => writes.add(DocWrite.set(path, data, merge: merge));
}

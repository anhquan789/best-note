import 'dart:async';

import '../firebase/doc_store.dart';

/// Kiểm một lần ghi như Security Rules: [before] là tài liệu đang có (null = chưa có), [write] là lần ghi, [after] là tài liệu sau khi ghi (null =
/// xóa), [read] đọc tài liệu khác (kể cả lần ghi trước trong cùng lô). Trả lý do từ chối, hoặc null nếu cho ghi.
typedef DocWriteCheck = String? Function(DocWrite write, Map<String, Object?>? before, Map<String, Object?>? after, Map<String, Object?>? Function(String path) read);

/// Kho tài liệu trong bộ nhớ, cùng hợp đồng với bản Emulator (test chung ở `test/data/firebase/doc_store_contract.dart`).
class InMemoryDocStore implements LiveDocStore, PagedDocStore {
  InMemoryDocStore({DateTime Function()? now, this.checked = true}) : _now = now ?? (() => DateTime.now().toUtc());

  /// Kiểm như Rules cho mọi kho trong bộ nhớ (test bật ở `flutter_test_config.dart`, Q393). Null = không kiểm.
  static DocWriteCheck? defaultCheck;

  /// false: kho này không kiểm (bài cố ý dựng dữ liệu sai).
  final bool checked;
  final DateTime Function() _now;
  final _docs = <String, Map<String, Object?>>{};

  final _watches = <({String path, int limit, StreamController<List<DocSnap>> out})>[];

  /// Số người đang nghe và tổng số tài liệu đã phát cho họ (để test đo lượt đọc).
  int get watchers => _watches.length;
  int watchedReads = 0;

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) {
    if (limit > maxQueryLimit) throw ArgumentError.value(limit, 'limit', 'Firestore từ chối limit trên $maxQueryLimit');
    late final ({String path, int limit, StreamController<List<DocSnap>> out}) entry;
    final out = StreamController<List<DocSnap>>(onCancel: () => _watches.remove(entry));
    entry = (path: collectionPath, limit: limit, out: out);
    out.onListen = () {
      _watches.add(entry);
      final error = failOnListen;
      if (error == null) {
        _emit(entry);
      } else {
        out.addError(error);
      }
    };
    return out.stream;
  }

  void _emit(({String path, int limit, StreamController<List<DocSnap>> out}) w) {
    final docs = [
      for (final e in _docs.entries)
        if (_parent(e.key) == w.path) DocSnap(path: e.key, data: _copy(e.value)! as Map<String, Object?>),
    ]..sort((a, b) => a.id.compareTo(b.id));
    final page = docs.take(w.limit).toList();
    watchedReads += page.length;
    w.out.add(page);
  }

  /// Giả lập mất quyền: mọi người đang nghe nhận lỗi.
  void revoke() => failWatchers(const DocPermissionDenied());

  /// Mọi người đang nghe nhận [error].
  void failWatchers(Object error) {
    for (final w in [..._watches]) {
      w.out.addError(error);
    }
  }

  /// Khác null: người nghe mới nhận lỗi này thay vì dữ liệu.
  Object? failOnListen;

  static bool _nested(Object? v, [bool inList = false]) {
    if (v is List) return inList || v.any((e) => _nested(e, true));
    if (v is Map) return v.values.any(_nested);
    return false;
  }

  Object? _copy(Object? v) {
    if (v is List) return [for (final e in v) _copy(e)];
    if (v is Map) return {for (final e in v.entries) '${e.key}': _copy(e.value)};
    return v;
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    final d = _docs[path];
    return d == null ? null : _copy(d)! as Map<String, Object?>;
  }

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async => [
        for (final e in _docs.entries)
          if (_parent(e.key) == collectionPath && e.value.containsKey(field) && e.value[field] == isEqualTo) DocSnap(path: e.key, data: _copy(e.value)! as Map<String, Object?>),
      ];

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    final all = <DocSnap>[
      for (final e in _docs.entries)
        if (_parent(e.key) == collectionPath && e.value['updatedAt'] is DateTime) DocSnap(path: e.key, data: _copy(e.value)! as Map<String, Object?>),
    ]..sort((a, b) {
        final c = (a.data['updatedAt']! as DateTime).compareTo(b.data['updatedAt']! as DateTime);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    Iterable<DocSnap> rest = all;
    if (after != null) {
      rest = all.where((d) {
        final c = (d.data['updatedAt']! as DateTime).compareTo(after.updatedAt);
        return c > 0 || (c == 0 && d.id.compareTo(after.docId) > 0);
      });
    }
    return rest.take(limit).toList();
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async => [
        for (final e in _docs.entries)
          if (_parent(e.key) == collectionPath) DocSnap(path: e.key, data: _copy(e.value)! as Map<String, Object?>),
      ].take(limit).toList();

  /// Đi qua [list] để bản giả ghi đè [list] (mất mạng) cũng áp dụng cho trang.
  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) async {
    final all = await list(collectionPath, limit: 1 << 30)
      ..sort((a, b) => a.id.compareTo(b.id));
    return [for (final d in all) if (afterId == null || d.id.compareTo(afterId) > 0) d].take(limit).toList();
  }

  String _parent(String path) => path.substring(0, path.lastIndexOf('/'));

  @override
  Future<void> commit(List<DocWrite> writes) async {
    for (final w in writes) {
      if (!w.isDelete && _nested(w.data)) throw DocInvalid(w.path); // như Firestore: cả lô không được ghi
    }
    final stamp = _now();
    final check = checked ? defaultCheck : null;
    if (check != null) {
      // Cả lô được hay cả lô bị từ chối, như Firestore.
      final staged = <String, Map<String, Object?>?>{};
      Map<String, Object?>? current(String path) => staged.containsKey(path) ? staged[path] : _docs[path];
      for (final w in writes) {
        final before = current(w.path);
        final data = w.isDelete ? null : <String, Object?>{if (w.merge) ...?before, for (final e in w.data.entries) e.key: e.value is ServerTimestamp ? stamp : e.value};
        final refusal = check(w, before, data, current);
        if (refusal != null) throw DocPermissionDenied(op: 'write', path: '${w.path} ($refusal)');
        staged[w.path] = data;
      }
    }
    _apply(writes, stamp);
  }

  /// Đọc ngay (không chờ) cho phép kiểm quyền của test: phải xong trước khi lô được ghi.
  Map<String, Object?>? peek(String path) => _docs[path];

  /// Dựng dữ liệu máy chủ cho test, bỏ qua [defaultCheck] (như "Bearer owner" của Emulator).
  Future<void> seed(List<DocWrite> writes) async => _apply(writes, _now());

  void _apply(List<DocWrite> writes, DateTime stamp) {
    for (final w in writes) {
      _versions[w.path] = (_versions[w.path] ?? 0) + 1;
      if (w.isDelete) {
        _docs.remove(w.path);
        continue;
      }
      final data = <String, Object?>{for (final e in w.data.entries) e.key: e.value is ServerTimestamp ? stamp : _copy(e.value)};
      if (w.merge) {
        _docs[w.path] = {...?_docs[w.path], ...data};
      } else {
        _docs[w.path] = data;
      }
    }
    final touched = {for (final w in writes) _parent(w.path)};
    for (final w in [..._watches]) {
      if (touched.contains(w.path)) _emit(w);
    }
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => transact(body, get, commit);

  /// Số lần tối đa thân giao dịch được chạy (Firestore mặc định 5).
  static const maxTransactionAttempts = 5;
  final _versions = <String, int>{};

  /// Giao dịch lạc quan như Firestore (Q399): tài liệu đã đọc bị ghi trước khi lô này ghi thì chạy lại [body]; đổi mãi thì [DocUnavailable].
  /// [read], [write] là đường đọc, ghi của người gọi (kho theo người dùng chèn phép kiểm quyền). Kiểm phiên bản và ghi không có `await` xen giữa.
  Future<T> transact<T>(Future<T> Function(DocTxn txn) body, Future<Map<String, Object?>?> Function(String path) read, Future<void> Function(List<DocWrite> writes) write) async {
    for (var attempt = 0; attempt < maxTransactionAttempts; attempt++) {
      final seen = <String, int>{};
      final txn = _MemTxn((path) {
        seen.putIfAbsent(path, () => _versions[path] ?? 0);
        return read(path);
      });
      final out = await body(txn);
      if (seen.entries.any((e) => (_versions[e.key] ?? 0) != e.value)) continue;
      await write(txn.writes);
      return out;
    }
    throw const DocUnavailable();
  }
}

class _MemTxn implements DocTxn {
  _MemTxn(this._read);
  final Future<Map<String, Object?>?> Function(String path) _read;
  final writes = <DocWrite>[];

  @override
  Future<Map<String, Object?>?> get(String path) => _read(path);

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) => writes.add(DocWrite.set(path, data, merge: merge));
}

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/sync/account_deletion.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kho bọc: ghi lại mọi lệnh theo thứ tự và cho phép giả lập "dừng giữa chừng" (ném lỗi ở lệnh commit thứ N hoặc ở list).
class _SpyStore implements DocStore {
  _SpyStore(this.inner);
  final InMemoryDocStore inner;
  final log = <String>[];
  int? failOnCommit; // đếm từ 1
  var commits = 0;
  bool Function(String collectionPath)? denyList;

  @override
  Future<Map<String, Object?>?> get(String path) => inner.get(path);
  @override
  Future<List<DocSnap>> where(String c, String f, Object? v) => inner.where(c, f, v);
  @override
  Future<List<DocSnap>> pageByUpdated(String c, {DocCursor? after, required int limit}) => inner.pageByUpdated(c, after: after, limit: limit);
  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => inner.runTransaction(body);

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    log.add('list:$collectionPath');
    if (denyList?.call(collectionPath) ?? false) throw const DocPermissionDenied();
    return inner.list(collectionPath, limit: limit);
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    commits++;
    if (failOnCommit == commits) throw const DocUnavailable();
    for (final w in writes) {
      log.add('${w.isDelete ? 'del' : 'set'}:${w.path}');
    }
    return inner.commit(writes);
  }
}

const uid = 'u1';
const ws = 'workspaces/p_u1';

Future<void> seed(InMemoryDocStore s, {int notes = 3}) async {
  await s.seed([
    DocWrite.set('users/$uid', {'name': 'Lan'}),
    DocWrite.set('users/khac', {'name': 'Người khác'}),
    DocWrite.set(ws, {'name': 'Nhà', 'ownerUid': uid, 'plan': 'free', 'kind': 'personal'}),
    DocWrite.set('$ws/members/$uid', {'role': 'owner'}),
    for (var i = 0; i < notes; i++) DocWrite.set('$ws/notes/n$i', {'title': 'n$i', 'purged': i == 0}),
    DocWrite.set('$ws/events/e1', {'title': 'e'}),
    DocWrite.set('$ws/tasks/t1', {'title': 't'}),
    DocWrite.set('$ws/tags/g1', {'name': 'g'}),
    DocWrite.set('$ws/templates/m1', {'name': 'm'}),
    DocWrite.set('$ws/eventNotes/x1', {'noteId': 'n1'}),
    DocWrite.set('$ws/folders/f1', {'name': 'f'}),
    DocWrite.set('workspaces/p_khac', {'name': 'Của người khác'}),
    DocWrite.set('workspaces/p_khac/members/khac', {'role': 'owner'}),
    DocWrite.set('workspaces/p_khac/notes/n1', {'title': 'giữ nguyên'}),
  ]);
}

/// Mọi đường dẫn còn lại trong kho (kiểm "không còn gì của người dùng này").
Future<List<String>> remaining(InMemoryDocStore s) async {
  final out = <String>[];
  for (final c in ['$ws/notes', '$ws/events', '$ws/tasks', '$ws/tags', '$ws/templates', '$ws/eventNotes', '$ws/folders', '$ws/members']) {
    out.addAll((await s.list(c, limit: 1000)).map((e) => e.path));
  }
  for (final p in [ws, 'users/$uid']) {
    if (await s.get(p) != null) out.add(p);
  }
  return out;
}

/// Q163 (SYNC-DESIGN §5, hàng "Xóa tài khoản"): xóa dữ liệu đám mây ở máy khách, theo thứ tự cố định, tiếp tục được sau khi dừng giữa chừng.
void main() {
  late InMemoryDocStore mem;
  late _SpyStore store;
  setUp(() async {
    mem = InMemoryDocStore();
    store = _SpyStore(mem);
    await seed(mem);
  });

  AccountDeletionService svc({int batch = 500}) => AccountDeletionService(store: store, uid: uid, batchSize: batch);

  test('xóa sạch không gian cá nhân (kể cả tombstone), thành viên, không gian và hồ sơ; không đụng người khác', () async {
    await svc().run();
    expect(await remaining(mem), isEmpty);
    expect(await mem.get('users/khac'), isNotNull);
    expect(await mem.get('workspaces/p_khac'), isNotNull);
    expect((await mem.list('workspaces/p_khac/notes', limit: 10)).single.id, 'n1');
  });

  test('thứ tự: cờ trước hết → dữ liệu → đánh dấu đã dọn dữ liệu → thành viên → không gian → hồ sơ', () async {
    await svc().run();
    final writes = store.log.where((l) => l.startsWith('set:') || l.startsWith('del:')).toList();
    expect(writes.first, 'set:users/$uid');
    final iMember = writes.indexOf('del:$ws/members/$uid');
    final iWs = writes.indexOf('del:$ws');
    final iUser = writes.indexOf('del:users/$uid');
    final lastData = writes.lastIndexWhere((l) => l.startsWith('del:$ws/') && !l.contains('/members/'));
    expect(lastData, lessThan(iMember));
    expect(iMember, lessThan(iWs));
    expect(iWs, lessThan(iUser));
    expect(iUser, writes.length - 1);
  });

  test('cờ deletionRequestedAt là giờ máy chủ và được ghi ở users/{uid} trước khi xóa bất kỳ thứ gì', () async {
    store.failOnCommit = 2; // dừng ngay sau lệnh ghi cờ
    await expectLater(svc().run(), throwsA(isA<DocUnavailable>()));
    final u = (await mem.get('users/$uid'))!;
    expect(u['deletionRequestedAt'], isA<DateTime>());
    expect(u['name'], 'Lan', reason: 'ghi cờ bằng merge, không mất hồ sơ');
    expect(await mem.list('$ws/notes', limit: 10), hasLength(3), reason: 'chưa xóa dữ liệu nào');
  });

  test('xóa theo từng lô không quá batchSize', () async {
    await mem.seed([for (var i = 0; i < 7; i++) DocWrite.set('$ws/tags/t$i', {'name': '$i'})]);
    final sizes = <int>[];
    final counting = _CountingStore(mem, sizes);
    await AccountDeletionService(store: counting, uid: uid, batchSize: 3).run();
    expect(sizes.every((n) => n <= 3), true, reason: '$sizes');
    expect(await remaining(mem), isEmpty);
  });

  test('dừng giữa chừng (mất mạng ở lô xóa thứ N) rồi chạy lại: tiếp tục và xóa sạch', () async {
    for (var failAt = 2; failAt <= 14; failAt++) {
      mem = InMemoryDocStore();
      await seed(mem);
      store = _SpyStore(mem)..failOnCommit = failAt;
      try {
        await svc(batch: 2).run();
      } on DocUnavailable {
        // dừng giữa chừng; lần mở sau chạy lại
      }
      store = _SpyStore(mem);
      await svc(batch: 2).run();
      expect(await remaining(mem), isEmpty, reason: 'dừng ở commit $failAt rồi chạy lại phải xóa sạch');
      expect(await mem.get('workspaces/p_khac'), isNotNull);
    }
  });

  test('chạy lại khi đã đánh dấu "đã dọn dữ liệu" thì không liệt kê lại dữ liệu (thành viên có thể đã mất, Rules sẽ từ chối đọc)', () async {
    // Dừng sau khi xóa thành viên nhưng trước khi xóa không gian.
    mem = InMemoryDocStore();
    await seed(mem);
    store = _SpyStore(mem);
    final w = <String>[];
    final probe = _StopAfter(mem, 'del:$ws/members/$uid', w);
    await expectLater(AccountDeletionService(store: probe, uid: uid).run(), throwsA(isA<DocUnavailable>()));
    expect(await mem.get('$ws/members/$uid'), isNull);
    expect(await mem.get(ws), isNotNull);
    store = _SpyStore(mem)..denyList = (_) => true;
    await svc().run();
    expect(store.log.where((l) => l.startsWith('list:')), isEmpty);
    expect(await remaining(mem), isEmpty);
  });

  test('chưa từng đồng bộ (không có không gian trên máy chủ): chỉ ghi cờ rồi xóa hồ sơ, không lỗi', () async {
    mem = InMemoryDocStore();
    await mem.seed([DocWrite.set('users/$uid', {'name': 'Lan'})]);
    store = _SpyStore(mem);
    await svc().run();
    expect(await mem.get('users/$uid'), isNull);
    expect(store.log.where((l) => l.startsWith('list:')), isEmpty);
  });

  test('lỗi quyền (Rules từ chối) và lỗi mạng được ném ra nguyên dạng để giao diện báo đúng', () async {
    store.denyList = (_) => true;
    await expectLater(svc().run(), throwsA(isA<DocPermissionDenied>()));
    store = _SpyStore(mem)..failOnCommit = 1;
    await expectLater(svc().run(), throwsA(isA<DocUnavailable>()));
  });

  test('chạy hai lần liên tiếp sau khi đã xong: không lỗi, không ghi lại hồ sơ', () async {
    await svc().run();
    store = _SpyStore(mem);
    await svc().run();
    expect(await mem.get('users/$uid'), isNull);
  });
}

class _CountingStore extends _SpyStore {
  _CountingStore(super.inner, this.sizes);
  final List<int> sizes;
  @override
  Future<void> commit(List<DocWrite> writes) {
    sizes.add(writes.where((w) => w.isDelete).length);
    return super.commit(writes);
  }
}

/// Ném [DocUnavailable] ngay SAU khi áp dụng lệnh [marker].
class _StopAfter extends _SpyStore {
  _StopAfter(super.inner, this.marker, this.seen);
  final String marker;
  final List<String> seen;
  @override
  Future<void> commit(List<DocWrite> writes) async {
    await super.commit(writes);
    if (writes.any((w) => '${w.isDelete ? 'del' : 'set'}:${w.path}' == marker)) throw const DocUnavailable();
  }
}

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'firestore_remote_gateway_contract.dart' show op;

/// Kho giả cho phép chen một thay đổi NGAY SAU lúc cổng đọc danh sách ghi chú trong thư mục (mô phỏng người khác sửa/xóa đúng lúc đó).
class _RacyStore extends InMemoryDocStore {
  Future<void> Function()? afterList;
  var lists = 0;
  Object? denyCommit;
  var commits = 0;

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    final r = await super.where(collectionPath, field, isEqualTo);
    lists++;
    final hook = afterList;
    afterList = null; // chỉ chen một lần
    if (hook != null) await hook();
    return r;
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    commits++;
    if (denyCommit != null) throw denyCommit!;
    return super.commit(writes);
  }
}

/// Q239: lệnh xóa thư mục đọc danh sách ghi chú rồi mới ghi; thay đổi chen giữa không được làm mất lần sửa của người kia hay chạm tombstone.
void main() {
  const base = 'workspaces/p_u1';
  late _RacyStore store;
  late FirestoreRemoteGateway gw;

  Future<Map<String, Object?>?> doc(String p) => store.get('$base/$p');
  Future<PushResult> deleteFolder({bool toTrash = false}) => gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': toTrash}));

  setUp(() async {
    store = _RacyStore();
    gw = FirestoreRemoteGateway(store: store, uid: 'u1');
    await store.commit([
      DocWrite.set('$base/notes/a', {'title': 'A', 'folderId': 'f1', 'revision': 3, 'lastBumps': 1, 'opIds': ['x'], 'trashedAt': null}),
      DocWrite.set('$base/notes/b', {'title': 'B', 'folderId': 'f1', 'revision': 1, 'lastBumps': 1, 'opIds': ['y'], 'trashedAt': null}),
    ]);
    await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'F', 'colorIndex': 0}));
    store.commits = 0;
    store.lists = 0;
  });

  test('ghi chú bị người khác sửa (revision tăng) giữa lúc đọc và lúc ghi: đọc lại, giữ lần sửa của họ, cộng thêm đúng một revision', () async {
    store.afterList = () => store.commit([DocWrite.set('$base/notes/a', {'title': 'A (người khác sửa)', 'revision': 4, 'lastBumps': 1})]);
    expect(await deleteFolder(), isA<PushOk>());
    final a = (await doc('notes/a'))!;
    expect(a['title'], 'A (người khác sửa)', reason: 'không mất lần sửa của người kia');
    expect((a['folderId'], a['revision'], a['lastBumps']), (null, 5, 1));
    expect((await doc('folders/f1'))!['purged'], true);
  });

  test('ghi chú bị xóa hẳn giữa lúc đọc và lúc ghi: tombstone nguyên vẹn, lệnh vẫn thành công', () async {
    store.afterList = () => store.commit([DocWrite.set('$base/notes/a', {'purged': true, 'title': '', 'revision': 4})]);
    expect(await deleteFolder(), isA<PushOk>());
    final a = (await doc('notes/a'))!;
    expect((a['purged'], a['revision'], a['folderId']), (true, 4, 'f1'));
    expect((await doc('notes/b'))!['folderId'], isNull);
  });

  test('ghi chú bị chuyển sang thư mục khác giữa lúc đọc và lúc ghi: không bị kéo ra khỏi thư mục mới', () async {
    store.afterList = () => store.commit([DocWrite.set('$base/notes/a', {'folderId': 'f2', 'revision': 4})]);
    expect(await deleteFolder(), isA<PushOk>());
    expect((await doc('notes/a'))!['folderId'], 'f2');
    expect((await doc('notes/a'))!['revision'], 4);
  });

  test('ghi chú mới được chuyển VÀO thư mục trong lúc đang xóa: vòng đọc lại bắt được, có giới hạn số vòng', () async {
    store.afterList = () => store.commit([DocWrite.set('$base/notes/c', {'title': 'C', 'folderId': 'f1', 'revision': 1, 'lastBumps': 1, 'opIds': ['z']})]);
    expect(await deleteFolder(), isA<PushOk>());
    expect((await doc('notes/c'))!['folderId'], isNull);
    expect(store.lists, lessThanOrEqualTo(4), reason: 'giới hạn vòng đọc lại');
  });

  test('bị từ chối quyền thật: báo từ chối, không lặp vô hạn', () async {
    store.denyCommit = const DocPermissionDenied();
    final r = await deleteFolder();
    expect(r, isA<PushRejected>());
    expect(store.commits, lessThanOrEqualTo(2));
  });

  test('thư mục 60 ghi chú xóa được; gửi lại không tăng revision lần hai', () async {
    await store.commit([
      for (var i = 0; i < 60; i++) DocWrite.set('$base/notes/m$i', {'title': 'm$i', 'folderId': 'f1', 'revision': 1, 'lastBumps': 1, 'opIds': ['o$i']}),
    ]);
    expect(await deleteFolder(), isA<PushOk>());
    for (var i = 0; i < 60; i++) {
      final d = (await doc('notes/m$i'))!;
      expect((d['folderId'], d['revision']), (null, 2), reason: 'm$i');
    }
    expect(await deleteFolder(), isA<PushOk>());
    expect((await doc('notes/m0'))!['revision'], 2);
  });
}

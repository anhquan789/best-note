@Tags(['emulator'])
library;

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'firestore_remote_gateway_contract.dart' show op;

class _Racy extends EmulatorDocStore {
  _Racy({super.asUid});
  Future<void> Function()? afterList;

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    final r = await super.where(collectionPath, field, isEqualTo);
    final hook = afterList;
    afterList = null;
    if (hook != null) await hook();
    return r;
  }
}

/// Q239 với Rules thật: xóa thư mục khi có người sửa/xóa ghi chú đúng lúc, và thư mục lớn (Rules giới hạn số lượt đọc tài liệu mỗi lô).
void main() {
  final skip = emulatorSkipReason;

  Future<(_Racy, FirestoreRemoteGateway, String)> setup(int notes) async {
    final uid = 'fr${DateTime.now().microsecondsSinceEpoch}';
    final store = _Racy(asUid: uid);
    final gw = FirestoreRemoteGateway(store: store, uid: uid);
    await gw.ensurePersonalWorkspace('Nhà');
    expect(await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'F', 'colorIndex': 0})), isA<PushOk>());
    for (var i = 0; i < notes; i++) {
      expect(await gw.push(op('note', 'n$i', OutboxKind.create, {'id': 'n$i', 'title': 'n$i', 'folderId': 'f1', 'blocks': <Object?>[]}, base: 0)), isA<PushOk>());
    }
    return (store, gw, 'workspaces/p_$uid');
  }

  Future<PushResult> deleteFolder(FirestoreRemoteGateway gw) => gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false}));

  test('thư mục 60 ghi chú xóa được với Rules thật; gửi lại không tăng revision', () async {
    final (store, gw, base) = await setup(60);
    final r = await deleteFolder(gw);
    expect(r, isA<PushOk>(), reason: r is PushRejected ? r.reason : null);
    for (var i = 0; i < 60; i += 7) {
      final d = (await store.get('$base/notes/n$i'))!;
      expect((d['folderId'], d['revision']), (null, 2), reason: 'n$i');
    }
    expect((await store.get('$base/folders/f1'))!['purged'], true);
    expect(await deleteFolder(gw), isA<PushOk>());
    expect((await store.get('$base/notes/n0'))!['revision'], 2);
  }, skip: skip, timeout: const Timeout(Duration(minutes: 3)));

  test('người khác sửa một ghi chú đúng lúc: không bị từ chối, giữ lần sửa của họ', () async {
    final (store, gw, base) = await setup(3);
    store.afterList = () async {
      final r = await gw.push(op('note', 'n1', OutboxKind.update, {'title': 'n1 (đã sửa)'}, base: 1, opId: 'edit1'));
      expect(r, isA<PushOk>());
    };
    final r = await deleteFolder(gw);
    expect(r, isA<PushOk>(), reason: r is PushRejected ? r.reason : null);
    final n1 = (await store.get('$base/notes/n1'))!;
    expect((n1['title'], n1['folderId'], n1['revision']), ('n1 (đã sửa)', null, 3));
  }, skip: skip);

  test('người khác xóa hẳn một ghi chú đúng lúc: lệnh vẫn thành công, tombstone nguyên vẹn', () async {
    final (store, gw, base) = await setup(3);
    store.afterList = () async {
      expect(await gw.push(op('note', 'n1', OutboxKind.delete, const {}, base: 1, opId: 'del1')), isA<PushOk>());
    };
    final r = await deleteFolder(gw);
    expect(r, isA<PushOk>(), reason: r is PushRejected ? r.reason : null);
    expect((await store.get('$base/notes/n1'))!['purged'], true);
    expect((await store.get('$base/notes/n0'))!['folderId'], isNull);
  }, skip: skip);
}

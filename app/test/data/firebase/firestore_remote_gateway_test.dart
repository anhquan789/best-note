import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'firestore_remote_gateway_contract.dart';

/// Kho giả lập lỗi để kiểm việc ánh xạ lỗi sang hợp đồng của [RemoteGateway].
class _FailingStore extends InMemoryDocStore {
  _FailingStore(this.error);
  final Object error;
  @override
  Future<void> commit(List<DocWrite> writes) async => throw error;
  @override
  Future<Map<String, Object?>?> get(String path) async => throw error;
  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async => throw error;
}

void main() {
  gatewayContract('kho trong bộ nhớ', () async => InMemoryDocStore());

  group('ánh xạ lỗi', () {
    final create = op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0});
    test('kho báo mất mạng: RemoteUnavailable (thử lại sau)', () async {
      final gw = FirestoreRemoteGateway(store: _FailingStore(const DocUnavailable()), uid: 'u');
      await expectLater(gw.push(create), throwsA(isA<RemoteUnavailable>()));
    });
    test('kho báo không có quyền: PushRejected (không thử lại)', () async {
      final gw = FirestoreRemoteGateway(store: _FailingStore(const DocPermissionDenied()), uid: 'u');
      expect(await gw.push(create), isA<PushRejected>());
    });
    test('ensurePersonalWorkspace: mất mạng ném RemoteUnavailable, bị từ chối ném DocPermissionDenied', () async {
      await expectLater(FirestoreRemoteGateway(store: _FailingStore(const DocUnavailable()), uid: 'u').ensurePersonalWorkspace('x'), throwsA(isA<RemoteUnavailable>()));
      await expectLater(FirestoreRemoteGateway(store: _FailingStore(const DocPermissionDenied()), uid: 'u').ensurePersonalWorkspace('x'), throwsA(isA<DocPermissionDenied>()));
    });
    test('DocPermissionDenied mô tả thao tác và đường dẫn bị từ chối (hiện ở Chi tiết kỹ thuật)', () {
      // Tạo lúc chạy (không const) để hàm khởi tạo được lcov tính là đã chạy.
      DocPermissionDenied denied([String? op, String? path]) => DocPermissionDenied(op: op, path: path);
      expect(denied().toString(), 'DocPermissionDenied');
      expect(denied('get', 'workspaces/p_x').toString(), 'DocPermissionDenied(get workspaces/p_x)');
      expect(denied('list').toString(), 'DocPermissionDenied(list)');
    });
    test('lỗi khác không bị nuốt', () async {
      final gw = FirestoreRemoteGateway(store: _FailingStore(StateError('lạ')), uid: 'u');
      await expectLater(gw.push(create), throwsA(isA<StateError>()));
    });
  });

  group('cùng hợp đồng với cổng giả', () {
    test('cùng một thao tác thư mục: cả hai đều PushOk và gửi trùng vẫn PushOk', () async {
      final o = op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0});
      for (final RemoteGateway g in [FakeRemoteGateway(), FirestoreRemoteGateway(store: InMemoryDocStore(), uid: 'u')]) {
        expect(await g.push(o), isA<PushOk>(), reason: '${g.runtimeType}');
        expect(await g.push(o), isA<PushOk>(), reason: '${g.runtimeType} gửi trùng');
      }
    });
  });
}

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q390: lệnh TẠO bình luận gửi lại (mất phản hồi) sau khi bình luận đã được xóa hay sửa từ máy khác thì không ghi gì: không làm nó sống lại, không đè,
/// và không biến lời đã gửi thành mục "bị từ chối". Kho bộ nhớ không có Rules nên cổng đẩy phải tự nhận ra.
void main() {
  const path = 'workspaces/w/notes/n/comments/c';
  OutboxOp create({String? lastError}) => OutboxOp(
      opId: 'o', entity: 'comment', entityId: 'c', kind: OutboxKind.create, payload: '{"noteId":"n","set":{"threadId":"c","blockId":"b","quote":"q","by":"u1","body":"lời cũ"}}', baseRevision: -1, createdAt: t0, lastError: lastError);

  for (final (label, change) in <(String, Map<String, Object?>)>[('đã xóa', {'body': '', 'deleted': true}), ('đã sửa', {'body': 'lời mới'})]) {
    test('gửi lại lệnh tạo khi bình luận $label: giữ nguyên, coi là đã gửi', () async {
      final store = InMemoryDocStore();
      final gateway = FirestoreRemoteGateway(store: store, uid: 'u1', workspaceIdOverride: 'w');
      expect(await gateway.push(create()), isA<PushOk>());
      await store.commit([DocWrite.set(path, change)]);
      final before = await store.get(path);
      expect(await gateway.push(create(lastError: 'sending')), isA<PushOk>());
      expect(await store.get(path), before);
    });
  }
}

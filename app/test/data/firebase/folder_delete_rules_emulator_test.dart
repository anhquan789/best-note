@Tags(['emulator'])
library;

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'firestore_remote_gateway_contract.dart' show op;

/// Q234: xóa thư mục sửa hàng loạt các ghi chú trong thư mục trong MỘT lô; Rules từ chối cả lô nếu một ghi chú không hợp lệ. Chạy với Rules thật:
/// ghi chú từng gộp nhiều lần sửa (lastBumps 2), ghi chú đã xóa hẳn (tombstone) và ghi chú trong thùng rác cùng nằm trong thư mục.
void main() {
  final skip = emulatorSkipReason;

  test('xóa thư mục có ghi chú gộp nhiều lần sửa, ghi chú trong thùng rác và tombstone: lô được Rules chấp nhận, ghi chú ra khỏi thư mục', () async {
    final uid = 'fd${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: uid);
    final gw = FirestoreRemoteGateway(store: store, uid: uid);
    await gw.ensurePersonalWorkspace('Nhà');
    final base = 'workspaces/p_$uid';

    Map<String, Object?> note(String title) => {'id': title, 'title': title, 'folderId': 'f1', 'blocks': <Object?>[]};
    expect(await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0})), isA<PushOk>());
    expect(await gw.push(op('note', 'multi', OutboxKind.create, note('multi'), base: 0, bumps: 2)), isA<PushOk>(), reason: 'tạo + một lần sửa đã gộp');
    expect(await gw.push(op('note', 'plain', OutboxKind.create, note('plain'), base: 0)), isA<PushOk>());
    expect(await gw.push(op('note', 'gone', OutboxKind.create, note('gone'), base: 0)), isA<PushOk>());
    expect(await gw.push(op('note', 'gone', OutboxKind.delete, const {}, base: 1)), isA<PushOk>());

    final r = await gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false}));
    expect(r, isA<PushOk>(), reason: r is PushRejected ? r.reason : null);
    for (final id in ['multi', 'plain']) {
      expect((await store.get('$base/notes/$id'))!['folderId'], isNull, reason: id);
    }
    expect((await store.get('$base/notes/gone'))!['purged'], true);
    expect((await store.get('$base/folders/f1'))!['purged'], true);
  }, skip: skip);
}

import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_coordinator_test.dart' show FakeScheduler;

OutboxOp _op(String id, String entityId) => OutboxOp(opId: id, entity: 'task', entityId: entityId, kind: OutboxKind.create, payload: '{"title":"$id"}', baseRevision: 0, createdAt: DateTime.utc(2026, 11, 20));

Future<void> settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  rejectedProviderTests();
  conflictProviderTests();
  late FakeRemoteGateway gateway;
  late ProviderContainer c;

  setUp(() {
    // Máy chủ không với tới được: bộ điều phối (tạo khi đọc trạng thái) tự đồng bộ lúc khởi động nhưng thao tác vẫn nằm trong hàng đợi.
    gateway = FakeRemoteGateway()..online = false;
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      remoteGatewayProvider.overrideWithValue(gateway),
      syncEligibleProvider.overrideWithValue(true), // đồng bộ chỉ chạy khi đủ ba điều kiện (Q162); các test này kiểm đường đồng bộ nên coi như đủ
      syncSchedulerProvider.overrideWithValue(FakeScheduler()),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
  });

  test('syncQueueProvider (thật): trả các thao tác đang chờ theo thứ tự xếp hàng; rỗng khi không có', () async {
    expect(await c.read(syncQueueProvider.future), isEmpty);
    final db = c.read(appDatabaseProvider);
    await db.outbox.enqueue(_op('a', 'k1'));
    await db.outbox.enqueue(_op('b', 'k2'));
    c.invalidate(syncQueueProvider);
    expect((await c.read(syncQueueProvider.future)).map((o) => o.opId), ['a', 'b']);
  });

  test('syncQueueProvider đọc lại khi trạng thái đồng bộ đổi: có mạng và gửi xong thì danh sách chờ về rỗng', () async {
    final db = c.read(appDatabaseProvider);
    await db.outbox.enqueue(_op('a', 'k1'));
    final seen = <int>[];
    c.listen(syncQueueProvider, (_, next) {
      if (next.hasValue) seen.add(next.requireValue.length);
    }, fireImmediately: true);
    await settle();
    expect(seen.last, 1, reason: 'mất mạng nên thao tác còn trong hàng đợi');
    gateway.online = true;
    await c.read(syncNowActionProvider)();
    await settle();
    expect(seen.last, 0);
    expect(gateway.applied.map((o) => o.opId), ['a']);
  });

  test('syncNowActionProvider (thật) gọi coordinator.syncNow: máy chủ nhận thao tác chờ', () async {
    final db = c.read(appDatabaseProvider);
    c.read(syncCoordinatorProvider);
    await settle();
    await db.outbox.enqueue(_op('a', 'k1'));
    gateway.online = true;
    await c.read(syncNowActionProvider)();
    expect(gateway.applied.map((o) => o.opId), ['a']);
  });
}

// (xung đột qua provider thật)
void conflictProviderTests() {
  test('conflictOpIds / noteConflict / resolveConflict (provider thật): liệt kê, dựng bản gộp, lưu và làm mới số đếm', () async {
    final gateway = FakeRemoteGateway();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      remoteGatewayProvider.overrideWithValue(gateway),
      syncEligibleProvider.overrideWithValue(true), // đồng bộ chỉ chạy khi đủ ba điều kiện (Q162); các test này kiểm đường đồng bộ nên coi như đủ
      syncSchedulerProvider.overrideWithValue(FakeScheduler()),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
    final docs = c.read(noteDocumentsRepositoryProvider);
    final created = await docs.create(const NoteDocument(id: 'n1', title: 'Họp', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'của tôi')]));
    await c.read(syncNowActionProvider)();
    await settle();
    expect(gateway.revisionOf('note', 'n1'), 1);
    // Đồng đội sửa khối a trên máy chủ (revision 2); tôi sửa khối a khác đi khi chưa thấy.
    gateway.setServer('note', 'n1', revision: 2, payload: '{"id":"n1","title":"Họp","blocks":[{"id":"a","kind":"paragraph","text":"của đồng đội","done":false}]}');
    await docs.save(created.copyWith(blocks: const [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'của tôi sửa')]));
    await c.read(syncNowActionProvider)();
    await settle();
    final ids = await c.read(conflictOpIdsProvider.future);
    expect(ids, hasLength(1));
    expect(c.read(syncCoordinatorProvider).status.conflicts, 1);

    final conflict = (await c.read(noteConflictProvider(ids.single).future))!;
    expect(conflict.merge.conflictCount, 1);

    await c.read(resolveConflictProvider)(ids.single, const {'a': MergeChoice.theirs}, MergeChoice.both);
    expect((await docs.load('n1')).blocks.single.text, 'của đồng đội');
    expect(c.read(syncCoordinatorProvider).status.conflicts, 0, reason: 'số đếm được làm mới sau khi gộp');
    c.invalidate(conflictOpIdsProvider);
    expect(await c.read(conflictOpIdsProvider.future), isEmpty);
  });
}

// (bị từ chối qua provider thật)
void rejectedProviderTests() {
  test('rejectedOpIds / rejectedChange / rejectedActions (provider thật): liệt kê, dựng, sao chép, giữ thành ghi chú mới, bỏ; số đếm làm mới', () async {
    final gateway = FakeRemoteGateway();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      remoteGatewayProvider.overrideWithValue(gateway),
      syncEligibleProvider.overrideWithValue(true), // đồng bộ chỉ chạy khi đủ ba điều kiện (Q162); các test này kiểm đường đồng bộ nên coi như đủ
      syncSchedulerProvider.overrideWithValue(FakeScheduler()),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
    final clipboard = <String>[];
    final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard.add((call.arguments as Map)['text'] as String);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    final docs = c.read(noteDocumentsRepositoryProvider);
    final created = await docs.create(const NoteDocument(id: 'n1', title: 'Menu', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'món A')]));
    await c.read(syncNowActionProvider)();
    await settle();
    gateway.revokeAccess('note', 'n1');
    await docs.save(created.copyWith(title: 'Menu (sửa)'));
    await c.read(syncNowActionProvider)();
    await settle();
    final ids = await c.read(rejectedOpIdsProvider.future);
    expect(ids, hasLength(1));
    expect(c.read(syncCoordinatorProvider).status.rejected, 1);

    final change = (await c.read(rejectedChangeProvider(ids.single).future))!;
    expect((change.title, change.canKeepAsNote), ('Menu (sửa)', true));

    final actions = c.read(rejectedActionsProvider);
    await actions.copy(ids.single);
    expect(clipboard, ['Menu (sửa)\nmón A']);
    await actions.copy('khong-co');
    expect(clipboard, hasLength(1));

    final newId = await actions.keepAsNewNote(ids.single);
    expect(newId, isNotNull);
    expect((await docs.load(newId!)).title, 'Menu (sửa)');
    expect(c.read(syncCoordinatorProvider).status.rejected, 0, reason: 'số đếm làm mới sau khi xử lý');

    gateway.revokeAccess('note', newId);
    await docs.save((await docs.load(newId)).copyWith(title: 'lần nữa'));
    await c.read(syncNowActionProvider)();
    await settle();
    c.invalidate(rejectedOpIdsProvider);
    final again = (await c.read(rejectedOpIdsProvider.future)).single;
    await actions.discard(again);
    expect(c.read(syncCoordinatorProvider).status.rejected, 0);
  });
}

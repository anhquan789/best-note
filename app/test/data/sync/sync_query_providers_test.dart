import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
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
  late FakeRemoteGateway gateway;
  late ProviderContainer c;

  setUp(() {
    // Máy chủ không với tới được: bộ điều phối (tạo khi đọc trạng thái) tự đồng bộ lúc khởi động nhưng thao tác vẫn nằm trong hàng đợi.
    gateway = FakeRemoteGateway()..online = false;
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      remoteGatewayProvider.overrideWithValue(gateway),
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

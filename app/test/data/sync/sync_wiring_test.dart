import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/timer_scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'sync_coordinator_test.dart' show FakeScheduler;
import '../../support/wait_until.dart';

DayTask _task(String id) => DayTask.dated(id: id, title: 'Việc $id', dueDate: DateTime.utc(2026, 11, 20));

Future<void> settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakeRemoteGateway gateway;
  late FakeScheduler sched;
  late FakeConnectivityService net;

  ProviderContainer make({List<Override> extra = const []}) {
    gateway = FakeRemoteGateway();
    sched = FakeScheduler();
    net = FakeConnectivityService();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      remoteGatewayProvider.overrideWithValue(gateway),
      syncEligibleProvider.overrideWithValue(true), // đồng bộ chỉ chạy khi đủ ba điều kiện (Q162); các test này kiểm đường đồng bộ nên coi như đủ
      syncSchedulerProvider.overrideWithValue(sched),
      connectivityServiceProvider.overrideWithValue(net),
      syncJitterProvider.overrideWithValue(() => 1),
      ...extra,
    ]);
    addTearDown(c.dispose);
    return c;
  }

  group('TimerSyncScheduler (hẹn giờ thật)', () {
    test('gọi lại sau thời gian chờ; hủy thì không gọi', () async {
      final s = TimerSyncScheduler();
      var fired = 0;
      s.schedule(const Duration(milliseconds: 10), () => fired++);
      final t = s.schedule(const Duration(milliseconds: 10), () => fired += 100);
      t.cancel();
      await waitUntil(() => fired >= 1);
      await settleFor(const Duration(milliseconds: 30)); // hẹn đã hủy có cơ hội chạy nhầm
      expect(fired, 1);
    });
  });

  test('ghi cục bộ qua repository của release → sau cửa sổ gom, máy chủ nhận thao tác (không cần ai đọc coordinator trước)', () async {
    final c = make();
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    expect(sched.active, [const Duration(seconds: 2)]);
    await sched.fire();
    await settle();
    expect(gateway.applied.map((o) => o.entityId), ['k1']);
    expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.synced);
  });

  test('mất mạng rồi có mạng lại (dịch vụ mạng thật của app): ngoại tuyến không gọi máy chủ; có mạng thì gửi ngay', () async {
    final c = make();
    c.read(syncCoordinatorProvider); // app khởi động
    c.read(offlineProvider); // banner ngoại tuyến đang nghe dịch vụ mạng
    await settle();
    net.setOnline(false);
    await settle();
    expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.offline);
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    expect(sched.active, isEmpty);
    await settle();
    expect(gateway.pushAttempts, 0);
    net.setOnline(true);
    await settle();
    expect(gateway.applied.map((o) => o.entityId), ['k1']);
    expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.synced);
  });

  test('mở lại app (resumed) thì đồng bộ phần còn tồn', () async {
    final c = make();
    final db = c.read(appDatabaseProvider);
    c.read(syncCoordinatorProvider);
    await settle();
    await db.outbox.enqueue(OutboxOp(opId: 'a', entity: 'task', entityId: 'k9', kind: OutboxKind.create, payload: '{}', baseRevision: 0, createdAt: DateTime.utc(2026, 11, 20)));
    // Vòng đời hợp lệ của Flutter đi qua các trạng thái trung gian (inactive/hidden) khi vào nền rồi quay lại.
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
    }
    await settle();
    expect(gateway.applied.map((o) => o.entityId), ['k9']);
  });

  test('mặc định (đồng bộ tắt, Q162): ghi vẫn thành công, hàng đợi tích lũy, trạng thái "chưa bật", không gọi máy chủ và không hẹn thử lại', () async {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      syncSchedulerProvider.overrideWithValue(sched = FakeScheduler()),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    await sched.fire(upTo: const Duration(seconds: 2));
    await settle();
    final s = c.read(syncCoordinatorProvider).status;
    expect((s.mode, s.pending), (SyncMode.disabled, 1));
    expect(sched.active, isEmpty, reason: 'chưa đủ điều kiện nên không hẹn gì');
    expect((await c.read(appDatabaseProvider).outbox.counts()).pending, 1);
  });

  test('đủ điều kiện nhưng chưa kết nối máy chủ (cổng "chưa kết nối"): trạng thái lỗi nhưng không sập, thử lại có lùi thời gian', () async {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      syncEligibleProvider.overrideWithValue(true),
      syncSchedulerProvider.overrideWithValue(sched = FakeScheduler()),
      connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      syncJitterProvider.overrideWithValue(() => 1),
    ]);
    addTearDown(c.dispose);
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    await sched.fire(upTo: const Duration(seconds: 2));
    await settle();
    final s = c.read(syncCoordinatorProvider).status;
    expect((s.mode, s.pending), (SyncMode.error, 1));
    expect(sched.active.single, greaterThan(Duration.zero), reason: 'có hẹn thử lại');
    expect((await c.read(appDatabaseProvider).outbox.counts()).pending, 1);
  });

  test('syncStatusProvider phát trạng thái hiện tại rồi các thay đổi', () async {
    final c = make();
    final modes = <SyncMode>[];
    c.listen(syncStatusProvider, (_, next) {
      if (next.hasValue) modes.add(next.requireValue.mode);
    }, fireImmediately: true);
    await settle();
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    await sched.fire();
    await settle();
    expect(modes, containsAllInOrder([SyncMode.synced, SyncMode.syncing, SyncMode.synced]));
  });

  test('hủy container: hủy hẹn giờ và đóng luồng trạng thái', () async {
    final c = make();
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    expect(sched.active, isNotEmpty);
    c.dispose();
    expect(sched.active, isEmpty);
  });
}

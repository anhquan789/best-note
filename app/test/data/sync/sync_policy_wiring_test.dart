import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/sync_settings_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_coordinator_test.dart' show FakeScheduler;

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

  Future<ProviderContainer> make() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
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
      sharedPreferencesProvider.overrideWithValue(prefs),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('chỉ Wi-Fi + đang dùng mạng di động: ghi cục bộ KHÔNG gửi; về Wi-Fi thì gửi ngay những gì đã giữ lại', () async {
    final c = await make();
    c.read(syncSettingsProvider.notifier).setWifiOnly(true);
    c.read(networkKindProvider); // khởi tạo bộ theo dõi loại mạng
    await settle();
    net.setKind(NetworkKind.cellular);
    await settle();
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    await sched.fire();
    await settle();
    expect(gateway.pushAttempts, 0, reason: 'chờ Wi-Fi');
    expect(c.read(syncCoordinatorProvider).status.mode, SyncMode.pending);
    net.setKind(NetworkKind.wifi);
    await settle();
    expect(gateway.applied.map((o) => o.entityId), ['k1']);
  });

  test('tiết kiệm dữ liệu trên mạng di động vẫn gửi chữ ngay (chưa có tệp đính kèm trong hàng đợi)', () async {
    final c = await make();
    c.read(syncSettingsProvider.notifier).setLowData(true);
    c.read(networkKindProvider);
    await settle();
    net.setKind(NetworkKind.cellular);
    await settle();
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    await sched.fire();
    await settle();
    expect(gateway.applied.map((o) => o.entityId), ['k1']);
  });

  test('tạm dừng 1 giờ: không gửi, có hẹn giờ hết hạn ~1 giờ; tiếp tục ngay thì gửi', () async {
    final c = await make();
    c.read(syncSettingsProvider.notifier).pauseForOneHour();
    await settle();
    await c.read(tasksRepositoryProvider).create(_task('k1'));
    expect(sched.active.any((d) => d > const Duration(minutes: 59) && d <= const Duration(hours: 1)), isTrue, reason: 'hẹn giờ chạy lại khi hết tạm dừng');
    await sched.fire(upTo: const Duration(minutes: 10));
    await settle();
    expect(gateway.pushAttempts, 0);
    c.read(syncSettingsProvider.notifier).resume();
    await settle();
    await sched.fire();
    await settle();
    expect(gateway.applied.map((o) => o.entityId), ['k1']);
  });
}

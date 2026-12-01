import 'sync_coordinator.dart';

/// Hẹn giờ thật bằng `Timer` (dùng ở app; test dùng bộ hẹn giờ giả).
class TimerSyncScheduler implements SyncScheduler {
  @override
  SyncTimer schedule(Duration delay, void Function() callback) => throw UnimplementedError();
}

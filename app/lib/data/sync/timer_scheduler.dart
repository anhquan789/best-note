import 'dart:async';

import 'sync_coordinator.dart';

/// Hẹn giờ thật bằng `Timer` (dùng ở app; test dùng bộ hẹn giờ giả).
class TimerSyncScheduler implements SyncScheduler {
  @override
  SyncTimer schedule(Duration delay, void Function() callback) => _TimerHandle(Timer(delay, callback));
}

class _TimerHandle implements SyncTimer {
  _TimerHandle(this._timer);
  final Timer _timer;
  @override
  void cancel() => _timer.cancel();
}

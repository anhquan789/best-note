import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/zoned_time.dart';
import 'app_state.dart';

/// Hôm nay theo giờ máy và theo múi giờ người xem. Không tự hẹn giờ: `DayWatcher` ở gốc app gọi [DayNotifier.refresh];
/// chỉ báo đổi khi sang ngày mới.
class DayNotifier extends Notifier<(DateTime, DateTime)> {
  @override
  (DateTime, DateTime) build() {
    ref.watch(viewerTzProvider);
    return _read();
  }

  (DateTime, DateTime) _read() {
    final now = ref.read(clockProvider)();
    final wall = wallTime(now.toUtc(), ref.read(viewerTzProvider));
    return (DateTime(now.year, now.month, now.day), DateTime(wall.year, wall.month, wall.day));
  }

  void refresh() => state = _read();
}

final dayProvider = NotifierProvider<DayNotifier, (DateTime, DateTime)>(DayNotifier.new);

/// "Bây giờ" cho các nhãn theo ngày ("Hôm qua", "Quá hạn"…): nơi gọi dựng lại khi sang ngày mới.
DateTime watchToday(WidgetRef ref) {
  ref.watch(dayProvider);
  return ref.read(clockProvider)();
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/zoned_time.dart';
import 'app_state.dart';

/// "Bây giờ" theo đồng hồ [clockProvider], cập nhật mỗi phút (đúng vào đầu phút) cho đường "bây giờ" và "hôm nay" của lịch.
/// Dừng hẹn giờ khi app ở nền và cập nhật ngay khi quay lại; hủy khi provider bị hủy.
class NowNotifier extends Notifier<DateTime> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  DateTime build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      _timer?.cancel();
      WidgetsBinding.instance.removeObserver(this);
    });
    _schedule();
    return ref.read(clockProvider)();
  }

  void _schedule() {
    _timer?.cancel();
    final n = ref.read(clockProvider)();
    // Tới đầu phút kế tiếp (tối thiểu 1 giây để không quay vòng liên tục).
    final wait = Duration(milliseconds: (60000 - n.second * 1000 - n.millisecond).clamp(1000, 60000));
    _timer = Timer(wait, () {
      state = ref.read(clockProvider)();
      _schedule();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      this.state = ref.read(clockProvider)();
      _schedule();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _timer?.cancel();
    }
  }
}

final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

/// Hôm nay theo giờ máy và theo múi giờ người xem. Chỉ báo đổi khi sang ngày mới (không phải mỗi phút), kể cả khi mở lại app từ nền.
final dayProvider = Provider<(DateTime, DateTime)>((ref) {
  final now = ref.watch(nowProvider);
  final wall = wallTime(now.toUtc(), ref.watch(viewerTzProvider));
  return (DateTime(now.year, now.month, now.day), DateTime(wall.year, wall.month, wall.day));
});

/// "Bây giờ" cho các nhãn theo ngày ("Hôm qua", "Quá hạn"…): nơi gọi dựng lại khi sang ngày mới.
DateTime watchToday(WidgetRef ref) {
  ref.watch(dayProvider);
  return ref.read(clockProvider)();
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/zoned_time.dart';
import 'app_state.dart';
import 'prefs.dart';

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

/// Giờ tường của người xem ứng với giờ đồng hồ [clockNow]: chỉ đổi khi người dùng đặt múi giờ hồ sơ [profileTz]; không đặt thì múi giờ người xem
/// là của máy. Trả giờ tường (không dùng `toUtc()` trên giá trị này; so thời điểm thật thì lấy `clock().toUtc()`).
DateTime viewerWall(DateTime clockNow, String? profileTz) {
  if (profileTz == null) return clockNow;
  final w = wallTime(clockNow.toUtc(), profileTz);
  return DateTime(w.year, w.month, w.day, w.hour, w.minute, w.second);
}

/// "Bây giờ" cho lịch (ngày "hôm nay", đường bây giờ) theo giờ tường của người xem (xem [viewerWall]).
final viewerNowProvider = Provider<DateTime>((ref) => viewerWall(ref.watch(nowProvider), ref.watch(profileTzProvider)));

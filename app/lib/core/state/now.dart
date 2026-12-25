import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

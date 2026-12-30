import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../state/prefs.dart';
import '../state/today.dart';
import '../../data/providers/reminder_providers.dart' show reminderPermissionEpochProvider;

/// Đặt một lần ở gốc app: mỗi đầu phút và khi mở lại từ nền thì đọc lại múi giờ máy và kiểm xem đã sang ngày mới chưa.
/// Hẹn giờ nằm ở widget nên tự hủy cùng cây widget; ở nền thì dừng.
class DayWatcher extends ConsumerStatefulWidget {
  const DayWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DayWatcher> createState() => _DayWatcherState();
}

class _DayWatcherState extends ConsumerState<DayWatcher> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    final n = ref.read(clockProvider)();
    final wait = Duration(milliseconds: (60000 - n.second * 1000 - n.millisecond).clamp(1000, 60000));
    _timer = Timer(wait, () {
      ref.read(deviceTzProvider.notifier).refresh(); // đang mở app lúc máy đổi múi giờ (đi lại) thì không có sự kiện "quay lại"
      ref.read(dayProvider.notifier).refresh();
      _schedule();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(deviceTzProvider.notifier).refresh(); // máy có thể vừa đổi múi giờ
      ref.read(dayProvider.notifier).refresh();
      ref.read(reminderPermissionEpochProvider.notifier).bump(); // quyền thông báo có thể vừa được bật trong Cài đặt của máy
      _schedule();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _timer?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

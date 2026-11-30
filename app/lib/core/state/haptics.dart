import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_motion.dart';

/// Bật/tắt phản hồi rung (prototype: màn Cử chỉ). TODO(prefs): nối với cài đặt; mặc định bật.
class HapticsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool v) => state = v;
}

final hapticsEnabledProvider = NotifierProvider<HapticsEnabledNotifier, bool>(HapticsEnabledNotifier.new);

/// Rung có kiểm tra cài đặt: màn hình gọi `ref.read(hapticsProvider).select()` thay vì gọi thẳng `AppMotion`.
class Haptics {
  const Haptics({required this.enabled});
  final bool enabled;

  /// Chạm nút thường, hoàn tác.
  Future<void> tap() => enabled ? AppMotion.tap() : Future<void>.value();

  /// Đổi lựa chọn (tích việc, tab, chip).
  Future<void> select() => enabled ? AppMotion.select() : Future<void>.value();

  /// Hoàn tất việc quan trọng (đã tạo, đã khôi phục, đã đăng xuất).
  Future<void> success() => enabled ? AppMotion.success() : Future<void>.value();

  /// Hành động nguy hiểm đã được xác nhận.
  Future<void> warning() => enabled ? AppMotion.warning() : Future<void>.value();
}

final hapticsProvider = Provider<Haptics>((ref) => Haptics(enabled: ref.watch(hapticsEnabledProvider)));

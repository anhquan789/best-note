import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/gesture_prefs.dart';
import '../theme/app_motion.dart';

/// Bật/tắt phản hồi rung: cài đặt "Rung phản hồi" (màn Cử chỉ, Cài đặt nhanh), mặc định bật.
class HapticsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(gesturePrefsProvider.select((g) => g.haptics));
  void set(bool v) => ref.read(scopedSettingsProvider.notifier).set(defHaptics, v);
}

final hapticsEnabledProvider = NotifierProvider<HapticsEnabledNotifier, bool>(HapticsEnabledNotifier.new);

/// Rung và tiếng "tích" theo cài đặt: màn hình gọi `ref.read(hapticsProvider).select()` thay vì gọi thẳng `AppMotion`.
/// Tiếng dùng âm bấm của hệ thống nên theo chế độ im lặng / âm chạm của máy.
class Haptics {
  const Haptics({required this.enabled, this.sound = false});
  final bool enabled, sound;

  Future<void> _fire(Future<void> Function() vibrate, {bool audible = true}) async {
    await Future.wait([
      if (enabled) vibrate(),
      if (sound && audible) SystemSound.play(SystemSoundType.click),
    ]);
  }

  /// Chạm nút thường, hoàn tác.
  Future<void> tap() => _fire(AppMotion.tap, audible: false);

  /// Đổi lựa chọn (tích việc, tab, chip).
  Future<void> select() => _fire(AppMotion.select);

  /// Hoàn tất việc quan trọng (đã tạo, đã khôi phục, đã đăng xuất).
  Future<void> success() => _fire(AppMotion.success);

  /// Hành động nguy hiểm đã được xác nhận.
  Future<void> warning() => _fire(AppMotion.warning);
}

final hapticsProvider = Provider<Haptics>(
  (ref) => Haptics(enabled: ref.watch(hapticsEnabledProvider), sound: ref.watch(gesturePrefsProvider.select((g) => g.sounds))),
);

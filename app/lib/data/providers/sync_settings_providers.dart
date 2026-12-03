import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../sync/sync_policy.dart';

const _key = 'pref.syncSettings';

/// Cài đặt đồng bộ của thiết bị (lưu cục bộ). TODO: SyncEngine/SyncCoordinator dùng `decideSync` khi có loại mạng (connectivity_plus) và loại dữ liệu.
class SyncSettingsNotifier extends Notifier<SyncSettings> {
  @override
  SyncSettings build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_key);
    } catch (_) {}
    return SyncSettings.tryParse(raw);
  }

  void setWifiOnly(bool v) => _set(state.copyWith(wifiOnly: v));
  void setLowData(bool v) => _set(state.copyWith(lowData: v));
  void pauseForOneHour() => _set(state.copyWith(pausedUntil: ref.read(clockProvider)().toUtc().add(const Duration(hours: 1))));
  void resume() => _set(state.copyWith(clearPause: true));

  void _set(SyncSettings s) {
    state = s;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs == null) return;
    () async {
      try {
        await prefs.setString(_key, s.toJsonString());
      } catch (_) {}
    }();
  }
}

final syncSettingsProvider = NotifierProvider<SyncSettingsNotifier, SyncSettings>(SyncSettingsNotifier.new);

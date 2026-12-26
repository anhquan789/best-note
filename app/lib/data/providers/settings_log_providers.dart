import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../settings/settings_log.dart';

const _logKey = 'pref.settingsLog';

/// Nhật ký thay đổi cài đặt (mới nhất trước), lưu cục bộ. Chỉ chứa tên, giờ và giá trị an toàn (xem [SettingsLogEntry]).
class SettingsLogNotifier extends Notifier<List<SettingsLogEntry>> {
  @override
  List<SettingsLogEntry> build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_logKey);
    } catch (_) {}
    return decodeLog(raw);
  }

  void add(List<SettingsLogEntry> entries) {
    if (entries.isEmpty) return;
    _set(appendLog(state, entries));
  }

  void clear() => _set(const []);

  void _set(List<SettingsLogEntry> v) {
    state = v;
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setString(_logKey, encodeLog(v));
      } catch (_) {}
    }();
  }
}

final settingsLogProvider = NotifierProvider<SettingsLogNotifier, List<SettingsLogEntry>>(SettingsLogNotifier.new);

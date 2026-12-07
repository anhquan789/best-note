import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../settings/gesture_prefs.dart';
import '../settings/layout_class.dart';
import '../settings/notes_prefs.dart';
import '../settings/offline_prefs.dart';
import '../settings/setting_scopes.dart';

const _scopedKey = 'pref.scoped';

/// Cài đặt theo phạm vi (máy / tài khoản / không gian), lưu cục bộ bằng shared_preferences. Ngoại tuyến vẫn đổi được.
/// Dữ liệu lưu hỏng thì về mặc định. TODO(M1): đồng bộ phạm vi tài khoản và không gian khi có mạng.
class ScopedSettingsNotifier extends Notifier<ScopedValues> {
  @override
  ScopedValues build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_scopedKey);
    } catch (_) {}
    return ScopedValues.tryParse(raw);
  }

  void _commit(ScopedValues v) {
    state = v;
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setString(_scopedKey, jsonEncode(v.toJson()));
      } catch (_) {}
    }();
  }

  void set(SettingDef d, Object value, {String? workspaceId}) => _commit(state.set(d, value, workspaceId: workspaceId));
  void reset(SettingDef d, {String? workspaceId}) => _commit(state.reset(d, workspaceId: workspaceId));
  void resetScope(SettingScope s, {String? workspaceId}) => _commit(state.resetScope(s, workspaceId: workspaceId));
  void resetAll() => _commit(const ScopedValues());

  /// Bật/tắt giữ sẵn một không gian cho ngoại tuyến ([known] = các mã không gian hiện có).
  void toggleOfflineWorkspace(String id, {required Set<String> known}) => _commit(writeOfflinePrefs(state, toggleOfflineWorkspacePrefs(readOfflinePrefs(state), id, known: known)));

  void setOfflineMonths(int months) {
    final p = readOfflinePrefs(state);
    _commit(writeOfflinePrefs(state, OfflinePrefs(workspaceIds: p.workspaceIds, months: months)));
  }

  void resetNotes() => _commit(resetNotesPrefs(state));
  void resetGestures() => _commit(resetGesturePrefs(state));
  void swipe({SwipeAction? left, SwipeAction? right}) => _commit(setSwipe(state, left: left, right: right));

  void setNavItems(int count) => _commit(state.set(defNavItems, normalizeNavItems(count)));
}

final scopedSettingsProvider = NotifierProvider<ScopedSettingsNotifier, ScopedValues>(ScopedSettingsNotifier.new);

final offlinePrefsProvider = Provider<OfflinePrefs>((ref) => readOfflinePrefs(ref.watch(scopedSettingsProvider)));

/// Số mục thanh điều hướng (3 hoặc 4).
final navItemCountProvider = Provider<int>((ref) => normalizeNavItems(ref.watch(scopedSettingsProvider).valueOf(defNavItems)));

final notesPrefsProvider = Provider<NotesPrefs>((ref) => readNotesPrefs(ref.watch(scopedSettingsProvider)));

final gesturePrefsProvider = Provider<GesturePrefs>((ref) => readGesturePrefs(ref.watch(scopedSettingsProvider)));

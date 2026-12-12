import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/state/app_state.dart' show clockProvider;
import '../settings/gesture_prefs.dart';
import '../settings/personalize_prefs.dart';
import '../settings/reach.dart';
import '../settings/settings_log.dart';
import '../settings/setup_flow.dart';
import 'settings_log_providers.dart';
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
    ref.read(settingsLogProvider.notifier).add(diffScoped(state, v, ref.read(clockProvider)().toUtc()));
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

  /// Quay một dòng nhật ký về giá trị cũ (dòng che giá trị thì không đổi gì).
  void revert(SettingsLogEntry e) => _commit(revertEntry(state, e));

  /// Khôi phục lại toàn bộ giá trị (dùng cho "Hoàn tác" sau khi đặt lại).
  void restore(ScopedValues v) => _commit(v);

  void setOneHand(bool v) => _commit(state.set(defLookOneHand, v));
  void saveReachResult({required String hand, required int thumbDp}) => _commit(saveReach(state, hand: hand, thumbDp: thumbDp));
  void changeReachHand(String hand) => _commit(changeHand(state, hand));
  void applyReachSuggestions(List<ReachSuggestion> s, {required String hand}) => _commit(applySuggestions(state, s, hand: hand));
  void resetReachAll() => _commit(resetReach(state));

  void applyPresetTheme(ThemePreset p) => _commit(applyPreset(state, p));
  void resetStudio() => _commit(resetPersonalize(state));
  void finishSetup() => _commit(markSetupDone(state));
  void restartSetup() => _commit(resetSetup(state));
  void setupOffered() => _commit(markSetupOffered(state));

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

final personalizeProvider = Provider<Personalize>((ref) => readPersonalize(ref.watch(scopedSettingsProvider)));

final setupDoneProvider = Provider<bool>((ref) => setupDone(ref.watch(scopedSettingsProvider)));

final reachProvider = Provider<ReachPrefs>((ref) => readReach(ref.watch(scopedSettingsProvider)));

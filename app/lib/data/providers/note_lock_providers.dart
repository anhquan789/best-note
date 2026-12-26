import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../security/app_lock.dart';
import '../security/note_lock.dart';
import 'app_lock_providers.dart';
import 'database_providers.dart';

const _key = 'pref.noteLocks';

/// Cấu hình khóa từng ghi chú, lưu cục bộ trên máy này (TODO(chờ chủ dự án): đồng bộ theo tài khoản).
class NoteLockSettingsNotifier extends Notifier<Map<String, NoteLockSettings>> {
  @override
  Map<String, NoteLockSettings> build() => decodeNoteLocks(ref.read(sharedPreferencesProvider)?.getString(_key));

  NoteLockSettings of(String noteId) => state[noteId] ?? const NoteLockSettings();

  /// Đặt cấu hình; tắt khóa thì bỏ mục.
  void set(String noteId, NoteLockSettings s) {
    final next = Map.of(state);
    if (s.enabled) {
      next[noteId] = s;
    } else {
      next.remove(noteId);
    }
    state = next;
    // Khóa ghi chú thì bỏ bản lưu bình luận (trích đoạn) trên máy (Q206).
    // Chỉ khi DB đã được dùng (trong app luôn vậy): không mở DB chỉ để xóa. Lần tải bình luận kế tiếp của ghi chú khóa cũng xóa.
    // ignore: deprecated_member_use (thông báo gợi ý `provider.exist` nhưng riverpod 3.5.0 chưa có)
    if (s.enabled && ref.exists(baseDatabaseProvider)) {
      unawaited(ref.read(baseDatabaseProvider).comments.deleteNoteEverywhere(noteId));
    }
    final p = ref.read(sharedPreferencesProvider);
    if (p != null) {
      try {
        p.setString(_key, encodeNoteLocks(next));
      } catch (_) {
        // Không lưu được thì vẫn dùng trong phiên này.
      }
    }
  }
}

final noteLockSettingsProvider = NotifierProvider<NoteLockSettingsNotifier, Map<String, NoteLockSettings>>(NoteLockSettingsNotifier.new);

/// Có dịch vụ xác thực thật/giả không; release chưa có thì false và không bật khóa được (tránh tự khóa chết người dùng).
final noteLockAvailableProvider = Provider<bool>((ref) => ref.watch(appLockServiceProvider) != null);

class _NoService implements AppLockService {
  @override
  Future<AuthOutcome> authenticate(AuthReason reason) async => AuthOutcome.unavailable;
}

final noteLockSessionProvider = Provider<NoteLockSession>((ref) => NoteLockSession(service: ref.watch(appLockServiceProvider) ?? _NoService(), now: () => ref.read(clockProvider)().toUtc()));

/// Tăng mỗi khi phiên mở khóa đổi (mở/khóa lại) để giao diện dựng lại.
class NoteLockTickNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final noteLockTickProvider = NotifierProvider<NoteLockTickNotifier, int>(NoteLockTickNotifier.new);

/// Ghi chú đang bị khóa (đã bật khóa và chưa mở khóa/hết thời gian mở).
final noteIsLockedProvider = Provider.autoDispose.family<bool, String>((ref, noteId) {
  ref.watch(noteLockTickProvider);
  final s = ref.watch(noteLockSettingsProvider)[noteId] ?? const NoteLockSettings();
  return ref.read(noteLockSessionProvider).isLocked(noteId, s);
});

class NoteLockActions {
  NoteLockActions(this.ref);
  final Ref ref;

  Future<UnlockResult> unlock(String noteId) async {
    final s = ref.read(noteLockSettingsProvider)[noteId] ?? const NoteLockSettings();
    final r = await ref.read(noteLockSessionProvider).unlock(noteId, s, reason: AuthReason.openNote);
    ref.read(noteLockTickProvider.notifier).bump();
    return r;
  }

  void markUnlocked(String noteId) {
    ref.read(noteLockSessionProvider).markUnlocked(noteId);
    ref.read(noteLockTickProvider.notifier).bump();
  }

  void lockNow(String noteId) {
    ref.read(noteLockSessionProvider).lockNow(noteId);
    ref.read(noteLockTickProvider.notifier).bump();
  }

  void onBackgrounded() {
    ref.read(noteLockSessionProvider).onBackgrounded(ref.read(noteLockSettingsProvider));
    ref.read(noteLockTickProvider.notifier).bump();
  }
}

final noteLockActionsProvider = Provider<NoteLockActions>(NoteLockActions.new);

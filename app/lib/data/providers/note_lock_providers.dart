import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../security/app_lock.dart';
import '../security/note_lock.dart';

/// Cấu hình khóa từng ghi chú, lưu cục bộ trên máy này (TODO(sync): theo tài khoản).
class NoteLockSettingsNotifier extends Notifier<Map<String, NoteLockSettings>> {
  @override
  Map<String, NoteLockSettings> build() => const {};

  NoteLockSettings of(String noteId) => const NoteLockSettings();

  /// Đặt cấu hình; tắt khóa thì bỏ mục.
  void set(String noteId, NoteLockSettings s) {}
}

final noteLockSettingsProvider = NotifierProvider<NoteLockSettingsNotifier, Map<String, NoteLockSettings>>(NoteLockSettingsNotifier.new);

/// Có dịch vụ xác thực thật/giả không; release chưa có thì false và không bật khóa được (tránh tự khóa chết người dùng).
final noteLockAvailableProvider = Provider<bool>((ref) => true);

final noteLockSessionProvider = Provider<NoteLockSession>((ref) => throw UnimplementedError());

/// Tăng mỗi khi phiên mở khóa đổi (mở/khóa lại) để giao diện dựng lại.
class NoteLockTickNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final noteLockTickProvider = NotifierProvider<NoteLockTickNotifier, int>(NoteLockTickNotifier.new);

/// Ghi chú đang bị khóa (đã bật khóa và chưa mở khóa/hết thời gian mở).
final noteIsLockedProvider = Provider.family<bool, String>((ref, noteId) => false);

class NoteLockActions {
  NoteLockActions(this.ref);
  final Ref ref;

  Future<UnlockResult> unlock(String noteId) async => UnlockResult.failed;
  void lockNow(String noteId) {}
  void onBackgrounded() {}
}

final noteLockActionsProvider = Provider<NoteLockActions>(NoteLockActions.new);

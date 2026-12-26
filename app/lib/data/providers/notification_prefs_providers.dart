import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../notifications/notification_prefs.dart';
import '../reminders/reminder_permission.dart';
import 'reminder_providers.dart';

const _key = 'pref.notifications';

/// Lựa chọn thông báo của người dùng (lưu cục bộ bằng shared_preferences; dữ liệu hỏng thì về mặc định).
/// TODO(chờ chủ dự án): đồng bộ theo tài khoản (Firestore users/{uid}/prefs) và để bộ gửi thông báo tham chiếu `deliveryFor`.
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  @override
  NotificationPrefs build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_key);
    } catch (_) {}
    return NotificationPrefs.tryParse(raw);
  }

  void setKind(NotifyKind k, bool on) => _set(state.withKind(k, on));
  void setQuiet(QuietHours q) => _set(state.withQuiet(q));

  void _set(NotificationPrefs p) {
    state = p;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs == null) return;
    () async {
      try {
        await prefs.setString(_key, p.toJsonString());
      } catch (_) {}
    }();
  }
}

final notificationPrefsProvider = NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(NotificationPrefsNotifier.new);

/// Quyền thông báo của hệ điều hành (chưa có dịch vụ hoặc không đọc được: coi là chưa hỏi).
final notificationPermissionProvider = FutureProvider.autoDispose<ReminderPermission>((ref) async {
  final svc = ref.watch(reminderPermissionServiceProvider);
  if (svc == null) return ReminderPermission.notDetermined;
  try {
    return await svc.status();
  } catch (_) {
    return ReminderPermission.notDetermined;
  }
});

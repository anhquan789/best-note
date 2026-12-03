import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifications/notification_prefs.dart';

/// Lựa chọn thông báo của người dùng (lưu cục bộ).
class NotificationPrefsNotifier extends Notifier<NotificationPrefs> {
  @override
  NotificationPrefs build() => throw UnimplementedError();

  void setKind(NotifyKind k, bool on) => throw UnimplementedError();
  void setQuiet(QuietHours q) => throw UnimplementedError();
}

final notificationPrefsProvider = NotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(NotificationPrefsNotifier.new);

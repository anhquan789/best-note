import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lần đặt lịch nhắc gần nhất có lời nhắc không đặt được. Chỉ báo khi chuyển từ ổn sang hỏng nên không nhắc lại mỗi lần lịch đổi.
class ReminderFailureNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool failed) => state = failed;
}

final reminderFailureProvider = NotifierProvider<ReminderFailureNotifier, bool>(ReminderFailureNotifier.new);

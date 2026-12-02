import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import 'calendar_providers.dart';

import '../fake/fake_reminder_permission_service.dart';
import '../models/calendar_event.dart';
import '../fake/fake_reminder_scheduler.dart';
import '../reminders/reminder_coordinator.dart';
import '../reminders/reminder_permission.dart';
import '../reminders/reminder_scheduler.dart';

/// Cho phép dùng bản giả của bộ lập lịch/quyền thông báo (chỉ debug và test). Release PHẢI là false cho tới khi có bản thật.
final allowFakeRemindersProvider = Provider<bool>((ref) => true);

/// Lời nhắc có chạy được không (có bộ lập lịch và dịch vụ quyền thật hoặc giả được phép).
final remindersAvailableProvider = Provider<bool>((ref) => true);

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) => FakeReminderScheduler());

final reminderPermissionServiceProvider = Provider<ReminderPermissionService>((ref) => FakeReminderPermissionService(ReminderPermission.notDetermined));

final reminderCoordinatorProvider = Provider<ReminderCoordinator>((ref) => ReminderCoordinator(scheduler: ref.watch(reminderSchedulerProvider), gate: ReminderPermissionGate(ref.watch(reminderPermissionServiceProvider))));

/// Nghe lịch và đồng bộ lịch nhắc mỗi khi sự kiện đổi.
final reminderAutoSyncProvider = Provider<void>((ref) {
  void run(AsyncValue<CalendarData> v) {
    final data = v.asData?.value;
    if (data == null) return;
    // Lỗi của bộ lập lịch không được làm hỏng lịch: coordinator đã gom lỗi từng lần nhắc, đây chặn thêm lỗi bất ngờ.
    unawaited(ref.read(reminderCoordinatorProvider).sync(data.events, now: ref.read(clockProvider)().toUtc(), viewerTz: ref.read(viewerTzProvider)).then<void>((_) {}, onError: (Object _) {}));
  }

  // watch (không phải listen): mỗi lần lịch đổi provider dựng lại nên chạy lại đồng bộ.
  run(ref.watch(calendarProvider));
}, dependencies: [calendarProvider]);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_reminder_permission_service.dart';
import '../fake/fake_reminder_scheduler.dart';
import '../reminders/reminder_coordinator.dart';
import '../reminders/reminder_permission.dart';
import '../reminders/reminder_scheduler.dart';

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) => FakeReminderScheduler());

final reminderPermissionServiceProvider = Provider<ReminderPermissionService>((ref) => FakeReminderPermissionService(ReminderPermission.notDetermined));

final reminderCoordinatorProvider = Provider<ReminderCoordinator>((ref) => ReminderCoordinator(scheduler: ref.watch(reminderSchedulerProvider), gate: ReminderPermissionGate(ref.watch(reminderPermissionServiceProvider))));

/// Nghe lịch và đồng bộ lịch nhắc mỗi khi sự kiện đổi.
final reminderAutoSyncProvider = Provider<void>((ref) {});

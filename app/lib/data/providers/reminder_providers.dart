import 'reminder_failure_provider.dart';
import 'dart:async';

import '../security/note_lock.dart' show NoteLockSettings;
import 'note_lock_providers.dart' show noteLockSettingsProvider;
import 'notification_prefs_providers.dart' show notificationPrefsProvider;
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_reminder_permission_service.dart';
import '../fake/fake_reminder_scheduler.dart';
import '../../l10n/app_localizations.dart';
import '../models/calendar_event.dart';
import '../reminders/flutter_notifications_gateway.dart';
import '../reminders/local_notifications.dart';
import '../reminders/notifications_gateway.dart';
import '../reminders/reminder_coordinator.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../reminders/reminder_permission.dart';
import '../reminders/reminder_scheduler.dart';
import '../models/day_task.dart';
import '../db/app_database.dart';
import 'calendar_providers.dart';
import 'database_providers.dart' show appDatabaseProvider, baseDatabaseProvider, useLocalDataProvider;
import 'tasks_providers.dart';

export 'reminder_failure_provider.dart';

/// Cho phép dùng bản giả của bộ lập lịch/quyền thông báo: chỉ khi KHÔNG phải release. Bản release không được âm thầm dùng bản giả
/// (thông báo sẽ không bao giờ hiện); release dùng bản thật qua `flutter_local_notifications`.
final allowFakeRemindersProvider = Provider<bool>((ref) => !ref.watch(releaseModeProvider));

/// Đang chạy bản release? Thay được trong test (kReleaseMode là hằng của trình biên dịch).
final releaseModeProvider = Provider<bool>((ref) => kReleaseMode);

/// Cổng thông báo cục bộ của hệ điều hành: bản thật dùng plugin `flutter_local_notifications` (chỉ dựng khi dùng, chỉ ở release); test ghi đè bằng cổng giả.
final notificationsGatewayProvider = Provider<NotificationsGateway>((ref) => FlutterNotificationsGateway());

/// Bộ lập lịch và dịch vụ quyền của hệ điều hành. Release dùng bản thật qua [notificationsGatewayProvider]; debug/test dùng bản giả.
final reminderSchedulerProvider = Provider<ReminderScheduler?>((ref) => ref.watch(allowFakeRemindersProvider) ? FakeReminderScheduler() : LocalNotificationScheduler(ref.watch(notificationsGatewayProvider)));

final reminderPermissionServiceProvider = Provider<ReminderPermissionService?>((ref) => !ref.watch(allowFakeRemindersProvider) ? LocalNotificationPermissionService(ref.watch(notificationsGatewayProvider), store: PrefsAskedStore(ref.watch(sharedPreferencesProvider))) : FakeReminderPermissionService(ReminderPermission.notDetermined, afterSettings: ReminderPermission.granted, interactive: true));

/// Tăng mỗi khi quyền thông báo CÓ THỂ đã đổi (cấp trong app, quay lại từ Cài đặt của máy) để lịch nhắc được lập lại.
final reminderPermissionEpochProvider = NotifierProvider<ReminderPermissionEpoch, int>(ReminderPermissionEpoch.new);

class ReminderPermissionEpoch extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// null khi lời nhắc chưa khả dụng.
final reminderCoordinatorProvider = Provider<ReminderCoordinator?>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider), permission = ref.watch(reminderPermissionServiceProvider);
  if (scheduler == null || permission == null) return null;
  return ReminderCoordinator(scheduler: scheduler, gate: ReminderPermissionGate(permission), onGranted: () => ref.read(reminderPermissionEpochProvider.notifier).bump());
});

/// Lời nhắc có chạy được không; false thì giao diện ghi rõ "chưa khả dụng" thay vì để người dùng đặt lời nhắc không bao giờ đến.
final remindersAvailableProvider = Provider<bool>((ref) => ref.watch(reminderCoordinatorProvider) != null);

/// Các ghi chú có nội dung phải che khỏi thông báo (khóa + ẩn xem trước).
Set<String> _hiddenNoteIds(Map<String, NoteLockSettings> locks) => {for (final e in locks.entries) if (e.value.hidesContent) e.key};

/// Sự kiện và việc của các không gian KHÁC không gian đang mở (đọc thẳng DB; chỉ khi dùng dữ liệu thật trong máy). Lỗi đọc thì ném: lượt lập nhắc đó bị bỏ qua (nhắc đang có được giữ, không bị hủy vì thiếu dữ liệu).
Future<({List<CalendarEvent> events, List<DayTask> tasks, Map<String, String> owner})> _otherWorkspaceItems(Ref ref) async {
  final events = <CalendarEvent>[], tasks = <DayTask>[];
  final owner = <String, String>{}; // mã sự kiện / `task:<mã>` → không gian chứa nó
  if (!ref.read(useLocalDataProvider)) return (events: events, tasks: tasks, owner: owner);
  final base = ref.read(baseDatabaseProvider), active = ref.read(appDatabaseProvider).workspaceId;
  for (final wid in await base.knownWorkspaceIds()) {
    if (wid == active) continue;
    final db = wid == base.workspaceId ? base : AppDatabase.view(base, wid);
    final es = await db.events.all(), ts = await db.tasks.visible();
    events.addAll(es);
    tasks.addAll(ts);
    for (final e in es) {
      owner[e.id] = wid;
    }
    for (final t in ts) {
      owner['task:${t.id}'] = wid;
    }
  }
  return (events: events, tasks: tasks, owner: owner);
}

/// Nghe lịch và đồng bộ lịch nhắc mỗi khi sự kiện đổi (không làm gì khi lời nhắc chưa khả dụng).
final reminderAutoSyncProvider = Provider<void>((ref) {
  void run(AsyncValue<CalendarData> v, List<DayTask> tasks) {
    final data = v.asData?.value, coordinator = ref.read(reminderCoordinatorProvider);
    final activeWid = ref.read(appDatabaseProvider).workspaceId;
    if (data == null || coordinator == null) return;
    final failure = ref.read(reminderFailureProvider.notifier);
    // Lỗi của bộ lập lịch không được làm hỏng lịch: coordinator đã gom lỗi từng lần nhắc, đây chặn thêm lỗi bất ngờ.
    // Nhắc phủ MỌI không gian trên máy (Q189): nhắc của không gian không đang mở vẫn giữ, đổi không gian không làm mất.
    unawaited(_otherWorkspaceItems(ref).then((other) => coordinator.sync([...data.events, ...other.events], tasks: [...tasks, ...other.tasks], workspaceOf: {for (final e in data.events) e.id: activeWid, for (final t in tasks) 'task:${t.id}': activeWid, ...other.owner}, now: ref.read(clockProvider)().toUtc(), viewerTz: ref.read(viewerTzProvider), prefs: ref.read(notificationPrefsProvider), hiddenNoteIds: _hiddenNoteIds(ref.read(noteLockSettingsProvider)), l10n: lookupAppLocalizations(ref.read(localeProvider))).then<void>((r) {
      if (r != null) failure.set(r.failed.isNotEmpty);
    }, onError: (Object _) => failure.set(true))).then<void>((_) {}, onError: (Object _) {}));
  }

  // watch (không phải listen): mỗi lần lịch đổi provider dựng lại nên chạy lại đồng bộ.
  ref.watch(reminderPermissionEpochProvider); // vừa được cấp quyền thì đặt các nhắc đã có
  ref.watch(noteLockSettingsProvider); // khóa/mở khóa ghi chú thì lập lịch lại để che/hiện nội dung nhắc
  ref.watch(viewerTzProvider); // đổi múi giờ thì nhắc theo ngày (cả ngày, việc chỉ có ngày, giờ yên lặng) phải đặt lại
  ref.watch(localeProvider); // đổi ngôn ngữ thì lập lịch lại để nội dung thông báo theo ngôn ngữ mới
  ref.watch(notificationPrefsProvider); // đổi giờ yên lặng/loại nhắc thì lập lịch lại
  run(ref.watch(calendarProvider), ref.watch(tasksProvider).asData?.value.tasks ?? const []);
}, dependencies: [calendarProvider, tasksProvider]);

/// Trạng thái quyền thông báo để màn Checklist có hạn báo "chưa bật thông báo"; null khi lời nhắc chưa khả dụng. Làm mới bằng `ref.invalidate`.
final reminderGateProvider = FutureProvider.autoDispose<GateOutcome?>((ref) async => ref.watch(reminderCoordinatorProvider)?.permission());

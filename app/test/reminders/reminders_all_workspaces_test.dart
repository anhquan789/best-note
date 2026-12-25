import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q189: nhắc hẹn phủ MỌI không gian trên máy, không chỉ không gian đang mở (đổi không gian không làm mất nhắc của không gian kia).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late sql.Database raw;
  setUp(() => raw = sql.sqlite3.openInMemory());
  tearDown(() => raw.close());

  CalendarEvent ev(String id) => CalendarEvent.timed(id: id, title: 'Họp $id', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: 'UTC', reminders: const [10]);

  test('đang mở w1: nhắc của w1 và của không gian cá nhân đều được lập lịch; đổi không gian không làm mất nhắc bên kia', () async {
    final scheduler = FakeReminderScheduler();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 15)),
      currentRoleProvider.overrideWith(_Owner.new),
      reminderSchedulerProvider.overrideWithValue(scheduler),
      reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(ReminderPermission.granted)),
    ]);
    addTearDown(c.dispose);
    final base = c.read(baseDatabaseProvider);
    await base.events.upsert(ev('ep'));
    await AppDatabase.view(base, 'w1').events.upsert(ev('ew'));
    await AppDatabase.view(base, 'w2').events.upsert(ev('ex'));

    c.read(currentWorkspaceIdProvider.notifier).set('w1');
    c.listen(calendarProvider, (_, _) {});
    c.listen(reminderAutoSyncProvider, (_, _) {});
    await c.read(calendarProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect({for (final r in scheduler.scheduledReminders) r.eventId}, {'ep', 'ew', 'ex'});

    c.read(currentWorkspaceIdProvider.notifier).set('local-ws');
    await c.read(calendarProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect({for (final r in scheduler.scheduledReminders) r.eventId}, {'ep', 'ew', 'ex'});
  });
}

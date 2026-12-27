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
import 'package:drift/drift.dart' show ApplyInterceptor, QueryExecutor, QueryInterceptor, driftRuntimeOptions;
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../support/settle_until.dart';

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
    await settleUntil(() => {for (final r in scheduler.scheduledReminders) r.eventId}.containsAll(const ['ep', 'ew', 'ex']), atLeast: const Duration(milliseconds: 700));
    expect({for (final r in scheduler.scheduledReminders) r.eventId}, {'ep', 'ew', 'ex'});

    c.read(currentWorkspaceIdProvider.notifier).set('local-ws');
    await c.read(calendarProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect({for (final r in scheduler.scheduledReminders) r.eventId}, {'ep', 'ew', 'ex'});
  });

  test('nhắc được gắn mã không gian chứa nó (để chạm thông báo chuyển đúng không gian)', () async {
    final scheduler = FakeReminderScheduler();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(FakeCalendarScenario.empty)),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 15)),
      currentRoleProvider.overrideWith(_Owner.new),
      reminderSchedulerProvider.overrideWithValue(scheduler),
      reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(ReminderPermission.granted)),
    ]);
    addTearDown(c.dispose);
    await AppDatabase.view(c.read(baseDatabaseProvider), 'w2').events.upsert(ev('ex'));
    await c.read(baseDatabaseProvider).events.upsert(ev('ep'));
    c.listen(calendarProvider, (_, _) {});
    c.listen(reminderAutoSyncProvider, (_, _) {});
    await c.read(calendarProvider.future);
    await settleUntil(() => scheduler.scheduledReminders.any((r) => r.eventId == 'ex') && scheduler.scheduledReminders.any((r) => r.eventId == 'ep'), atLeast: const Duration(milliseconds: 700));
    final by = {for (final r in scheduler.scheduledReminders) r.eventId: r.workspaceId};
    expect(by['ex'], 'w2');
    expect(by['ep'], 'p_u1', reason: 'nhắc của không gian cá nhân mang mã gốc');
  });

  test('đọc lỗi các không gian khác: bỏ qua lượt lập nhắc đó, KHÔNG hủy nhắc đang có', () async {
    final scheduler = FakeReminderScheduler();
    final boom = _Boom();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false).interceptWith(boom)),
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(FakeCalendarScenario.empty)),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 15)),
      currentRoleProvider.overrideWith(_Owner.new),
      reminderSchedulerProvider.overrideWithValue(scheduler),
      reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(ReminderPermission.granted)),
    ]);
    addTearDown(c.dispose);
    await AppDatabase.view(c.read(baseDatabaseProvider), 'w2').events.upsert(ev('ex'));
    c.listen(calendarProvider, (_, _) {});
    c.listen(reminderAutoSyncProvider, (_, _) {});
    await c.read(calendarProvider.future);
    await settleUntil(() => {for (final r in scheduler.scheduledReminders) r.eventId}.contains('ex'), atLeast: const Duration(milliseconds: 700));
    expect({for (final r in scheduler.scheduledReminders) r.eventId}, {'ex'});

    boom.on = true;
    c.invalidate(calendarProvider);
    await c.read(calendarProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect({for (final r in scheduler.scheduledReminders) r.eventId}, {'ex'}, reason: 'lỗi đọc không được làm mất nhắc của không gian khác');
  });
}

class _Boom extends QueryInterceptor {
  bool on = false;
  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor e, String statement, List<Object?> args) {
    if (on && statement.contains('FROM "events"') || on && statement.toLowerCase().contains('from events')) throw StateError('đọc lỗi');
    return e.runSelect(statement, args);
  }
}

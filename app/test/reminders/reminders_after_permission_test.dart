// Bật quyền thông báo sau khi đã đặt nhắc: các nhắc đó phải vào lịch của hệ điều hành ngay, không chờ tới lần mở app sau (Q405).
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/widgets/day_watcher.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends FakeCalendarRepository {
  _Repo() : super(FakeCalendarScenario.empty);
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: [
        CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: 'Asia/Ho_Chi_Minh', reminders: const [10]),
      ], from: DateTime(2026, 11, 1), to: DateTime(2026, 12, 31));
}

void main() {
  Future<(ProviderContainer, FakeReminderScheduler, FakeReminderPermissionService)> boot(WidgetTester tester) async {
    final scheduler = FakeReminderScheduler();
    final permission = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
    final c = ProviderContainer(overrides: [
      reminderSchedulerProvider.overrideWithValue(scheduler),
      reminderPermissionServiceProvider.overrideWithValue(permission),
      calendarRepositoryProvider.overrideWithValue(_Repo()),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 20, 8)),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const DayWatcher(child: SizedBox())));
    c.listen(calendarProvider, (_, _) {});
    c.listen(reminderAutoSyncProvider, (_, _) {});
    await tester.pump(const Duration(milliseconds: 500));
    expect(scheduler.scheduledReminders, isEmpty, reason: 'chưa có quyền thì chưa đặt gì');
    return (c, scheduler, permission);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('cấp quyền trong app thì nhắc đã có được đặt ngay', (tester) async {
    final (c, scheduler, _) = await boot(tester);
    await c.read(reminderCoordinatorProvider)!.requestAfterPrimer();
    await settle(tester);
    expect(scheduler.scheduledReminders, hasLength(1));
    await close(tester);
  });

  testWidgets('bật quyền trong Cài đặt của máy rồi quay lại app thì nhắc được đặt', (tester) async {
    final (_, scheduler, permission) = await boot(tester);
    permission.current = ReminderPermission.granted;
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(tester);
    expect(scheduler.scheduledReminders, hasLength(1));
    await close(tester);
  });
}

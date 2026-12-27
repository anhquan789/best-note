import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/services/device_time_zone.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/core/widgets/day_watcher.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/settle_until.dart';
import '../support/test_fonts.dart';

/// Q316: đổi múi giờ (đi Hà Nội ↔ Tokyo) khi app đang mở: lời nhắc đặt lại đúng giờ địa phương mới, "hôm nay" và giờ theo người xem.
const hanoi = 'Asia/Ho_Chi_Minh', tokyo = 'Asia/Tokyo';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Zone implements DeviceTimeZone {
  String zone = hanoi;

  @override
  Future<String?> current() async => zone;
}

class _Calendar implements CalendarRepository {
  _Calendar(this.events);
  final List<CalendarEvent> events;

  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2027, 3, 1));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final _allDay = CalendarEvent.allDay(id: 'ngay', title: 'Nghỉ lễ', startDate: DateTime.utc(2026, 11, 2), reminders: const [0]);

ReminderCoordinator _coordinator(FakeReminderScheduler s) => ReminderCoordinator(scheduler: s, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)));

void main() {
  setUpAll(loadTestFonts);

  test('giờ yên lặng: đổi múi giờ thì lời nhắc đã dời được đặt lại theo giờ mới, không trùng', () async {
    // 23:00 Hà Nội = 01:00 hôm sau ở Tokyo: nằm trong giờ yên lặng ở cả hai nơi, hết yên lặng 07:00 địa phương.
    final event = CalendarEvent.timed(id: 'e', title: 'Họp', startUtc: DateTime.utc(2026, 11, 3, 3), endUtc: DateTime.utc(2026, 11, 3, 4), tz: hanoi, reminders: const [660]);
    final prefs = const NotificationPrefs().withQuiet(const QuietHours(enabled: true, start: 22, end: 7));
    final s = FakeReminderScheduler();
    final c = _coordinator(s);
    await c.sync([event], now: DateTime.utc(2026, 11, 1), viewerTz: hanoi, prefs: prefs);
    expect(s.scheduledReminders.single.fireAtUtc, utcFromWall(DateTime(2026, 11, 3, 7), hanoi));
    await c.sync([event], now: DateTime.utc(2026, 11, 1), viewerTz: tokyo, prefs: prefs);
    expect(s.scheduledReminders.single.fireAtUtc, utcFromWall(DateTime(2026, 11, 3, 7), tokyo));
  });

  test('đổi múi giờ máy khi app đang mở: sự kiện cả ngày được đặt lại 09:00 giờ địa phương mới', () async {
    final s = FakeReminderScheduler();
    final zone = _Zone();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [
      deviceTimeZoneProvider.overrideWithValue(zone),
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 1)),
      calendarRepositoryProvider.overrideWithValue(_Calendar([_allDay])),
      reminderCoordinatorProvider.overrideWithValue(_coordinator(s)),
    ]);
    addTearDown(c.dispose);
    c.listen(reminderAutoSyncProvider, (_, _) {});
    Future<void> settle(String zone) => settleUntil(() => s.scheduledReminders.length == 1 && s.scheduledReminders.single.fireAtUtc == utcFromWall(DateTime(2026, 11, 2, 9), zone), atLeast: const Duration(milliseconds: 400));
    await c.read(deviceTzProvider.notifier).refresh();
    await settle(hanoi);
    expect(s.scheduledReminders.single.fireAtUtc, utcFromWall(DateTime(2026, 11, 2, 9), hanoi));
    zone.zone = tokyo;
    await c.read(deviceTzProvider.notifier).refresh();
    await settle(tokyo);
    expect(s.scheduledReminders.single.fireAtUtc, utcFromWall(DateTime(2026, 11, 2, 9), tokyo));
  });

  testWidgets('app đang mở: trong vòng một phút phát hiện máy đã đổi múi giờ', (tester) async {
    final zone = _Zone();
    final c = ProviderContainer(overrides: [deviceTimeZoneProvider.overrideWithValue(zone)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const DayWatcher(child: SizedBox.shrink())));
    c.listen(deviceTzProvider, (_, _) {});
    await tester.pump(const Duration(seconds: 1));
    expect(c.read(viewerTzProvider), hanoi);
    zone.zone = tokyo;
    await tester.pump(const Duration(seconds: 61));
    await tester.pump();
    expect(c.read(viewerTzProvider), tokyo);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  Future<void> page(WidgetTester tester, Widget child, {required DateTime Function() clock, List<Override> overrides = const []}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: child))]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(clock), calendarRepositoryProvider.overrideWithValue(_Calendar(const [])), ...overrides],
      child: MaterialApp.router(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 2));
  }

  testWidgets('múi giờ hồ sơ Tokyo, máy còn ở giờ cũ: lịch ngày mở đúng "hôm nay" của Tokyo', (tester) async {
    // 20:00 UTC ngày 28 = 05:00 ngày 29 ở Tokyo.
    await page(tester, const CalendarDayPage(), clock: () => DateTime.utc(2026, 10, 28, 20), overrides: [profileTzProvider.overrideWith(_TokyoProfile.new)]);
    expect(find.textContaining('29/10'), findsWidgets);
    expect(find.textContaining('28/10'), findsNothing);
    await close(tester);
  });

  testWidgets('lịch tháng đang mở qua nửa đêm: dấu "hôm nay" chuyển sang ngày mới', (tester) async {
    var now = DateTime(2026, 10, 28, 23, 59, 30);
    await page(tester, const CalendarPage(), clock: () => now);
    FontWeight? weight(String day) => tester.widget<Text>(find.descendant(of: find.byKey(Key('month-day-$day')), matching: find.text(day.substring(8)))).style?.fontWeight;
    expect(weight('2026-10-28'), FontWeight.w800);
    now = DateTime(2026, 10, 29, 0, 0, 30);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(weight('2026-10-29'), FontWeight.w800);
    expect(weight('2026-10-28'), isNot(FontWeight.w800));
    await close(tester);
  });
}

class _TokyoProfile extends ProfileTzNotifier {
  @override
  String? build() => tokyo;
}

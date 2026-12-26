import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/core/widgets/notif_permission_flow.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/settings/calendar_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q269: lời nhắc mặc định cho sự kiện tạo mới.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final _now = DateTime(2026, 10, 26, 10, 40);

Future<ProviderContainer> _boot(WidgetTester tester, Widget home, {Map<String, Object> saved = const {}, bool reminders = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues(saved);
  final p = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(p),
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => _now),
      currentRoleProvider.overrideWith(_Owner.new),
      if (!reminders) reminderCoordinatorProvider.overrideWithValue(null), // không mở màn xin quyền che các nút
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: home)),
  ));
  final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  c.listen(calendarProvider, (_, _) {});
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  return c;
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

CalendarEvent _draft() => CalendarEvent.timed(id: 'new-1', title: 'Họp', startUtc: DateTime.utc(2026, 10, 27, 2), endUtc: DateTime.utc(2026, 10, 27, 3), tz: 'Asia/Ho_Chi_Minh');

String _summary(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data!;

void main() {
  setUpAll(loadTestFonts);

  testWidgets('cài đặt: chọn riêng cho sự kiện có giờ và cả ngày, lưu bền', (tester) async {
    final c = await _boot(tester, const CalendarSettingsPage());
    expect(c.read(defaultTimedReminderProvider), isNull);
    expect(c.read(defaultAllDayReminderProvider), isNull);
    await tester.tap(find.byKey(const Key('cal-reminder-timed-10')));
    await tester.tap(find.byKey(const Key('cal-reminder-allday-1440')));
    await tester.pump();
    expect((c.read(defaultTimedReminderProvider), c.read(defaultAllDayReminderProvider)), (10, 1440));
    final p = await SharedPreferences.getInstance();
    expect((p.getInt('pref.cal.reminderTimed'), p.getInt('pref.cal.reminderAllDay')), (10, 1440));
    await tester.tap(find.byKey(const Key('cal-reminder-timed-none')));
    await tester.pump();
    expect(c.read(defaultTimedReminderProvider), isNull);
    await _close(tester);
  });

  testWidgets('chọn một lời nhắc mặc định thì xin quyền thông báo; chọn "Không nhắc" thì không', (tester) async {
    await _boot(tester, const CalendarSettingsPage(), reminders: true);
    await tester.tap(find.byKey(const Key('cal-reminder-timed-none')));
    await tester.pumpAndSettle();
    expect(find.byType(NotifPrimerPage), findsNothing);
    await tester.tap(find.byKey(const Key('cal-reminder-timed-10')));
    await tester.pumpAndSettle();
    expect(find.byType(NotifPrimerPage), findsOneWidget);
    await _close(tester);
  });

  testWidgets('dữ liệu lưu hỏng thì về mặc định hiện tại (không nhắc)', (tester) async {
    for (final bad in <Object>['mười', 7, -5, 3.5]) {
      final c = await _boot(tester, const SizedBox(), saved: {'pref.cal.reminderTimed': bad, 'pref.cal.reminderAllDay': bad});
      expect(c.read(defaultTimedReminderProvider), isNull, reason: '$bad');
      expect(c.read(defaultAllDayReminderProvider), isNull, reason: '$bad');
      await _close(tester);
    }
  });

  testWidgets('sự kiện tạo mới nhận mặc định; đổi sang cả ngày thì theo mặc định cả ngày', (tester) async {
    await _boot(tester, CalendarEventEditPage.create(draft: _draft()), saved: {'pref.cal.reminderTimed': 10, 'pref.cal.reminderAllDay': 1440}, reminders: true);
    expect(_summary(tester), '10 phút');
    await tester.tap(find.text('Cả ngày'));
    await tester.pump();
    expect(_summary(tester), '1 ngày');
    await tester.tap(find.text('Cả ngày'));
    await tester.pump();
    expect(_summary(tester), '10 phút');
    await _close(tester);
  });

  testWidgets('người dùng bỏ lời nhắc trong biểu mẫu thì tôn trọng, kể cả khi đổi cả ngày', (tester) async {
    await _boot(tester, CalendarEventEditPage.create(draft: _draft()), saved: {'pref.cal.reminderTimed': 10, 'pref.cal.reminderAllDay': 1440}, reminders: true);
    await tester.tap(find.byKey(const Key('edit-reminders-summary')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rm-chip-10')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('rm-done')));
    await tester.pumpAndSettle();
    expect(_summary(tester), 'Không nhắc');
    await tester.tap(find.text('Cả ngày'));
    await tester.pump();
    expect(_summary(tester), 'Không nhắc');
    await _close(tester);
  });

  testWidgets('sự kiện cũ không đổi khi mở để sửa', (tester) async {
    final c = await _boot(tester, const SizedBox(), saved: {'pref.cal.reminderTimed': 10});
    final old = c.read(calendarProvider).value!.events.firstWhere((e) => !e.allDay && e.reminders.isEmpty);
    await _close(tester);
    await _boot(tester, CalendarEventEditPage(eventId: old.id), saved: {'pref.cal.reminderTimed': 10}, reminders: true);
    expect(_summary(tester), 'Không nhắc');
    await _close(tester);
  });

  testWidgets('tạo nhanh (createTimed không nêu lời nhắc) dùng mặc định; nêu rỗng thì không nhắc', (tester) async {
    final c = await _boot(tester, const SizedBox(), saved: {'pref.cal.reminderTimed': 30});
    final first = c.read(calendarProvider.notifier).createTimed(title: 'A', startUtc: DateTime.utc(2026, 10, 28, 2), endUtc: DateTime.utc(2026, 10, 28, 3), tz: 'UTC');
    await tester.pump(const Duration(seconds: 2));
    final a = await first;
    final second = c.read(calendarProvider.notifier).createTimed(title: 'B', startUtc: DateTime.utc(2026, 10, 28, 4), endUtc: DateTime.utc(2026, 10, 28, 5), tz: 'UTC', reminders: const []);
    await tester.pump(const Duration(seconds: 2));
    final b = await second;
    expect((a.reminders, b.reminders).toString(), '([30], [])');
    await _close(tester);
  });
}

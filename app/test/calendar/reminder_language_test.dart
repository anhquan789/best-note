// Mức nhắc theo ngôn ngữ đang chọn, ở bảng chọn nhắc và dòng tóm tắt của form sự kiện (thấy trên bản phát hành, Q405).
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart' show clockProvider, currentRoleProvider, localeProvider, CurrentRoleNotifier;
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  for (final (lang, ten, hour) in [('en', '10 min', '1 hour'), ('ja', '10分', '1時間')]) {
    testWidgets('$lang: chip, thẻ đã chọn, dòng xem trước và tóm tắt không còn tiếng Việt', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final l = lookupAppLocalizations(Locale(lang));
      expect((l.reminderLeadMinutes(10), l.reminderLeadHours(1)), (ten, hour), reason: 'chuỗi mong đợi của $lang');

      late ProviderContainer container;
      await tester.pumpWidget(ProviderScope(
        overrides: [
          calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
          localeProvider.overrideWithValue(Locale(lang)),
          currentRoleProvider.overrideWith(_Owner.new),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
          reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(ReminderPermission.granted)),
        ],
        child: Builder(builder: (context) {
          container = ProviderScope.containerOf(context);
          return MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildTheme(Brightness.light),
            home: const CalendarEventEditPage(eventId: 'e2'),
          );
        }),
      ));
      await tester.pump();
      container.listen(calendarProvider, (_, _) {});
      container.listen(membersProvider, (_, _) {});
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('edit-reminders-summary')));
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      expect(find.text(ten), findsOneWidget, reason: 'chip');
      expect(find.text(l.reminderLeadStart), findsOneWidget);
      expect(find.textContaining('phút'), findsNothing);
      for (final k in ['rm-chip-10', 'rm-chip-60']) {
        await tester.ensureVisible(find.byKey(Key(k)));
        await tester.tap(find.byKey(Key(k)));
        await tester.pumpAndSettle();
      }
      expect(find.descendant(of: find.byKey(const Key('rm-pill-10')), matching: find.text(ten)), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('rm-fire-10')), matching: find.textContaining('$ten ·')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rm-done')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data, '$ten, $hour');
    });
  }
}

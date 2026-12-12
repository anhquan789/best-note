import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/calendar/event_time.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q109 (WP-08): nối `changeEventTimeZone` (SCR-CAL-TZ) và `snapOutOfGap` (SCR-CAL-TIME) vào màn sửa sự kiện.
const vn = 'Asia/Ho_Chi_Minh', ny = 'America/New_York';

// Sự kiện không lặp ở Hà Nội, thứ Hai 2026-10-26 09:00-10:00 (02:00Z).
CalendarEvent single() => CalendarEvent.timed(id: 'one', title: 'Họp', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: vn);

// Sự kiện ở New York vào ngày chuyển sang giờ mùa hè (2026-03-08): 00:00-01:00 EST.
CalendarEvent springNy() => CalendarEvent.timed(id: 'sp', title: 'Trực', startUtc: DateTime.utc(2026, 3, 8, 5), endUtc: DateTime.utc(2026, 3, 8, 6), tz: ny);

Future<ProviderContainer> open(WidgetTester tester, CalendarEvent e, {String viewerTz = vn, DateTime? now, bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeCalendarRepository();
  await tester.runAsync(() => repo.createEvent(e));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('gốc'))),
    GoRoute(path: '/edit', builder: (_, _) => CalendarEventEditPage(eventId: e.id)),
  ]);
  addTearDown(router.dispose);
  late ProviderContainer c;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => now ?? DateTime(2026, 10, 26, 8)),
      viewerTzProvider.overrideWithValue(viewerTz),
      currentRoleProvider.overrideWith(_Owner.new),
      reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(ReminderPermission.granted)),
    ],
    child: Builder(builder: (context) {
      c = ProviderScope.containerOf(context);
      return MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        routerConfig: router,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)), child: c!),
      );
    }),
  ));
  await tester.pump();
  c.listen(calendarProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  await tester.pump(const Duration(milliseconds: 400));
  router.push('/edit');
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return c;
}

Future<void> pickZone(WidgetTester tester, String id) async {
  await tapVisible(tester, find.byKey(const Key('edit-tz-summary')));
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(Key('tz-row-$id')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('tz-done')));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
}

Future<void> setWeekly(WidgetTester tester) async {
  await tapVisible(tester, find.byKey(const Key('edit-repeat-summary')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('repeat-opt-weekly')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('repeat-done')));
  await tester.pumpAndSettle();
}

bool isLive(WidgetTester tester, Finder child) => find.ancestor(of: child, matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true)).evaluate().isNotEmpty;

void main() {
  setUpAll(loadTestFonts);

  group('đổi múi giờ (SCR-CAL-TZ) gọi changeEventTimeZone', () {
    testWidgets('giữ thời điểm UTC và hiện giờ mới theo múi giờ mới (liveRegion)', (tester) async {
      final c = await open(tester, single());
      expect(find.byKey(const Key('edit-tz-note')), findsNothing, reason: 'chưa đổi múi giờ thì chưa có ghi chú');
      await pickZone(tester, 'Asia/Tokyo');
      final note = find.byKey(const Key('edit-tz-note'));
      expect(note, findsOneWidget);
      expect(tester.widget<Text>(note).data, 'Giờ bắt đầu ở Tokyo: 11:00'); // 02:00Z = 11:00 Tokyo
      expect(isLive(tester, note), isTrue, reason: 'kết quả đổi múi giờ phải được đọc cho trình đọc màn hình');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = c.read(calendarProvider).value!.eventById('one')!;
      expect((e.tz, e.startUtc, e.endUtc), ('Asia/Tokyo', DateTime.utc(2026, 10, 26, 2), DateTime.utc(2026, 10, 26, 3)));
    });

    testWidgets('không có cảnh báo khi không lặp', (tester) async {
      await open(tester, single());
      await pickZone(tester, 'Asia/Tokyo');
      expect(find.byKey(const Key('edit-tz-warn')), findsNothing);
    });

    testWidgets('đang chọn lặp hằng tuần: luật do changeEventTimeZone trả về (BYDAY dời theo ngày) được lưu, kèm cảnh báo', (tester) async {
      final ev = single();
      final c = await open(tester, ev);
      await setWeekly(tester);
      await pickZone(tester, ny);
      // Kỳ vọng lấy từ chính hàm logic đã có (đã có test riêng), không tự tính ở màn.
      final expected = changeEventTimeZone(CalendarEvent.timed(id: 'x', title: 'x', startUtc: ev.startUtc!, endUtc: ev.endUtc!, tz: vn, rrule: 'FREQ=WEEKLY;BYDAY=MO'), ny);
      expect(expected.event.rrule, 'FREQ=WEEKLY;BYDAY=SU', reason: '09:00 Hà Nội thứ Hai = tối chủ nhật ở New York');
      final warn = find.byKey(const Key('edit-tz-warn'));
      expect(warn, findsOneWidget);
      expect(find.textContaining('Ngày lặp trong tuần đã dời'), findsOneWidget);
      expect(expected.occurrencesMoved, isTrue);
      expect(find.textContaining('Giờ mùa hè khác nhau'), findsOneWidget);
      expect(isLive(tester, warn), isTrue);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = c.read(calendarProvider).value!.eventById('one')!;
      expect((e.tz, e.rrule, e.startUtc), (ny, expected.event.rrule, ev.startUtc));
    });

    testWidgets('đổi rồi đổi lại múi giờ gốc: ghi chú biến mất, không còn lệch', (tester) async {
      await open(tester, single());
      await pickZone(tester, 'Asia/Tokyo');
      expect(find.byKey(const Key('edit-tz-note')), findsOneWidget);
      await pickZone(tester, vn);
      expect(find.byKey(const Key('edit-tz-note')), findsNothing);
    });
  });

  group('chọn giờ (SCR-CAL-TIME) đẩy giờ ra khỏi khoảng nhảy bằng snapOutOfGap', () {
    testWidgets('viewer ở New York, 2026-03-08: chọn 02:30 → lưu thành 03:00 và hiện ở dòng Bắt đầu', (tester) async {
      final c = await open(tester, springNy(), viewerTz: ny, now: DateTime(2026, 3, 8, 8));
      await tester.tap(find.text('Bắt đầu'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('hour-02')));
      await tester.pump(const Duration(milliseconds: 500));
      await tapVisible(tester, find.byKey(const Key('min-30')));
      await tester.pump(const Duration(milliseconds: 500));
      final note = find.textContaining('02:30 không có vào ngày này');
      expect(note, findsOneWidget);
      expect(find.textContaining('sẽ lưu thành 03:00'), findsOneWidget);
      expect(isLive(tester, note), isTrue);
      await tapVisible(tester, find.byKey(const Key('time-done')));
      await tester.pumpAndSettle();
      expect(find.text('03:00'), findsWidgets, reason: 'dòng Bắt đầu phải hiện giờ đã đẩy');
      expect(find.text('02:30'), findsNothing);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = c.read(calendarProvider).value!.eventById('sp')!;
      expect(wallTime(e.startUtc!, ny).hour * 60 + wallTime(e.startUtc!, ny).minute, 180);
    });

    testWidgets('ngày thường: giữ nguyên giờ đã chọn, không có thông báo', (tester) async {
      await open(tester, single());
      await tester.tap(find.text('Bắt đầu'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('hour-02')));
      await tester.pump(const Duration(milliseconds: 500));
      await tapVisible(tester, find.byKey(const Key('min-30')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('không có vào ngày này'), findsNothing);
      await tapVisible(tester, find.byKey(const Key('time-done')));
      await tester.pumpAndSettle();
      expect(find.text('02:30'), findsWidgets);
    });
  });

  group('ba ngôn ngữ, sáng/tối, chữ 200%', () {
    test('chuỗi mới có đủ vi/en/ja và giữ tham số', () async {
      for (final code in ['vi', 'en', 'ja']) {
        final l = await AppLocalizations.delegate.load(Locale(code));
        expect(l.calTzStartAt('Tokyo', '11:00'), allOf(contains('Tokyo'), contains('11:00')), reason: code);
        expect(l.calTzRuleShifted, isNotEmpty, reason: code);
        expect(l.calTzOccurrencesMoved, isNotEmpty, reason: code);
      }
      expect((await AppLocalizations.delegate.load(const Locale('en'))).calTzStartAt('Tokyo', '11:00'), 'Start time in Tokyo: 11:00');
      expect((await AppLocalizations.delegate.load(const Locale('ja'))).calTzStartAt('東京', '11:00'), '東京での開始時刻: 11:00');
    });

    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('ghi chú đổi múi giờ + cảnh báo không tràn (dark=$dark, chữ x$scale)', (tester) async {
          await open(tester, single(), dark: dark, scale: scale);
          await setWeekly(tester);
          await pickZone(tester, ny);
          expect(find.byKey(const Key('edit-tz-note')), findsOneWidget);
          expect(find.byKey(const Key('edit-tz-warn')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('thông báo giờ nhảy trong bảng chọn giờ không tràn (dark=$dark, chữ x$scale)', (tester) async {
          await open(tester, springNy(), viewerTz: ny, now: DateTime(2026, 3, 8, 8), dark: dark, scale: scale);
          await tester.tap(find.text('Bắt đầu'));
          await tester.pumpAndSettle();
          await tapVisible(tester, find.byKey(const Key('hour-02')));
          await tester.pump(const Duration(milliseconds: 500));
          await tapVisible(tester, find.byKey(const Key('min-30')));
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.textContaining('sẽ lưu thành 03:00'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

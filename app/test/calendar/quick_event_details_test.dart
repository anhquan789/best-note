import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/time_steps.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/calendar/time_sheet.dart';
import 'package:best_note/features/calendar/timezone_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q259: các nút của tạo nhanh và "Nhân bản" phải làm thật.
class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

final _today = DateTime(2026, 10, 26, 10, 40);

Future<(ProviderContainer, GoRouter)> _open(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (context, _) => Scaffold(body: Center(child: TextButton(onPressed: () => showQuickEvent(context, day: DateTime(2026, 10, 26)), child: const Text('Mở'))))),
    GoRoute(path: '/calendar/new', builder: (_, s) => CalendarEventEditPage.create(draft: s.extra! as CalendarEvent)),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => CalendarEventPage(eventId: s.pathParameters['id']!, occurrenceStart: s.uri.queryParameters['at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(int.parse(s.uri.queryParameters['at']!), isUtc: true))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => _today),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  c.listen(calendarProvider, (_, _) {});
  await tester.pump(const Duration(seconds: 1)); // lịch giả tải có độ trễ
  await tester.pumpAndSettle();
  return (c, router);
}

List<CalendarEvent> _events(ProviderContainer c) => c.read(calendarProvider).value!.events;

Future<void> _sheet(WidgetTester tester, String typed) async {
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), typed);
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('múi giờ suy từ độ lệch của máy hiện UTC+9, không lộ mã Etc (Q323)', (tester) async {
    await _open(tester);
    await _sheet(tester, 'Họp');
    await tester.tap(find.text('Asia/Ho_Chi_Minh'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(TimeZoneSheet))).pop('Etc/GMT-9');
    await tester.pumpAndSettle();
    expect(find.text('UTC+9'), findsOneWidget);
    expect(find.textContaining('Etc/'), findsNothing);
    await _close(tester);
  });

  testWidgets('chạm giờ mở bảng chọn giờ và áp vào sự kiện', (tester) async {
    final (c, _) = await _open(tester);
    await _sheet(tester, 'Họp');
    await tester.tap(find.text('11:00 – 12:00'));
    await tester.pumpAndSettle();
    expect(find.byType(TimeSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(TimeSheet))).pop(const DayRange(14 * 60, 15 * 60 + 30));
    await tester.pumpAndSettle();
    expect(find.text('14:00 – 15:30'), findsOneWidget);
    final chosen = tester.widgetList<Semantics>(find.byType(Semantics)).where((w) => w.properties.selected == true && w.properties.button == true).map((w) => w.properties.label);
    expect(chosen, isNot(contains('1 giờ')), reason: 'đang là 1 giờ 30 phút nên chip "1 giờ" không còn được chọn');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final e = _events(c).singleWhere((e) => e.title == 'Họp');
    expect(e.startUtc, DateTime.utc(2026, 10, 26, 7));
    expect(e.endUtc, DateTime.utc(2026, 10, 26, 8, 30));
    await _close(tester);
  });

  testWidgets('chạm múi giờ mở bảng chọn; sự kiện giữ thời điểm, mang múi giờ đã chọn', (tester) async {
    final (c, _) = await _open(tester);
    await _sheet(tester, 'Gọi Tokyo');
    await tester.tap(find.text('Asia/Ho_Chi_Minh'));
    await tester.pumpAndSettle();
    expect(find.byType(TimeZoneSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(TimeZoneSheet))).pop('Asia/Tokyo');
    await tester.pumpAndSettle();
    expect(find.text('Asia/Tokyo'), findsOneWidget);
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final e = _events(c).singleWhere((e) => e.title == 'Gọi Tokyo');
    expect(e.tz, 'Asia/Tokyo');
    expect(e.startUtc, DateTime.utc(2026, 10, 26, 4));
    await _close(tester);
  });

  testWidgets('"Thêm chi tiết" mang bản nháp sang màn sửa; hủy thì không để lại sự kiện', (tester) async {
    final (c, router) = await _open(tester);
    final before = _events(c).length;
    await _sheet(tester, 'Ôn tập 3pm mai');
    await tester.tap(find.text('Thêm chi tiết'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventEditPage), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, 'Ôn tập');
    expect(find.textContaining('27/10'), findsWidgets);
    expect(find.textContaining('15:00'), findsWidgets);
    expect(_events(c).length, before, reason: 'chưa lưu gì');
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventEditPage), findsNothing);
    expect(_events(c).length, before);
    expect(router.canPop(), isFalse);
    await _close(tester);
  });

  testWidgets('"Thêm chi tiết" rồi Lưu: đúng một sự kiện, giữ lặp', (tester) async {
    final (c, _) = await _open(tester);
    await _sheet(tester, 'Họp nhóm 9am hàng tuần');
    await tester.tap(find.text('Thêm chi tiết'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final mine = _events(c).where((e) => e.title == 'Họp nhóm').toList();
    expect(mine, hasLength(1));
    expect(mine.single.rrule, contains('WEEKLY'));
    await _close(tester);
  });

  testWidgets('nhân bản: sự kiện mới cùng nội dung, không kéo ghi chú liên kết; sự kiện lặp chỉ lấy lần đang xem', (tester) async {
    final (c, router) = await _open(tester);
    final source = CalendarEvent.timed(id: 'goc', title: 'Giao ban', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY;BYDAY=MO', location: 'Phòng 1', colorIndex: 3, noteId: 'n1', reminders: const [10]);
    // Kho giả có độ trễ: phải cho đồng hồ test chạy thì lời hứa mới xong.
    final created = c.read(calendarRepositoryProvider).createEvent(source);
    await tester.pump(const Duration(seconds: 1));
    await created;
    c.invalidate(calendarProvider);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final second = DateTime.utc(2026, 11, 2, 2);
    router.push('/calendar/event/goc?at=${second.millisecondsSinceEpoch}');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhân bản'));
    await tester.pumpAndSettle();
    final copy = _events(c).singleWhere((e) => e.title == 'Giao ban' && e.id != 'goc');
    expect((copy.startUtc, copy.endUtc), (second, second.add(const Duration(hours: 1))));
    expect((copy.rrule, copy.noteId, copy.location, copy.colorIndex), (null, '', 'Phòng 1', 3));
    expect(copy.reminders, [10]);
    expect(_events(c).singleWhere((e) => e.id == 'goc').rrule, isNotNull, reason: 'bản gốc không đổi');
    await _close(tester);
  });

  testWidgets('người chỉ xem không có "Nhân bản"', (tester) async {
    final (c, router) = await _open(tester, role: WorkspaceRole.viewer);
    router.push('/calendar/event/${_events(c).first.id}');
    await tester.pumpAndSettle();
    final menu = find.byType(PopupMenuButton<String>);
    if (menu.evaluate().isNotEmpty) {
      await tester.tap(menu);
      await tester.pumpAndSettle();
    }
    expect(find.text('Nhân bản'), findsNothing);
    await _close(tester);
  });
}

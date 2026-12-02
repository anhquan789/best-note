import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/features/calendar/widgets/hour_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

final _monday = DateTime(2026, 10, 26);

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<void> pumpPage(WidgetTester tester, Widget page, {WorkspaceRole role = WorkspaceRole.owner}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: page)),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> swipe(WidgetTester tester, double dx, {int ms = 150}) async {
  final from = tester.getCenter(find.byType(HourGrid)) + const Offset(0, -100);
  final g = await tester.startGesture(from);
  for (var i = 1; i <= 5; i++) {
    await tester.pump(Duration(milliseconds: ms ~/ 5));
    await g.moveTo(from + Offset(dx * i / 5, 0));
  }
  await g.up();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
  });

  testWidgets('ngày: vuốt trái sang ngày sau, vuốt phải về ngày trước', (tester) async {
    await pumpPage(tester, CalendarDayPage(initialDay: _monday));
    expect(find.text('Thứ Hai, 26/10'), findsWidgets);
    await swipe(tester, -180);
    expect(find.text('Thứ Ba, 27/10'), findsWidgets);
    await swipe(tester, 180);
    await swipe(tester, 180);
    expect(find.text('Chủ Nhật, 25/10'), findsWidgets);
  });

  testWidgets('tuần: vuốt trái sang tuần sau (2/11 – 8/11/2026), phải về tuần trước', (tester) async {
    await pumpPage(tester, CalendarWeekPage(initialDay: _monday));
    expect(find.text('26/10 – 1/11/2026'), findsOneWidget);
    await swipe(tester, -180);
    expect(find.text('2/11 – 8/11/2026'), findsOneWidget);
    await swipe(tester, 180);
    await swipe(tester, 180);
    expect(find.text('19/10 – 25/10/2026'), findsOneWidget);
  });

  testWidgets('người chỉ xem cũng vuốt chuyển được (chỉ là điều hướng)', (tester) async {
    await pumpPage(tester, CalendarDayPage(initialDay: _monday), role: WorkspaceRole.viewer);
    await swipe(tester, -180);
    expect(find.text('Thứ Ba, 27/10'), findsWidgets);
  });

  testWidgets('vuốt dọc để cuộn lưới không đổi ngày', (tester) async {
    await pumpPage(tester, CalendarDayPage(initialDay: _monday));
    await tester.drag(find.descendant(of: find.byType(HourGrid), matching: find.byType(SingleChildScrollView)), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(find.text('Thứ Hai, 26/10'), findsWidgets);
  });
}

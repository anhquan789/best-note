import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_list_page.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<GoRouter> pump(WidgetTester tester, Widget page) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: page)),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Center(child: Text('Chi tiết ${s.pathParameters['id']}')))),
    GoRoute(path: '/calendar/day', builder: (_, _) => const Scaffold(body: Text('ngày'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
      currentRoleProvider.overrideWith(_Role.new),
    ],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return router;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('tháng: chạm sự kiện trong ngăn xem trước mở chi tiết (không mở màn Ngày)', (tester) async {
    await pump(tester, const CalendarPage());
    await tester.tap(find.text('Khách hàng Nhật: demo'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết e2'), findsOneWidget);
  });

  testWidgets('ngày: chạm khối sự kiện mở chi tiết', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const CalendarDayPage());
    await tester.tap(find.bySemanticsLabel(RegExp('^Khách hàng Nhật: demo,')));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết e2'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tuần: chạm khối sự kiện mở chi tiết', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const CalendarWeekPage());
    await tester.tap(find.bySemanticsLabel(RegExp('^Khách hàng Nhật: demo,')));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết e2'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('danh sách: chạm dòng sự kiện mở chi tiết', (tester) async {
    await pump(tester, const CalendarListPage());
    await tester.tap(find.text('Báo cáo tuần'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết e3'), findsOneWidget);
  });
}

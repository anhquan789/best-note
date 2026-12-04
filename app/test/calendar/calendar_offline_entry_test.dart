import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

late GoRouter router;

String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;

/// Lối vào SCR-CAL-OFFLINE: nút "Chi tiết" của biểu ngữ ngoại tuyến (tháng, tuần, ngày) và mục "Xem khi ngoại tuyến" ở menu của tháng.
Future<void> open(WidgetTester tester, Widget page) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: page)),
    GoRoute(path: '/calendar/offline', builder: (_, _) => const Scaffold(body: Text('Màn ngoại tuyến'))),
    GoRoute(path: '/calendar/meetings', builder: (_, _) => const Scaffold(body: Text('Màn họp'))),
    GoRoute(path: '/calendar/google', builder: (_, _) => const Scaffold(body: Text('Màn Lịch Google'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
      offlineProvider.overrideWith(_Offline.new),
    ],
    child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  for (final (name, page) in [('tháng', const CalendarPage()), ('tuần', const CalendarWeekPage()), ('ngày', const CalendarDayPage())]) {
    testWidgets('trang $name: "Chi tiết" ở biểu ngữ ngoại tuyến mở màn Lịch khi ngoại tuyến', (tester) async {
      await open(tester, page);
      await tester.tap(find.text('Chi tiết'));
      await tester.pumpAndSettle();
      expect(location, '/calendar/offline');
      await unmount(tester);
    });
  }

  testWidgets('menu của trang tháng có "Xem khi ngoại tuyến" mở cùng màn', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester, const CalendarPage());
    await tester.tap(find.bySemanticsLabel('Thêm').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem khi ngoại tuyến'));
    await tester.pumpAndSettle();
    expect(location, '/calendar/offline');
    h.dispose();
    await unmount(tester);
  });

  testWidgets('menu của trang tháng có "Họp và ghi chú" mở /calendar/meetings (SCR-MEET-MARKS)', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester, const CalendarPage());
    await tester.tap(find.bySemanticsLabel('Thêm').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Họp và ghi chú'));
    await tester.pumpAndSettle();
    expect(location, '/calendar/meetings');
    h.dispose();
    await unmount(tester);
  });

  testWidgets('menu của trang tháng có "Lịch Google" mở /calendar/google (SCR-GCAL-OVERLAY)', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester, const CalendarPage());
    await tester.tap(find.bySemanticsLabel('Thêm').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lịch Google'));
    await tester.pumpAndSettle();
    expect(location, '/calendar/google');
    h.dispose();
    await unmount(tester);
  });
}

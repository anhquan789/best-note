import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/calendar/calendar_date_page.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_list_page.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q258: nút Tìm, "⋯" và "Chi tiết" ở các màn Lịch phải mở màn thật.
class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

final _day = DateTime(2026, 10, 26);
final _pages = <String, Widget Function()>{
  'tháng': () => CalendarPage(initialDay: _day),
  'tuần': () => CalendarWeekPage(initialDay: _day),
  'ngày': () => CalendarDayPage(initialDay: _day),
  'danh sách': () => CalendarListPage(initialDay: _day),
};

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<GoRouter> _open(WidgetTester tester, Widget page) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  Widget stub(String name) => Scaffold(body: Text('MÀN $name'));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: page)),
    for (final p in ['search', 'offline', 'google', 'meetings']) GoRoute(path: '/calendar/$p', builder: (_, _) => stub(p)),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [offlineProvider.overrideWith(_Offline.new), clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 8))],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await _settle(tester);
  return router;
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  setUpAll(loadTestFonts);

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    testWidgets('lịch $name: nút Tìm mở màn tìm kiếm', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, page());
      await tester.tap(find.bySemanticsLabel('Tìm sự kiện'));
      await _settle(tester);
      expect(find.text('MÀN search'), findsOneWidget);
      handle.dispose();
      await _close(tester);
    });

    testWidgets('lịch $name: "⋯" mở cùng bảng, mỗi mục tới một màn thật', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (label, target) in [('Tìm sự kiện', 'search'), ('Lịch Google', 'google'), ('Họp và ghi chú', 'meetings'), ('Xem khi ngoại tuyến', 'offline')]) {
        final router = await _open(tester, page());
        await tester.tap(find.bySemanticsLabel('Thêm').first);
        await _settle(tester);
        expect(find.text('Widget lịch'), findsNothing, reason: 'chưa có màn thì không mời bấm');
        final item = find.byWidgetPredicate((w) => w is PopupMenuItem<String> && w.value == target);
        expect(item, findsOneWidget, reason: label);
        await tester.tap(item);
        await _settle(tester);
        expect(find.text('MÀN $target'), findsOneWidget, reason: label);
        expect(router.canPop(), isTrue);
        await _close(tester);
      }
      handle.dispose();
    });
  }

  for (final (name, page) in [('danh sách', _pages['danh sách']!), ('một ngày', () => CalendarDatePage(day: _day))]) {
    testWidgets('lịch $name ngoại tuyến: "Chi tiết" mở màn lịch ngoại tuyến', (tester) async {
      await _open(tester, page());
      await tester.tap(find.text('Chi tiết'));
      await _settle(tester);
      expect(find.text('MÀN offline'), findsOneWidget);
      await _close(tester);
    });
  }

  testWidgets('tìm từ Lịch mở ở tab Sự kiện', (tester) async {
    await tester.pumpWidget(ProviderScope(child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: SearchPage(initialEvents: true)))));
    await _settle(tester);
    expect(find.text(vi.searchEventsEmptyText), findsOneWidget);
    await _close(tester);
  });

  testWidgets('app có route /calendar/search', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final match = c.read(routerProvider).configuration.findMatch(Uri.parse('/calendar/search'));
    expect(match.matches, isNotEmpty);
    expect(match.isError, isFalse);
  });
}

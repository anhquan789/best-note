import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';

class _Repo implements CalendarRepository {
  _Repo(this.events, {this.fail = false});
  final List<CalendarEvent> events;
  final bool fail;
  @override
  Future<CalendarData> load(DateTime around) async {
    if (fail) throw CalendarException('lỗi');
    return CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

CalendarEvent ev(String id, String title, {String location = ''}) => CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: vn, location: location);

final _events = [ev('e1', 'Họp kế hoạch quý 4', location: 'Phòng Sen · 3F'), ev('e2', 'Ăn trưa cùng khách'), ev('e3', 'Retro sprint 12', location: 'Hà Nội')];

class Host {
  Host(this.router);
  final GoRouter router;
  String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;
}

Future<Host> pump(WidgetTester tester, {List<CalendarEvent>? events, bool fail = false, bool dark = false, double scale = 1, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SearchPage())),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Text('SỰ KIỆN ${s.pathParameters['id']}'))),
    GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('GHI CHÚ'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      notesRepositoryProvider.overrideWithValue(FakeNotesRepository()),
      calendarRepositoryProvider.overrideWithValue(_Repo(events ?? _events, fail: fail)),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(lang),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return Host(router);
}

Future<void> type(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}


Finder k(String key) => find.byKey(Key(key));
bool selected(WidgetTester tester, String key) => tester.getSemantics(k(key)).flagsCollection.isSelected == Tristate.isTrue;

Future<void> tap(WidgetTester tester, String key) async {
  await tester.tap(k(key));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Q127: chip lọc "Tất cả" (mặc định) và "Chỉ lịch" cạnh chip thư mục, theo prototype srch-home.html.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định "Tất cả" được chọn, "Chỉ lịch" và thư mục thì không', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    expect(selected(tester, 'filter-all'), isTrue);
    expect(selected(tester, 'filter-calendar'), isFalse);
    expect(selected(tester, 'filter-folder-f1'), isFalse);
    sem.dispose();
  });

  testWidgets('"Chỉ lịch" chuyển sang tab Sự kiện; chip vẫn còn để quay lại', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    await tap(tester, 'filter-calendar');
    expect(find.text('Tìm sự kiện'), findsOneWidget);
    expect(selected(tester, 'filter-calendar'), isTrue);
    expect(selected(tester, 'filter-all'), isFalse);
    sem.dispose();
  });

  testWidgets('chọn thư mục rồi "Tất cả" bỏ lọc thư mục và quay về tab Ghi chú', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    await tap(tester, 'filter-folder-f1');
    expect(selected(tester, 'filter-folder-f1'), isTrue);
    expect(selected(tester, 'filter-all'), isFalse);
    await tap(tester, 'filter-all');
    expect(selected(tester, 'filter-folder-f1'), isFalse);
    expect(selected(tester, 'filter-all'), isTrue);
    sem.dispose();
  });

  testWidgets('từ "Chỉ lịch" bấm "Tất cả" quay về Ghi chú; bấm chip thư mục cũng rời tab Sự kiện', (tester) async {
    await pump(tester);
    await tap(tester, 'filter-calendar');
    await tap(tester, 'filter-all');
    expect(find.text('Tìm sự kiện'), findsNothing);
    await tap(tester, 'filter-calendar');
    await tap(tester, 'filter-folder-f2');
    expect(find.text('Tìm sự kiện'), findsNothing);
  });

  testWidgets('chip thư mục chỉ áp cho ghi chú: sang Chỉ lịch không còn thư mục nào được chọn', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    await tap(tester, 'filter-folder-f1');
    await tap(tester, 'filter-calendar');
    expect(selected(tester, 'filter-folder-f1'), isFalse);
    sem.dispose();
  });

  testWidgets('"Chỉ lịch" tìm đúng sự kiện', (tester) async {
    await pump(tester);
    await tap(tester, 'filter-calendar');
    await type(tester, 'retro');
    expect(find.textContaining('Retro sprint 12'), findsWidgets);
  });

  for (final (lang, all, cal) in [('en', 'All', 'Calendar only'), ('ja', 'すべて', 'カレンダーのみ'), ('vi', 'Tất cả', 'Chỉ lịch')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, lang: lang);
      expect(find.descendant(of: k('filter-all'), matching: find.text(all)), findsOneWidget);
      expect(find.descendant(of: k('filter-calendar'), matching: find.text(cal)), findsOneWidget);
    });
  }

  testWidgets('vùng chạm ≥ 44; tối và chữ 200% không tràn', (tester) async {
    await pump(tester, dark: true, scale: 2);
    for (final key in ['filter-all', 'filter-calendar', 'filter-folder-f1']) {
      expect(tester.getSize(k(key)).height, greaterThanOrEqualTo(44), reason: key);
    }
    expect(tester.takeException(), isNull);
  });
}

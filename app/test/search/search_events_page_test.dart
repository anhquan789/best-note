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

Future<void> toEvents(WidgetTester tester, String tab) async {
  await tester.tap(find.text(tab));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> type(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Q118: tab Sự kiện của SCR-SRCH-HOME tìm thật trong sự kiện lịch (không còn "sắp có").
void main() {
  setUpAll(loadTestFonts);

  testWidgets('chưa gõ: trạng thái "Tìm sự kiện" (không còn chữ "sắp có")', (tester) async {
    await pump(tester);
    await toEvents(tester, 'Sự kiện');
    expect(find.text('Tìm sự kiện'), findsOneWidget);
    expect(find.textContaining('Gõ tên sự kiện'), findsOneWidget);
    expect(find.text('Chưa tìm được sự kiện'), findsNothing);
    expect(find.textContaining('tab Lịch hoàn thiện'), findsNothing);
  });

  testWidgets('gõ từ khóa có dấu và không dấu ra đúng sự kiện, kèm địa điểm', (tester) async {
    await pump(tester);
    await toEvents(tester, 'Sự kiện');
    await type(tester, 'họp kế hoạch');
    expect(find.byKey(const Key('event-hit-e1')), findsOneWidget);
    expect(find.byKey(const Key('event-hit-e2')), findsNothing);
    expect(find.textContaining('Phòng Sen', findRichText: true), findsOneWidget);
    await type(tester, 'an trua');
    expect(find.byKey(const Key('event-hit-e2')), findsOneWidget);
    expect(find.byKey(const Key('event-hit-e1')), findsNothing);
    await type(tester, 'ha noi'); // theo địa điểm
    expect(find.byKey(const Key('event-hit-e3')), findsOneWidget);
  });

  testWidgets('bấm kết quả mở đúng màn sự kiện', (tester) async {
    final h = await pump(tester);
    await toEvents(tester, 'Sự kiện');
    await type(tester, 'retro');
    await tester.tap(find.byKey(const Key('event-hit-e3')));
    await tester.pumpAndSettle();
    expect(h.location, '/calendar/event/e3');
    expect(find.text('SỰ KIỆN e3'), findsOneWidget);
  });

  testWidgets('không có kết quả: báo từ khóa và gợi ý', (tester) async {
    await pump(tester);
    await toEvents(tester, 'Sự kiện');
    await type(tester, 'xyz');
    expect(find.text('Không có kết quả cho “xyz”'), findsOneWidget);
    expect(find.textContaining('Thử từ khóa khác'), findsOneWidget);
  });

  testWidgets('chưa có sự kiện nào: tìm gì cũng báo không có kết quả; lỗi tải hiện nút thử lại', (tester) async {
    await pump(tester, events: const []);
    await toEvents(tester, 'Sự kiện');
    await type(tester, 'họp');
    expect(find.text('Không có kết quả cho “họp”'), findsOneWidget);
    await pump(tester, fail: true);
    await toEvents(tester, 'Sự kiện');
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('tab Ghi chú không đổi: vẫn tìm ghi chú, không bị ảnh hưởng bởi sự kiện', (tester) async {
    await pump(tester);
    await type(tester, 'họp');
    expect(find.byKey(const Key('event-hit-e1')), findsNothing);
    expect(find.textContaining('KẾT QUẢ'), findsOneWidget);
  });

  testWidgets('đổi sang tab Sự kiện giữ từ khóa đã gõ', (tester) async {
    await pump(tester);
    await type(tester, 'retro');
    await toEvents(tester, 'Sự kiện');
    expect(find.byKey(const Key('event-hit-e3')), findsOneWidget);
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('chuỗi trạng thái ở $lang', (tester) async {
      await pump(tester, lang: lang);
      await toEvents(tester, lang == 'en' ? 'Events' : 'イベント');
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l.searchEventsEmptyTitle), findsOneWidget);
      await type(tester, 'xyz');
      expect(find.text(l.searchNoResultTitle('xyz')), findsOneWidget);
      expect(find.text(l.searchEventsNoResultText), findsOneWidget);
    });
  }

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('kết quả sự kiện không tràn (dark=$dark, chữ x$scale)', (tester) async {
        await pump(tester, dark: dark, scale: scale);
        await toEvents(tester, 'Sự kiện');
        await type(tester, 'họp');
        expect(find.byKey(const Key('event-hit-e1')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';

/// Q306: kết quả sự kiện trong Tìm kiếm ghi năm khi khác năm nay; sự kiện lặp hiện và mở lần gần hôm nay nhất.
class _Repo implements CalendarRepository {
  _Repo(this.events);
  final List<CalendarEvent> events;

  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

// Thứ Tư 28/10/2026.
final _today = DateTime(2026, 10, 28, 12);

CalendarEvent _timed(String id, DateTime startUtc, {String? rrule}) =>
    CalendarEvent.timed(id: id, title: 'Họp $id', startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: vn, rrule: rrule);

Future<GoRouter> _search(WidgetTester tester, List<CalendarEvent> events, {String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SearchPage(initialEvents: true))),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Text('SỰ KIỆN ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => _today),
      viewerTzProvider.overrideWithValue(vn),
      notesRepositoryProvider.overrideWithValue(FakeNotesRepository()),
      calendarRepositoryProvider.overrideWithValue(_Repo(events)),
    ],
    child: MaterialApp.router(
      theme: buildTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(lang),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: c!),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.enterText(find.byType(TextField), 'họp');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return router;
}

void main() {
  setUpAll(loadTestFonts);

  test('ngày khác năm nay ghi đủ năm, đúng thứ tự từng ngôn ngữ', () {
    final old = DateTime(2024, 10, 28), now = DateTime(2026, 10, 26);
    expect(const CalendarLabels(Locale('vi')).dayInYear(old, 2026), 'Thứ Hai, 28/10/2024');
    expect(const CalendarLabels(Locale('en')).dayInYear(old, 2026), 'Monday, 10/28/2024');
    expect(const CalendarLabels(Locale('ja')).dayInYear(old, 2026), '2024年10月28日 月曜日');
    for (final lang in ['vi', 'en', 'ja']) {
      final labels = CalendarLabels(Locale(lang));
      expect(labels.dayInYear(now, 2026), labels.dayLabel(now));
    }
  });

  testWidgets('kết quả khác năm có năm, cùng năm thì không', (tester) async {
    await _search(tester, [
      _timed('cũ', DateTime.utc(2024, 10, 28, 2)),
      CalendarEvent.allDay(id: 'xa', title: 'Họp xa', startDate: DateTime(2028, 10, 30)),
      _timed('nay', DateTime.utc(2026, 10, 26, 2)),
    ]);
    expect(find.textContaining('28/10/2024 · 09:00'), findsOneWidget);
    expect(find.textContaining('30/10/2028 · '), findsOneWidget);
    expect(find.text('Thứ Hai, 26/10 · 09:00'), findsOneWidget);
  });

  testWidgets('sự kiện lặp hiện và mở lần gần hôm nay nhất', (tester) async {
    final router = await _search(tester, [_timed('w', DateTime.utc(2024, 1, 1, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO')]);
    expect(find.text('Thứ Hai, 26/10 · 09:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-hit-w')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation, '/calendar/event/w');
    expect(router.state.uri.queryParameters['at'], '${DateTime.utc(2026, 10, 26, 2).millisecondsSinceEpoch}');
  });

  testWidgets('chuỗi đã hết từ lâu: hiện lần CUỐI cùng', (tester) async {
    await _search(tester, [_timed('hết', DateTime.utc(2023, 1, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO;COUNT=10')]);
    expect(find.textContaining('6/3/2023 · 09:00'), findsOneWidget);
  });

  testWidgets('gõ tiếp hay xóa ô tìm không trải lại chuỗi lặp', (tester) async {
    await _search(tester, [_timed('w', DateTime.utc(2024, 1, 1, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO')]);
    final builds = nearestOccurrenceBuilds;
    for (final q in ['họp w', '', 'họp']) {
      await tester.enterText(find.byType(TextField), q);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.byKey(const Key('event-hit-w')), findsOneWidget);
    expect(nearestOccurrenceBuilds, builds);
  });

  testWidgets('cùng điểm khớp: gần hôm nay đứng trước', (tester) async {
    await _search(tester, [
      _timed('a', DateTime.utc(2024, 10, 28, 2)),
      _timed('b', DateTime.utc(2028, 10, 30, 2)),
      _timed('c', DateTime.utc(2026, 11, 2, 2)),
      _timed('d', DateTime.utc(2020, 1, 6, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO'),
    ]);
    double y(String id) => tester.getTopLeft(find.byKey(Key('event-hit-$id'))).dy;
    // d: lần 26/10 (2 ngày), c: 2/11 (5 ngày), b: 2 năm lẻ 2 ngày, a: đúng 2 năm.
    expect(y('d'), lessThan(y('c')));
    expect(y('c'), lessThan(y('a')));
    expect(y('a'), lessThan(y('b')));
  });

  test('xếp hàng nghìn kết quả chỉ tính khoảng cách tới hôm nay một lần cho mỗi sự kiện', () {
    var calls = 0;
    final hits = searchEvents([for (var i = 0; i < 300; i++) _timed('$i', DateTime.utc(2026, 1, 1 + (i * 37) % 300))], 'họp', daysAway: (e) {
      calls++;
      return e.startUtc!.difference(DateTime.utc(2026, 6, 1)).inDays.abs();
    });
    expect(hits, hasLength(300));
    expect(calls, 300);
  });
}

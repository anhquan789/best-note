import 'package:best_note/data/providers/meeting_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/meeting/event_note_series.dart';
import 'package:best_note/core/widgets/series_timeline.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/calendar_range_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/features/calendar/calendar_date_page.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:best_note/features/calendar/calendar_list_page.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/features/calendar/daily_note_page.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q299: lịch và việc xem được ở mọi ngày có trong máy, không chỉ tháng -2 đến +2.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime(2026, 12, 26, 8);
const _tz = 'Asia/Ho_Chi_Minh';

final _far = <String, DateTime>{
  'sau 6 thang': DateTime(2027, 6, 21),
  'sau 2 nam': DateTime(2028, 12, 18),
  'truoc 6 thang': DateTime(2026, 6, 22),
  'truoc 2 nam': DateTime(2024, 12, 16),
};

CalendarEvent _timed(String id, String title, DateTime day) =>
    CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(day.year, day.month, day.day, 2), endUtc: DateTime.utc(day.year, day.month, day.day, 3), tz: _tz, revision: 1);

class _Counting extends DriftCalendarRepository {
  _Counting(super.db) : super(timeZone: () => _tz);
  var ranges = 0;
  @override
  Future<List<CalendarEvent>> range(DateTime from, DateTime to) {
    ranges++;
    return super.range(from, to);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late AppDatabase db;
  late ProviderContainer c;
  late _Counting repo;
  late GoRouter router;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> boot(WidgetTester tester, Widget page, {List overrides = const [], Future<void> Function()? seed}) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    repo = _Counting(db);
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      appDatabaseProvider.overrideWithValue(db),
      calendarRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => _now),
      reminderCoordinatorProvider.overrideWithValue(null),
      ...overrides,
    ]);
    await tester.runAsync(() async {
      var i = 0;
      for (final e in _far.entries) {
        await db.events.upsert(_timed('e${i++}', 'Họp ${e.key}', e.value));
        await db.events.upsert(CalendarEvent.allDay(id: 'a$i', title: 'Nghỉ ${e.key}', startDate: e.value, revision: 1));
        await db.tasks.upsert(DayTask.dated(id: 't$i', title: 'Việc ${e.key}', dueDate: e.value, done: true, revision: 1));
      }
      await db.tasks.upsert(DayTask.dated(id: 'qua-han', title: 'Việc quá hạn cũ', dueDate: DateTime(2026, 1, 5), revision: 1));
      if (seed != null) await seed();
    });
    router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => Scaffold(body: page)),
      GoRoute(path: '/calendar/event/:id', builder: (_, s) => CalendarEventPage(eventId: s.pathParameters['id']!)),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 5));
    }
  }

  void noNetworkClaim() {
    expect(find.text(l.calRangeNotLoaded), findsNothing);
    expect(find.text(l.calDayNotLoaded), findsNothing);
    expect(find.text(l.calWeekNotLoaded), findsNothing);
  }

  final pages = <String, Widget Function(DateTime)>{
    'tháng': (d) => CalendarPage(initialDay: d),
    'tuần': (d) => CalendarWeekPage(initialDay: d),
    'ngày': (d) => CalendarDayPage(initialDay: d),
    'lịch ngày': (d) => CalendarDatePage(day: d),
    'danh sách': (d) => CalendarListPage(initialDay: d),
  };
  for (final page in pages.entries) {
    testWidgets('màn ${page.key}: sự kiện cách 6 tháng và 2 năm, cả trước lẫn sau', (tester) async {
      for (final at in _far.entries) {
        await boot(tester, page.value(at.value));
        expect(find.textContaining('Họp ${at.key}'), findsWidgets, reason: at.key);
        expect(find.textContaining('Nghỉ ${at.key}'), findsWidgets, reason: at.key);
        noNetworkClaim();
        await close(tester);
      }
    });
  }

  testWidgets('lịch ngày ở xa hiện cả việc; hôm nay vẫn thấy việc quá hạn từ lâu', (tester) async {
    await boot(tester, CalendarDatePage(day: _far['sau 2 nam']!));
    expect(find.text('Việc sau 2 nam'), findsOneWidget);
    await close(tester);
    await boot(tester, CalendarDatePage(day: _now));
    expect(find.text('Việc quá hạn cũ'), findsOneWidget);
    await close(tester);
  });

  testWidgets('ghi chú ngày ở xa hiện việc gắn với nó', (tester) async {
    final day = _far['sau 6 thang']!;
    await boot(tester, DailyNotePage(day: day), seed: () async {
      await db.notes.upsert(NoteRecord(doc: NoteDocument(id: dailyNoteId(day), title: 'Ngày', blocks: const []), updatedAt: _now));
      await db.tasks.upsert(DayTask.dated(id: 'dn', title: 'Việc của ghi chú ngày', dueDate: day, noteId: dailyNoteId(day), revision: 1));
    });
    expect(find.text('Việc của ghi chú ngày'), findsOneWidget);
    await close(tester);
  });

  testWidgets('mở thẳng đường dẫn sự kiện ở xa', (tester) async {
    await boot(tester, const SizedBox());
    router.go('/calendar/event/e1');
    await settle(tester);
    expect(find.text('Họp sau 2 nam'), findsWidgets);
    await close(tester);
  });

  testWidgets('tạo sự kiện sáu tháng sau, dữ liệu đọc lại vẫn còn; vào lại màn vẫn thấy', (tester) async {
    final day = DateTime(2027, 7, 12);
    await boot(tester, CalendarDatePage(day: _now));
    await tester.runAsync(() => c.read(calendarProvider.notifier).create(_timed('moi', 'Vừa tạo', day).copyWith(revision: 0)));
    c.read(localWriteTickProvider.notifier).bump();
    await settle(tester);
    expect(c.read(calendarProvider).requireValue.eventById('moi'), isNotNull);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: InheritedGoRouter(goRouter: router, child: Scaffold(body: CalendarDatePage(day: day))))));
    await settle(tester);
    expect(find.text('Vừa tạo'), findsWidgets);
    await close(tester);
  });

  testWidgets('kéo về từ máy khác: sự kiện ở khoảng đang xem tự hiện', (tester) async {
    final day = _far['sau 2 nam']!;
    await boot(tester, CalendarDatePage(day: day));
    await tester.runAsync(() => db.events.upsert(_timed('keo', 'Máy khác tạo', day)));
    c.read(localWriteTickProvider.notifier).bump();
    await settle(tester);
    expect(find.text('Máy khác tạo'), findsWidgets);
    await close(tester);
  });

  testWidgets('Tìm kiếm thấy sự kiện ở mọi thời điểm', (tester) async {
    await boot(tester, const SearchPage(initialEvents: true));
    await tester.enterText(find.byType(TextField).first, 'truoc 2 nam');
    await settle(tester);
    expect(find.byKey(const Key('event-hit-e3')), findsOneWidget);
    await close(tester);
  });

  testWidgets('nạp thêm theo khoảng đang xem: quanh hôm nay không đọc thêm; vuốt tháng không đọc lại mỗi lần', (tester) async {
    await boot(tester, const CalendarPage());
    expect(repo.ranges, 0, reason: 'khoảng quanh hôm nay đã có sẵn');
    for (var i = 0; i < 8; i++) {
      await tester.fling(find.byType(PageView).first, const Offset(-300, 0), 1000);
      await settle(tester);
    }
    expect(repo.ranges, inInclusiveRange(1, 3), reason: '8 lần vuốt tới');
    noNetworkClaim();
    await close(tester);
  });

  testWidgets('đang bật đồng bộ mà lượt tải đầu chưa xong: ngày trống nói cần mạng', (tester) async {
    await boot(tester, CalendarDayPage(initialDay: DateTime(2029, 3, 5)), overrides: [firstPullPendingProvider.overrideWithValue(true)]);
    expect(find.text(l.calDayNotLoaded), findsOneWidget);
    await close(tester);
  });

  testWidgets('xem tháng 7 rồi nhảy về tháng 3: tháng nằm giữa hai khoảng đã nạp vẫn được nạp', (tester) async {
    await boot(tester, CalendarPage(initialDay: DateTime(2027, 7, 10)), seed: () => db.events.upsert(_timed('giua', 'Họp tháng ba', DateTime(2027, 3, 10))));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: InheritedGoRouter(goRouter: router, child: Scaffold(body: CalendarPage(key: UniqueKey(), initialDay: DateTime(2027, 3, 10))))),
    ));
    await settle(tester);
    expect(find.textContaining('Họp tháng ba'), findsWidgets);
    await close(tester);
  });

  testWidgets('ghi chú của sự kiện ở xa không bị báo là sự kiện đã xóa; xóa thật thì vẫn báo', (tester) async {
    await boot(tester, const SizedBox(), seed: () async {
      await db.eventNotes.upsert(EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n-lien-ket'));
      await db.eventNotes.upsert(EventNoteLink(eventId: 'da-xoa', occurrenceStartUtc: null, noteId: 'n-mat'));
      await db.events.upsert(_timed('rieng', 'Họp có tờ riêng', DateTime(2028, 5, 4)).copyWith(noteId: 'n-rieng'));
    });
    final seen = <EventNoteLinkState>{};
    final subs = [
      c.listen(eventNoteLinkStateProvider('n-lien-ket'), (_, s) => seen.add(s), fireImmediately: true),
      c.listen(eventNoteLinkStateProvider('n-mat'), (_, _) {}, fireImmediately: true),
      c.listen(eventNoteSourceProvider('n-lien-ket'), (_, _) {}, fireImmediately: true),
      c.listen(eventNoteSourceProvider('n-rieng'), (_, _) {}, fireImmediately: true),
    ];
    await settle(tester);
    expect(seen, isNot(contains(EventNoteLinkState.deleted)), reason: 'không nháy thẻ "sự kiện đã xóa"');
    expect(c.read(eventNoteLinkStateProvider('n-lien-ket')), EventNoteLinkState.linked);
    expect(c.read(eventNoteSourceProvider('n-lien-ket'))?.event.id, 'e1');
    expect(c.read(eventNoteSourceProvider('n-rieng'))?.event.id, 'rieng');
    expect(c.read(eventNoteLinkStateProvider('n-mat')), EventNoteLinkState.deleted);
    for (final s in subs) {
      s.close();
    }
    await close(tester);
  });

  testWidgets('tìm ghi chú họp thấy cuộc họp trong 180 ngày trước, không chỉ hai tháng', (tester) async {
    await boot(tester, const SizedBox(), seed: () => db.events.upsert(_timed('hop-cu', 'Họp cũ', DateTime(2026, 8, 5)).copyWith(noteId: 'n-cu')));
    final sub = c.listen(meetingNoteEntriesProvider, (_, _) {}, fireImmediately: true);
    await settle(tester);
    expect([for (final e in c.read(meetingNoteEntriesProvider).requireValue) e.event.id], ['hop-cu']);
    sub.close();
    await close(tester);
  });

  testWidgets('dòng thời gian của chuỗi bắt đầu ở xa mở được', (tester) async {
    await boot(tester, SeriesTimelineView(eventId: 'chuoi', onOpenNote: (_) {}), seed: () => db.events.upsert(CalendarEvent.timed(id: 'chuoi', title: 'Chuỗi năm sau nữa', startUtc: DateTime.utc(2028, 5, 1, 2), endUtc: DateTime.utc(2028, 5, 1, 3), tz: _tz, rrule: 'FREQ=WEEKLY;COUNT=3', revision: 1)));
    expect(find.text('Chuỗi năm sau nữa'), findsOneWidget);
    await close(tester);
  });
}

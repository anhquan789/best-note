import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/note_views_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/features/calendar/calendar_list_page.dart';
import 'package:best_note/features/calendar/meeting_tasks_page.dart';
import 'package:best_note/features/notes/smart_folder_result_page.dart';
import 'package:best_note/features/notes/widgets/note_row.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../support/meeting_page_fixtures.dart';
import '../support/perf_stats.dart';
import '../support/test_fonts.dart';

/// WP-19 (Q58): các danh sách dài còn lại phải dựng lười. Mỗi màn có một bài đo với 5.000 mục: số dòng dựng ra và thời gian mở
/// (đồng hồ thật). Ngưỡng cùng cỡ với `perf_budget_test.dart` (số dòng dựng < 40, mở < 3 giây); số đo thật nằm trong mô tả PR.
const _n = 5000;
const _maxRows = 40;
const _openBudget = Duration(seconds: 3);

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

List<NoteItem> _notes() => [
  for (var i = 0; i < _n; i++)
    NoteItem(
      id: 'n$i',
      title: 'Ghi chú $i',
      preview: 'Nội dung xem trước của ghi chú số $i',
      time: const NoteTime(NoteTimeKind.clock, text: '09:00'),
      pinned: false,
      folderId: '',
      tagIds: const [],
      by: const NoteUser('Linh Trần', 'LT', 1),
      collab: 0,
      colorIndex: i % 8,
    ),
];

class _BigNotes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: _notes());
}

class _BigTrash implements TrashRepository {
  @override
  Future<List<TrashedNote>> load() async => [
    for (var i = 0; i < _n; i++)
      TrashedNote(
        id: 't$i',
        title: 'Đã xóa $i',
        preview: 'Xem trước đã xóa $i',
        deletedBy: 'Linh Trần',
        trashedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
  ];
  @override
  Future<void> restore(String id) async {}
  @override
  Future<void> undoRestore(String id) async {}
  @override
  Future<void> purge(String id) async {}
}

class _BigCalendar implements CalendarRepository {
  @override
  Future<CalendarData> load(DateTime around) async {
    final base = DateTime.now().toUtc();
    final day0 = DateTime.utc(base.year, base.month, base.day);
    return CalendarData(
      from: day0.subtract(const Duration(days: 30)),
      to: day0.add(const Duration(days: 200)),
      // 5.000 sự kiện trải trên 150 ngày tới (~33 sự kiện mỗi ngày).
      events: [
        for (var i = 0; i < _n; i++)
          CalendarEvent.timed(
            id: 'e$i',
            title: 'Sự kiện $i',
            startUtc: day0.add(Duration(days: i % 150, hours: 1 + i % 10)),
            endUtc: day0.add(Duration(days: i % 150, hours: 2 + i % 10)),
            tz: 'UTC',
          ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// Mở [page] ba lần (mỗi lần dựng lại từ đầu) và trả số đo NHANH NHẤT (Q337); màn của lần cuối còn đó cho các phép kiểm sau.
Future<({int elapsedMilliseconds, Duration elapsed})> _open(
  WidgetTester tester,
  Widget page,
  List<Override> overrides,
) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final best = await fastestOf(3, () async {
    await tester.pumpWidget(const SizedBox.shrink());
    final sw = Stopwatch()..start();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [currentRoleProvider.overrideWith(_Role.new), ...overrides],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          home: Scaffold(body: page),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    sw.stop();
    return sw.elapsed;
  });
  return (elapsedMilliseconds: best.inMilliseconds, elapsed: best);
}

/// Cuộn dọc chính của trang (CustomScrollView), không lẫn với hàng chip cuộn ngang.
final _mainScrollable = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

int _built(String type) => find
    .byWidgetPredicate((w) => w.runtimeType.toString() == type)
    .evaluate()
    .length;

void main() {
  setUpAll(loadTestFonts);

  testWidgets(
    'Tìm kiếm: 5.000 kết quả chỉ dựng các dòng gần màn hình, mở trong ngân sách, cuộn tới cuối được',
    (tester) async {
      final sw = await _open(tester, const SearchPage(), [
        notesRepositoryProvider.overrideWithValue(_BigNotes()),
      ]);
      // Q119: chưa gõ thì màn không dựng danh sách; gõ một từ khóa khớp cả 5.000 ghi chú rồi mới đo số dòng dựng.
      await tester.enterText(find.byType(TextField), 'Ghi chú');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final rows = _built('_HitRow');
      // ignore: avoid_print
      print(
        'PERF search-5000-open ${sw.elapsedMilliseconds}ms, dòng dựng: $rows',
      );
      expect(rows, greaterThan(0));
      expect(rows, lessThan(_maxRows), reason: 'dựng $rows dòng kết quả');
      expect(
        sw.elapsed,
        lessThan(_openBudget),
        reason: 'mở mất ${sw.elapsedMilliseconds}ms',
      );
      await tester.scrollUntilVisible(
        find.text('Ghi chú 4999', findRichText: true),
        20000,
        maxScrolls: 300,
        scrollable: _mainScrollable,
      );
      expect(find.text('Ghi chú 4999', findRichText: true), findsOneWidget);
      expect(_built('_HitRow'), lessThan(_maxRows));
    },
  );

  testWidgets(
    'Thùng rác: 5.000 ghi chú chỉ dựng các thẻ gần màn hình, mở trong ngân sách, cuộn tới cuối được',
    (tester) async {
      final sw = await _open(tester, const TrashPage(), [
        trashRepositoryProvider.overrideWithValue(_BigTrash()),
      ]);
      final cards = _built('_TrashCard');
      // ignore: avoid_print
      print(
        'PERF trash-5000-open ${sw.elapsedMilliseconds}ms, thẻ dựng: $cards',
      );
      expect(cards, greaterThan(0));
      expect(cards, lessThan(_maxRows), reason: 'dựng $cards thẻ');
      expect(
        sw.elapsed,
        lessThan(_openBudget),
        reason: 'mở mất ${sw.elapsedMilliseconds}ms',
      );
      await tester.scrollUntilVisible(
        find.text('Đã xóa 4999'),
        20000,
        maxScrolls: 400,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Đã xóa 4999'), findsOneWidget);
      expect(_built('_TrashCard'), lessThan(_maxRows));
    },
  );

  testWidgets(
    'Thư mục thông minh (ghi chú theo luật thẻ/thư mục): 5.000 kết quả chỉ dựng các dòng gần màn hình',
    (tester) async {
      final sw = await _open(
        tester,
        const SmartFolderResultPage(folderId: 'sf-todo'),
        [
          smartFolderNotesProvider('sf-todo')
              .overrideWith((ref) async => _notes()),
        ],
      );
      final rows = find.byType(NoteRow).evaluate().length;
      // ignore: avoid_print
      print(
        'PERF smart-folder-5000-open ${sw.elapsedMilliseconds}ms, NoteRow dựng: $rows',
      );
      expect(rows, greaterThan(0));
      expect(rows, lessThan(_maxRows), reason: 'dựng $rows dòng');
      expect(
        sw.elapsed,
        lessThan(_openBudget),
        reason: 'mở mất ${sw.elapsedMilliseconds}ms',
      );
      await tester.scrollUntilVisible(
        find.text('Ghi chú 4999'),
        20000,
        maxScrolls: 300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Ghi chú 4999'), findsOneWidget);
      expect(find.byType(NoteRow).evaluate().length, lessThan(_maxRows));
    },
  );

  testWidgets(
    'Lịch dạng danh sách (agenda, đã lười từ trước): 5.000 sự kiện trên 150 ngày chỉ dựng phần gần màn hình',
    (tester) async {
      final sw = await _open(tester, const CalendarListPage(), [
        calendarRepositoryProvider.overrideWithValue(_BigCalendar()),
      ]);
      final texts = find.byType(Text).evaluate().length;
      // ignore: avoid_print
      print(
        'PERF agenda-5000-open ${sw.elapsedMilliseconds}ms, Text dựng: $texts',
      );
      expect(texts, greaterThan(0));
      expect(texts, lessThan(400), reason: '5.000 sự kiện mà dựng $texts chữ');
      expect(
        sw.elapsed,
        lessThan(_openBudget),
        reason: 'mở mất ${sw.elapsedMilliseconds}ms',
      );
    },
  );

  testWidgets(
    'Việc từ cuộc họp: 5.000 việc trong một cuộc họp chỉ dựng các dòng gần màn hình, mở trong ngân sách, cuộn tới được',
    (tester) async {
      final tasks = [
        for (var i = 0; i < _n; i++)
          DayTask.dated(
            id: 'p$i',
            title: 'Việc $i',
            dueDate: DateTime.utc(2026, 12, 5 + i % 20),
            noteId: 'n1',
            assigneeId: 'u1',
          ),
      ];
      final took = await fastestOf(3, () async {
        await tester.pumpWidget(const SizedBox.shrink());
        final sw = Stopwatch()..start();
        await pumpMeetingPage(
          tester,
          path: '/calendar/meetings/tasks',
          page: const MeetingTasksPage(),
          tasks: tasks,
        );
        sw.stop();
        return sw.elapsed;
      });
      int built() => find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('mt-task-'),
          )
          .evaluate()
          .length;
      // ignore: avoid_print
      print(
        'PERF meeting-tasks-5000-open ${took.inMilliseconds}ms, dòng việc dựng: ${built()}',
      );
      expect(built(), greaterThan(0));
      expect(built(), lessThan(_maxRows), reason: 'dựng ${built()} dòng việc');
      expect(
        took,
        lessThan(_openBudget),
        reason: 'mở mất ${took.inMilliseconds}ms',
      );
      // Bước cuộn nhỏ hơn chiều cao màn hình để không nhảy qua dòng cần tìm (mục 4999 không nằm cuối danh sách).
      await tester.scrollUntilVisible(
        find.text('Việc 4999'),
        800,
        maxScrolls: 600,
        scrollable: _mainScrollable,
      );
      expect(find.text('Việc 4999'), findsOneWidget);
      expect(built(), lessThan(_maxRows));
      await unmountMeeting(tester);
    },
  );
}

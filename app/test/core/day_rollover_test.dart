import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/today.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/day_watcher.dart';
import 'package:best_note/bootstrap.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/calendar/meeting_tasks_page.dart';
import 'package:best_note/features/comments/comments_list_page.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';
import '../support/meeting_page_fixtures.dart';
import '../support/test_fonts.dart';

/// Q248: app để mở qua nửa đêm (hoặc mở lại từ nền) thì nhãn theo ngày phải đổi.
/// Nửa đêm giờ Việt Nam (múi giờ người xem mặc định) là 17:00 UTC.
final _before = DateTime.utc(2026, 12, 5, 16, 59, 30);
final _after = DateTime.utc(2026, 12, 5, 17, 0, 30);
final _sameDay = DateTime.utc(2026, 12, 5, 5);

enum _Trigger { tick, resume }

Future<void> _fire(WidgetTester tester, _Trigger trigger) async {
  if (trigger == _Trigger.tick) {
    await tester.pump(const Duration(minutes: 1));
  } else {
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _screen(WidgetTester tester, Widget page, List<Object> overrides) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [...overrides.cast()],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: DayWatcher(child: Scaffold(body: page))),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  for (final trigger in _Trigger.values) {
    testWidgets('danh sách ghi chú: "08:00" thành "Hôm qua" (${trigger.name})', (tester) async {
      var clock = _before;
      final db = memoryDb();
      await db.notes.insert(note('n1', updatedAt: DateTime.utc(2026, 12, 5, 1)));
      await _screen(tester, const NotesPage(), [
        clockProvider.overrideWithValue(() => clock),
        notesRepositoryProvider.overrideWithValue(DriftNotesRepository(db)),
      ]);
      expect(find.text('08:00'), findsOneWidget);
      clock = _after;
      await _fire(tester, trigger);
      expect(find.text('08:00'), findsNothing);
      expect(find.text('Hôm qua'), findsOneWidget);
      await unmountMeeting(tester);
    });

    testWidgets('danh sách bình luận tự đổi nhãn (${trigger.name})', (tester) async {
      var clock = _before;
      final at = DateTime.utc(2026, 12, 5, 1);
      final repo = FakeCommentsRepository(seed: [CommentThread(id: 't1', noteId: 'n1', blockId: 'a', quote: 'trích', createdAt: at, comments: [Comment(id: 'c1', authorId: 'u2', body: 'Chào', createdAt: at)])]);
      await _screen(tester, const CommentsListPage(noteId: 'n1'), [
        clockProvider.overrideWithValue(() => clock),
        commentsRepositoryProvider.overrideWithValue(repo),
      ]);
      expect(find.textContaining('08:00'), findsWidgets);
      clock = _after;
      await _fire(tester, trigger);
      expect(find.textContaining('08:00'), findsNothing);
      expect(find.textContaining('Hôm qua'), findsWidgets);
      await unmountMeeting(tester);
    });

    testWidgets('việc từ họp nhóm theo hạn tự đổi: việc hôm nay thành quá hạn (${trigger.name})', (tester) async {
      var clock = DateTime(2026, 12, 4, 23, 59, 30);
      await pumpMeetingPage(tester, path: '/calendar/meetings/tasks', page: const DayWatcher(child: MeetingTasksPage()), clock: () => clock);
      await tapMeetingKey(tester, 'mt-by-due');
      expect(find.byKey(const ValueKey('mt-g-week')), findsOneWidget);
      clock = DateTime(2026, 12, 5, 0, 0, 30);
      await _fire(tester, trigger);
      expect(find.byKey(const ValueKey('mt-g-week')), findsNothing, reason: 'việc hạn 5/12 thành "Hôm nay"');
      expect(find.text('Quá hạn 3 ngày'), findsOneWidget);
      await unmountMeeting(tester);
    });
  }

  testWidgets('app thật gắn DayWatcher ở gốc', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BestNoteApp()));
    expect(find.byType(DayWatcher), findsOneWidget);
    await unmountMeeting(tester);
  });

  testWidgets('cùng ngày thì không dựng lại mỗi phút', (tester) async {
    var clock = _sameDay;
    final db = memoryDb();
    await db.notes.insert(note('n1', updatedAt: DateTime.utc(2026, 12, 5, 1)));
    final repo = _CountingNotes(db);
    await _screen(tester, const NotesPage(), [clockProvider.overrideWithValue(() => clock), notesRepositoryProvider.overrideWithValue(repo)]);
    final container = ProviderScope.containerOf(tester.element(find.byType(NotesPage)));
    var changes = 0;
    container.listen(dayProvider, (_, _) => changes++);
    final first = repo.loads;
    expect(first, greaterThan(0));
    clock = _sameDay.add(const Duration(minutes: 1));
    await _fire(tester, _Trigger.tick);
    expect(changes, 0, reason: 'cùng ngày thì không báo đổi');
    expect(find.text('08:00'), findsOneWidget);
    clock = _after;
    await _fire(tester, _Trigger.tick);
    expect(changes, 1);
    expect(find.text('Hôm qua'), findsOneWidget);
    expect(repo.loads, first, reason: 'đổi nhãn không được tải lại danh sách');
    await unmountMeeting(tester);
  });
}

class _CountingNotes extends DriftNotesRepository {
  _CountingNotes(super.db);
  var loads = 0;
  @override
  Future<NotesSnapshot> loadNotes() {
    loads++;
    return super.loadNotes();
  }
}

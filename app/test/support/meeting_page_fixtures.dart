import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Dữ liệu và hạ tầng dùng chung cho test màn Tìm trong ghi chú họp (SCR-MEET-FIND) và Việc từ cuộc họp (SCR-MEET-TODO).
/// "Bây giờ" = thứ Sáu 04/12/2026 10:00 giờ Việt Nam.
final meetingNow = DateTime(2026, 12, 4, 10);

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Cal implements CalendarRepository {
  _Cal(this.events, {this.broken = false});
  final List<CalendarEvent> events;
  final bool broken;
  @override
  Future<CalendarData> load(DateTime around) async {
    if (broken) throw const CalendarException('Chưa tải được lịch');
    return CalendarData(events: events, from: DateTime(2026, 1, 1), to: DateTime(2027, 6, 30));
  }

  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async => d;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) async => e;
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}

class _Tasks implements TasksRepository {
  _Tasks(this.tasks, {this.broken = false});
  final List<DayTask> tasks;
  final bool broken;
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async {
    if (broken) throw const TaskException('Chưa tải được việc');
    return TasksData(tasks: tasks, from: from, to: to);
  }

  @override
  Future<DayTask> create(DayTask task) async => task;
  @override
  Future<DayTask> update(DayTask task) async => task.copyWith(revision: task.revision + 1);
}

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => const NotesSnapshot(notes: [
        NoteItem(id: 'n1', title: 'Họp ngân sách quý 1', preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: ['t1'], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
        NoteItem(id: 'n2', title: 'Review bản beta', preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: ['t3'], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
        NoteItem(id: 'n3', title: '顧客インタビューまとめ', preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: ['t3', 't2'], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
      ]);
}

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> load(String id) async => switch (id) {
        'n1' => const NoteDocument(id: 'n1', title: 'Họp ngân sách quý 1', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Chốt ngân sách marketing 120 triệu. Kuma gửi báo giá.')]),
        'n2' => const NoteDocument(id: 'n2', title: 'Review bản beta', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Danh sách lỗi cần sửa trước 15/12. Phân công Lan.')]),
        'n3' => const NoteDocument(id: 'n3', title: '顧客インタビューまとめ', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: '田中さん：オフラインでも使えることが最重要。')]),
        _ => throw const DocumentException('không có'),
      };
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

CalendarEvent _timed(String id, DateTime startUtc, {String? rrule, String title = 'Họp', List<String> people = const [], String noteId = '', int color = 0}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: rrule, attendees: people, noteId: noteId, colorIndex: color);

/// Ba cuộc họp có ghi chú: `budget` (họp lặp thứ Tư, buổi 02/12 có ghi chú n1; u1, u2; thẻ kế-hoạch), `beta` (25/11, n2; u1, u3; thẻ ưu-tiên),
/// `jp` (01/11, n3; u2; thẻ ưu-tiên, khách-hàng) và một cuộc họp không có ghi chú.
List<CalendarEvent> sampleMeetings() => [
      _timed('budget', DateTime.utc(2026, 11, 18, 2), rrule: 'FREQ=WEEKLY;BYDAY=WE', title: 'Họp ngân sách', people: ['u1', 'u2']),
      _timed('beta', DateTime.utc(2026, 11, 25, 7), title: 'Review bản beta', people: ['u1', 'u3'], noteId: 'n2', color: 1),
      _timed('jp', DateTime.utc(2026, 11, 1, 2), title: 'Phỏng vấn khách Nhật', people: ['u2'], noteId: 'n3', color: 2),
      _timed('khong-ghi', DateTime.utc(2026, 12, 3, 2), title: 'Gặp Kuma'),
    ];

/// Việc: t1 báo giá (n1, mai, u1), t2 chốt ngân sách (n1, quá hạn 2 ngày, u2), t3 sửa lỗi (n2, hôm nay, u1), t4 gửi biên bản (n2, 10/12, u3, đã xong), t5 việc tự do.
List<DayTask> sampleTasks() => [
      DayTask.dated(id: 't1', title: 'Gửi báo giá', dueDate: DateTime.utc(2026, 12, 5), noteId: 'n1', assigneeId: 'u1'),
      DayTask.dated(id: 't2', title: 'Chốt ngân sách', dueDate: DateTime.utc(2026, 12, 2), noteId: 'n1', assigneeId: 'u2'),
      DayTask.dated(id: 't3', title: 'Sửa lỗi đăng nhập', dueDate: DateTime.utc(2026, 12, 4), noteId: 'n2', assigneeId: 'u1'),
      DayTask.dated(id: 't4', title: 'Gửi biên bản', dueDate: DateTime.utc(2026, 12, 10), noteId: 'n2', assigneeId: 'u3', done: true),
      DayTask.dated(id: 't5', title: 'Việc tự do', dueDate: DateTime.utc(2026, 12, 4)),
    ];

late GoRouter meetingRouter;

/// Dựng [page] tại [path] với dữ liệu mẫu; `/notes/edit/:id` là trang giả hiện chữ NOTE kèm mã ghi chú.
Future<void> pumpMeetingPage(
  WidgetTester tester, {
  required String path,
  required Widget page,
  List<CalendarEvent>? events,
  List<DayTask>? tasks,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool brokenCalendar = false,
  bool brokenTasks = false,
  bool dark = false,
  double scale = 1,
  List<GoRoute> extraRoutes = const [],
  DateTime Function()? clock,
}) async {
  final links = FakeEventNotesRepository();
  await links.link(EventNoteLink(eventId: 'budget', occurrenceStartUtc: DateTime.utc(2026, 12, 2, 2), noteId: 'n1'));
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  meetingRouter = GoRouter(initialLocation: path, routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('GỐC'))),
    GoRoute(path: path, builder: (_, _) => Scaffold(body: page)),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}'))),
    ...extraRoutes,
  ]);
  addTearDown(meetingRouter.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(_Cal(events ?? sampleMeetings(), broken: brokenCalendar)),
      eventNotesRepositoryProvider.overrideWithValue(links),
      tasksRepositoryProvider.overrideWithValue(_Tasks(tasks ?? sampleTasks(), broken: brokenTasks)),
      notesRepositoryProvider.overrideWithValue(_Notes()),
      noteDocumentsRepositoryProvider.overrideWithValue(_Docs()),
      clockProvider.overrideWithValue(clock ?? () => meetingNow),
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: meetingRouter,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmountMeeting(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> tapMeetingKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

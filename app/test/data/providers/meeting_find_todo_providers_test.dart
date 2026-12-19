import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/state/app_state.dart';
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
import 'package:best_note/data/providers/meeting_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Cal implements CalendarRepository {
  _Cal(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 1, 1), to: DateTime(2027, 6, 30));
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
  _Tasks(this.tasks);
  final List<DayTask> tasks;
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async => TasksData(tasks: tasks, from: from, to: to);
  @override
  Future<DayTask> create(DayTask task) async => task;
  @override
  Future<DayTask> update(DayTask task) async => task;
}

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => const NotesSnapshot(notes: [
        NoteItem(id: 'n1', title: 'Họp ngân sách', preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: ['t-fin'], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
        NoteItem(id: 'n2', title: 'Review', preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: [], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
      ]);
}

class _Docs implements NoteDocumentsRepository {
  final loads = <String>[];
  @override
  Future<NoteDocument> load(String id) async {
    loads.add(id);
    return switch (id) {
      'n1' => const NoteDocument(id: 'n1', title: 'Họp ngân sách quý 1', revision: 1, blocks: [
          DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Chốt ngân sách 120 triệu'),
          DocBlock(id: 'b', kind: DocBlockKind.table, cells: [
            ['Hạng mục', 'Giá'],
            ['In ấn', '45.000'],
          ]),
        ]),
      'n2' => const NoteDocument(id: 'n2', title: 'Review beta', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.task, text: 'Sửa lỗi đăng nhập')]),
      _ => throw const DocumentException('không có'),
    };
  }

  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

final nowLocal = DateTime(2026, 12, 4, 10);

CalendarEvent timed(String id, DateTime startUtc, {String? rrule, String noteId = '', String title = 'Họp', List<String> people = const []}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: rrule, noteId: noteId, attendees: people);

Future<(ProviderContainer, _Docs)> open({required List<CalendarEvent> events, FakeEventNotesRepository? links, List<DayTask> tasks = const []}) async {
  final docs = _Docs();
  final c = ProviderContainer(overrides: [
    calendarRepositoryProvider.overrideWithValue(_Cal(events)),
    eventNotesRepositoryProvider.overrideWithValue(links ?? FakeEventNotesRepository()),
    tasksRepositoryProvider.overrideWithValue(_Tasks(tasks)),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    noteDocumentsRepositoryProvider.overrideWithValue(docs),
    clockProvider.overrideWithValue(() => nowLocal),
  ]);
  addTearDown(c.dispose);
  c.listen(calendarProvider, (_, _) {});
  c.listen(eventNotesProvider, (_, _) {});
  await c.read(calendarProvider.future);
  await c.read(eventNotesProvider.future);
  await c.read(tasksProvider.future);
  await c.read(notesProvider.future);
  return (c, docs);
}

/// SCR-MEET-FIND và SCR-MEET-TODO: provider ghi chú họp, nguồn và việc từ họp.
void main() {
  final budget = timed('budget', DateTime.utc(2026, 12, 2, 2), noteId: 'n1', title: 'Họp ngân sách', people: ['u1', 'u2']);
  final weekly = timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO', title: 'Review tuần');

  Future<FakeEventNotesRepository> weeklyLinks() async {
    final l = FakeEventNotesRepository();
    await l.link(EventNoteLink(eventId: 'w', occurrenceStartUtc: DateTime.utc(2026, 11, 30, 2), noteId: 'n2'));
    await l.link(EventNoteLink(eventId: 'w', occurrenceStartUtc: DateTime.utc(2026, 11, 23, 2), noteId: 'n2'));
    return l;
  }

  group('meetingNotesProvider', () {
    test('chỉ cuộc họp có ghi chú; nội dung chữ thuần (cả ô bảng), thẻ từ danh sách ghi chú, người dự, cờ họp lặp', () async {
      final (c, _) = await open(events: [budget, timed('khong-ghi', DateTime.utc(2026, 12, 3, 2))]);
      final notes = await c.read(meetingNotesProvider.future);
      expect(notes.map((n) => n.entry.event.id), ['budget']);
      final n = notes.single;
      expect(n.title, 'Họp ngân sách quý 1');
      expect(n.body, contains('Chốt ngân sách 120 triệu'));
      expect(n.body, contains('45.000'), reason: 'chữ trong bảng cũng tìm được');
      expect(n.tagIds, ['t-fin']);
      expect(n.attendeeIds, ['u1', 'u2']);
      expect(n.recurring, isFalse);
    });

    test('sự kiện lặp: mỗi buổi có ghi chú là một mục, đánh dấu họp lặp; ghi chú dùng chung chỉ tải một lần', () async {
      final (c, docs) = await open(events: [weekly], links: await weeklyLinks());
      final notes = await c.read(meetingNotesProvider.future);
      expect(notes.length, 2);
      expect(notes.every((n) => n.recurring), isTrue);
      expect(docs.loads.where((x) => x == 'n2').length, 1);
    });

    test('ghi chú không đọc được thì bỏ qua, không làm hỏng cả danh sách', () async {
      final (c, _) = await open(events: [budget, timed('x', DateTime.utc(2026, 12, 1, 2), noteId: 'n-hong')]);
      expect((await c.read(meetingNotesProvider.future)).map((n) => n.entry.event.id), ['budget']);
    });

    test('chỉ trong phạm vi 180 ngày trước / 30 ngày sau', () async {
      final (c, _) = await open(events: [timed('cu', DateTime.utc(2026, 5, 1, 2), noteId: 'n1'), timed('xa', DateTime.utc(2027, 2, 1, 2), noteId: 'n1'), budget]);
      expect((await c.read(meetingNotesProvider.future)).map((n) => n.entry.event.id), ['budget']);
    });
  });

  group('meetingTasksProvider', () {
    DayTask task(String id, String note, int day, {bool done = false, String who = 'u1'}) => DayTask.dated(id: id, title: 'Việc $id', dueDate: DateTime.utc(2026, 12, day), noteId: note, assigneeId: who, done: done);

    test('việc của ghi chú họp kèm nguồn; việc tự do và việc của ghi chú không phải họp bị bỏ', () async {
      final (c, _) = await open(events: [budget], tasks: [task('a', 'n1', 5), task('b', '', 5), task('c', 'n-khac', 5)]);
      final r = c.read(meetingTasksProvider).requireValue;
      expect(r.map((t) => t.task.id), ['a']);
      expect((r.single.source.title, r.single.source.eventId, r.single.dueDays), ('Họp ngân sách', 'budget', 1));
    });

    test('ghi chú dùng chung nhiều buổi: nguồn là buổi MỚI nhất', () async {
      final (c, _) = await open(events: [weekly], links: await weeklyLinks(), tasks: [task('a', 'n2', 5)]);
      final s = c.read(meetingTasksProvider).requireValue.single.source;
      expect(s.day, DateTime(2026, 11, 30));
    });

    test('đang tải khi dữ liệu lịch chưa có', () {
      final c = ProviderContainer(overrides: [
        calendarRepositoryProvider.overrideWithValue(_Cal(const [])),
        eventNotesRepositoryProvider.overrideWithValue(FakeEventNotesRepository()),
        tasksRepositoryProvider.overrideWithValue(_Tasks(const [])),
        clockProvider.overrideWithValue(() => nowLocal),
      ]);
      addTearDown(c.dispose);
      c.listen(meetingTasksProvider, (_, _) {});
      expect(c.read(meetingTasksProvider).isLoading, isTrue);
    });
  });
}

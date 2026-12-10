import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_marks.dart';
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
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Cal implements CalendarRepository {
  _Cal(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 9, 1), to: DateTime(2027, 1, 31));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async => d;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) async {
    final i = events.indexWhere((x) => x.id == e.id);
    final saved = e.copyWith(revision: e.revision + 1);
    if (i >= 0) events[i] = saved;
    return saved;
  }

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
        NoteItem(id: 'n1', title: 'Họp tuần 30/11', preview: 'Chốt phạm vi beta', time: const NoteTime(NoteTimeKind.weekday, weekday: DateTime.monday), pinned: false, folderId: '', tagIds: [], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
      ]);
}

class _Docs implements NoteDocumentsRepository {
  final created = <NoteDocument>[];
  final discarded = <String>[];
  @override
  Future<NoteDocument> create(NoteDocument d) async {
    final saved = d.copyWith(revision: 1);
    created.add(saved);
    return saved;
  }

  @override
  Future<void> discard(String id) async => discarded.add(id);
  @override
  Future<NoteDocument> load(String id) async => throw const DocumentException('khong co');
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

class _BrokenLinks extends FakeEventNotesRepository {
  @override
  Future<void> link(EventNoteLink link) async => throw StateError('mất mạng');
}

// "Bây giờ" = thứ Sáu 04/12/2026 10:00 giờ Việt Nam.
final nowLocal = DateTime(2026, 12, 4, 10);

CalendarEvent timed(String id, DateTime startUtc, {String? rrule, String noteId = '', String title = 'Họp tuần'}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: rrule, noteId: noteId);

Future<(ProviderContainer, _Docs)> open({List<CalendarEvent>? events, WorkspaceRole role = WorkspaceRole.owner, FakeEventNotesRepository? links, List<DayTask>? tasks}) async {
  final docs = _Docs();
  final c = ProviderContainer(overrides: [
    calendarRepositoryProvider.overrideWithValue(_Cal(events ?? [])),
    eventNotesRepositoryProvider.overrideWithValue(links ?? FakeEventNotesRepository()),
    tasksRepositoryProvider.overrideWithValue(_Tasks(tasks ?? [])),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    noteDocumentsRepositoryProvider.overrideWithValue(docs),
    clockProvider.overrideWithValue(() => nowLocal),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  c.listen(meetingEntriesProvider, (_, _) {});
  c.listen(eventNotesProvider, (_, _) {});
  c.listen(calendarProvider, (_, _) {});
  await c.read(calendarProvider.future);
  await c.read(eventNotesProvider.future);
  await c.read(tasksProvider.future);
  await c.read(notesProvider.future);
  return (c, docs);
}

List<MeetingEntry> entries(ProviderContainer c) => c.read(meetingEntriesProvider).requireValue;

void main() {
  final weekly = timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO');

  test('gộp lịch, liên kết, việc mở và trích đoạn ghi chú; chỉ ±14 ngày quanh hôm nay', () async {
    final links = FakeEventNotesRepository();
    await links.link(EventNoteLink(eventId: 'w', occurrenceStartUtc: DateTime.utc(2026, 11, 30, 2), noteId: 'n1'));
    final (c, _) = await open(
      events: [weekly, timed('xa', DateTime.utc(2026, 11, 19, 2)), timed('sat', DateTime.utc(2026, 11, 20, 2))],
      links: links,
      tasks: [DayTask.dated(id: 't1', title: 'a', dueDate: DateTime.utc(2026, 12, 1), noteId: 'n1'), DayTask.dated(id: 't2', title: 'b', dueDate: DateTime.utc(2026, 12, 1), noteId: 'n1', done: true), DayTask.dated(id: 't3', title: 'c', dueDate: DateTime.utc(2026, 12, 1), noteId: 'n9')],
    );
    await c.read(tasksProvider.future);
    final r = entries(c);
    expect(r.map((e) => e.event.id).toSet(), {'w', 'sat'}, reason: '19/11 là 15 ngày trước: ngoài khoảng; 20/11 là 14 ngày trước: trong khoảng');
    final marked = r.firstWhere((e) => e.event.id == 'w' && e.day.day == 30);
    expect((marked.mark, marked.noteId, marked.openTasks, marked.preview), (MeetingMark.hasNote, 'n1', 1, 'Chốt phạm vi beta'));
    expect(r.firstWhere((e) => e.event.id == 'w' && e.day.day == 23).mark, MeetingMark.missed);
  });

  test('ghi nhanh một lần của sự kiện lặp: tạo ghi chú họp, gắn đúng lần, dấu chuyển thành hasNote', () async {
    final (c, docs) = await open(events: [weekly]);
    final e = entries(c).firstWhere((x) => x.day.day == 30);
    expect(e.mark, MeetingMark.missed);
    final id = await c.read(meetingQuickNoteProvider)(e, 'Chốt phạm vi beta\nGửi báo giá');
    expect(docs.created.single.id, id);
    expect(docs.created.single.title, 'Họp tuần · 30/11/2026');
    final texts = docs.created.single.blocks.map((b) => b.text).toList();
    expect(texts, contains('Chốt phạm vi beta\nGửi báo giá'));
    final after = entries(c).firstWhere((x) => x.day.day == 30);
    expect((after.mark, after.noteId), (MeetingMark.hasNote, id));
    expect(entries(c).firstWhere((x) => x.day.day == 23).mark, MeetingMark.missed, reason: 'lần khác không đổi');
  });

  test('ghi nhanh sự kiện không lặp: gắn qua noteId của sự kiện', () async {
    final (c, docs) = await open(events: [timed('a', DateTime.utc(2026, 12, 3, 2), title: 'Gặp Kuma')]);
    final id = await c.read(meetingQuickNoteProvider)(entries(c).single, 'Đã thống nhất giá');
    expect(docs.created.single.title, 'Gặp Kuma · 03/12/2026');
    expect(c.read(calendarProvider).requireValue.eventById('a')!.noteId, id);
    expect(entries(c).single.mark, MeetingMark.hasNote);
  });

  test('nội dung trống bị từ chối, không tạo gì', () async {
    final (c, docs) = await open(events: [weekly]);
    final e = entries(c).first;
    await expectLater(c.read(meetingQuickNoteProvider)(e, '  \n '), throwsA(isA<CalendarException>()));
    expect(docs.created, isEmpty);
  });

  for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    test('${role.name} không ghi nhanh được dù gọi trực tiếp', () async {
      final (c, docs) = await open(events: [weekly], role: role);
      await expectLater(c.read(meetingQuickNoteProvider)(entries(c).first, 'x'), throwsA(isA<CalendarException>()));
      expect(docs.created, isEmpty);
    });
  }

  test('gắn lỗi thì bỏ ghi chú vừa tạo (không mồ côi) và dấu không đổi', () async {
    final (c, docs) = await open(events: [weekly], links: _BrokenLinks());
    final e = entries(c).firstWhere((x) => x.day.day == 30);
    await expectLater(c.read(meetingQuickNoteProvider)(e, 'x'), throwsA(isA<CalendarException>()));
    expect(docs.discarded, [docs.created.single.id]);
    expect(entries(c).firstWhere((x) => x.day.day == 30).mark, MeetingMark.missed);
  });
}

import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_search.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/meeting_providers.dart';
import 'package:best_note/data/providers/note_link_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Locks extends NoteLockSettingsNotifier {
  _Locks(this.m);
  final Map<String, NoteLockSettings> m;
  @override
  Map<String, NoteLockSettings> build() => m;
}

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
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async => TasksData(tasks: const <DayTask>[], from: from, to: to);
  @override
  Future<DayTask> create(DayTask task) async => task;
  @override
  Future<DayTask> update(DayTask task) async => task;
}

NoteItem item(String id, {String preview = 'xem trước thật'}) => NoteItem(id: id, title: 'tiêu đề $id', preview: preview, time: NoteTime.none, pinned: true, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0);

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [item('n1'), item('n2')]);
}

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> load(String id) async => switch (id) {
        'n1' => const NoteDocument(id: 'n1', title: 'Họp bí mật', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'mật khẩu kho là Zebra42')]),
        'n2' => const NoteDocument(id: 'n2', title: 'Ghi chú nhắc', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'xem [[Họp bí mật]] nhé')]),
        _ => throw const DocumentException('không có'),
      };
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

final today = DateTime(2026, 12, 4);

Future<ProviderContainer> open(Map<String, NoteLockSettings> locks) async {
  final ev = CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 2, 2), endUtc: DateTime.utc(2026, 12, 2, 3), tz: 'Asia/Ho_Chi_Minh', noteId: 'n1');
  final c = ProviderContainer(overrides: [
    noteLockSettingsProvider.overrideWith(() => _Locks(locks)),
    calendarRepositoryProvider.overrideWithValue(_Cal([ev])),
    eventNotesRepositoryProvider.overrideWithValue(FakeEventNotesRepository()),
    tasksRepositoryProvider.overrideWithValue(_Tasks()),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    noteDocumentsRepositoryProvider.overrideWithValue(_Docs()),
    clockProvider.overrideWithValue(() => DateTime(2026, 12, 4, 10)),
  ]);
  addTearDown(c.dispose);
  c.listen(calendarProvider, (_, _) {});
  c.listen(eventNotesProvider, (_, _) {});
  await c.read(calendarProvider.future);
  await c.read(eventNotesProvider.future);
  await c.read(tasksProvider.future);
  await c.read(notesProvider.future);
  return c;
}

List<MeetingHit> search(List<MeetingNote> notes, String q) => findMeetingNotes(notes, query: q, today: today);

/// Ghi chú khóa không lộ nội dung qua tìm ghi chú họp, liên kết ngược và xem trước ở ghim.
void main() {
  const hidden = {'n1': NoteLockSettings(enabled: true, hidePreview: true)};
  const shown = {'n1': NoteLockSettings(enabled: true, hidePreview: false)};

  group('tìm trong ghi chú họp (SCR-MEET-FIND)', () {
    test('khóa + ẩn xem trước: từ trong thân không khớp, không có đoạn trích', () async {
      final notes = await (await open(hidden)).read(meetingNotesProvider.future);
      expect(search(notes, 'Zebra42'), isEmpty);
      expect(notes.single.body, isEmpty);
    });
    test('khóa + ẩn xem trước: tìm theo tiêu đề vẫn ra, không kèm đoạn trích', () async {
      final notes = await (await open(hidden)).read(meetingNotesProvider.future);
      final hits = search(notes, 'bí mật');
      expect(hits.length, 1);
      expect(hits.single.snippet, isEmpty);
    });
    test('không khóa: tìm thân như cũ', () async {
      final notes = await (await open(const {})).read(meetingNotesProvider.future);
      expect(search(notes, 'Zebra42').single.snippet, contains('Zebra42'));
    });
    test('khóa nhưng tắt "Ẩn xem trước": như cũ', () async {
      final notes = await (await open(shown)).read(meetingNotesProvider.future);
      expect(search(notes, 'Zebra42').single.snippet, contains('Zebra42'));
    });
  });

  group('liên kết ngược (SCR-NOTE-BACKLINK)', () {
    test('ghi chú khóa + ẩn xem trước nhắc tới ghi chú khác: không hiện đoạn trích của nó', () async {
      final c = await open({'n2': const NoteLockSettings(enabled: true, hidePreview: true)});
      final idx = await c.read(noteLinkIndexProvider.future);
      expect(idx.backlinksTo('n1'), isEmpty);
    });
    test('không khóa: vẫn có liên kết ngược', () async {
      final idx = await (await open(const {})).read(noteLinkIndexProvider.future);
      expect(idx.backlinksTo('n1').single.snippet, contains('Họp bí mật'));
    });
    test('khóa nhưng tắt "Ẩn xem trước": như cũ', () async {
      final idx = await (await open({'n2': const NoteLockSettings(enabled: true, hidePreview: false)})).read(noteLinkIndexProvider.future);
      expect(idx.backlinksTo('n1').length, 1);
    });
  });

  group('xem trước ở danh sách và ghim', () {
    test('khóa + ẩn xem trước: preview rỗng; tắt ẩn: giữ preview; không khóa: giữ', () async {
      Future<Map<String, String>> previews(Map<String, NoteLockSettings> l) async => {for (final n in (await (await open(l)).read(notesProvider.future)).notes) n.id: n.preview};
      expect((await previews(hidden))['n1'], '');
      expect((await previews(shown))['n1'], 'xem trước thật');
      expect((await previews(const {}))['n1'], 'xem trước thật');
      expect((await previews(hidden))['n2'], 'xem trước thật');
    });
  });
}

import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/versions_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/data/repositories/versions_repository.dart';
import 'package:best_note/features/editor/event_previous_page.dart';
import 'package:best_note/features/editor/meeting_mode_page.dart';
import 'package:best_note/features/editor/note_checkdue_page.dart';
import 'package:best_note/features/editor/note_to_event_page.dart';
import 'package:best_note/features/editor/note_version_restore_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q343: chế độ họp, khôi phục phiên bản, mang việc từ buổi trước, giao việc, tạo sự kiện từ ghi chú.
class _Docs implements NoteDocumentsRepository {
  _Docs(this.gate, this.docs);
  final Gate gate;
  final Map<String, NoteDocument> docs;
  @override
  Future<NoteDocument> load(String id) async => docs[id] ?? (throw const DocumentException('không có'));
  @override
  Future<NoteDocument> create(NoteDocument d) async => docs[d.id] = d;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    await gate.pass(() => const DocumentException('hỏng'));
    return docs[d.id] = d.copyWith(revision: d.revision + 1);
  }

  @override
  Future<void> discard(String id) async {}
}

class _Tasks extends FakeTasksRepository {
  _Tasks(this.gate) : super(empty: true);
  final Gate gate;
  @override
  Future<DayTask> create(DayTask task) async {
    await gate.pass(() => const TaskException('hỏng'));
    return super.create(task);
  }
}

class _Events extends FakeCalendarRepository {
  _Events(this.gate);
  final Gate gate;
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async {
    await gate.pass(() => const CalendarException('hỏng'));
    return super.createEvent(draft);
  }
}

class _Versions extends FakeVersionsRepository {
  _Versions(this.gate) : super(now: () => DateTime.utc(2026, 12, 4, 9), newId: () => 'new');
  final Gate gate;
  @override
  Future<DocVersion> restore(String noteId, String versionId, {required String actorId}) async {
    await gate.pass(() => const VersionException(VersionError.failed));
    return super.restore(noteId, versionId, actorId: actorId);
  }
}

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => const NotesSnapshot(notes: []);
}

DocBlock _task(String id, String text) => DocBlock(id: id, kind: DocBlockKind.task, text: text);
NoteDocument _doc(String id, List<DocBlock> blocks) => NoteDocument(id: id, title: 'Họp $id', revision: 1, blocks: blocks);
DateTime _fri(int n) => DateTime.utc(2026, 10, 2 + 7 * (n - 1), 2);

Future<void> _tapKey(WidgetTester t, String key) => press(t, find.byKey(Key(key)));

void main() {
  setUpAll(loadTestFonts);

  Future<FakeEventNotesRepository> series() async {
    final links = FakeEventNotesRepository();
    await links.link(EventNoteLink(eventId: 'e1', occurrenceStartUtc: _fri(3), noteId: 'n3'));
    await links.link(EventNoteLink(eventId: 'e1', occurrenceStartUtc: _fri(2), noteId: 'n2'));
    return links;
  }

  final cases = <({String name, Widget page, Future<List<Override>> Function(Gate) overrides, Future<void> Function(WidgetTester) act})>[
    (
      name: 'chế độ họp: thêm quyết định',
      page: const MeetingModePage(noteId: 'n1'),
      overrides: (g) async => [noteDocumentsRepositoryProvider.overrideWithValue(_Docs(g, {'n1': _doc('n1', [_task('a', 'x')])}))],
      act: (t) async {
        await _tapKey(t, 'meeting-decision');
        await t.enterText(find.descendant(of: find.byKey(const Key('meeting-decision-field')), matching: find.byType(TextField), matchRoot: true), 'Chốt ngày ra mắt');
        await t.pump();
        await _tapKey(t, 'meeting-decision-done');
      },
    ),
    (
      name: 'khôi phục phiên bản',
      page: const NoteVersionRestorePage(noteId: 'n1', versionId: 'n1-v1'),
      overrides: (g) async => [versionsRepositoryProvider.overrideWithValue(_Versions(g))],
      act: (t) async => _tapKey(t, 'rs-confirm'),
    ),
    (
      name: 'mang việc từ buổi trước',
      page: const EventNotePreviousPage(noteId: 'n3'),
      overrides: (g) async => [
            calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
            eventNotesRepositoryProvider.overrideWithValue(await series()),
            noteDocumentsRepositoryProvider.overrideWithValue(_Docs(g, {'n2': _doc('n2', [_task('a', 'Gửi báo giá')]), 'n3': _doc('n3', [_task('x', 'việc khác')])})),
            notesRepositoryProvider.overrideWithValue(_Notes()),
          ],
      act: (t) async => _tapKey(t, 'carry-over'),
    ),
    (
      name: 'giao việc từ ghi chú',
      page: const NoteCheckDuePage(noteId: 'n1'),
      overrides: (g) async => [
            noteDocumentsRepositoryProvider.overrideWithValue(_Docs(Gate(), {'n1': _doc('n1', [_task('c', 'Việc chưa có hạn')])})),
            tasksRepositoryProvider.overrideWithValue(_Tasks(g)),
          ],
      act: (t) async {
        await _tapKey(t, 'cd-row-c');
        await _tapKey(t, 'as-quick-today');
        await _tapKey(t, 'as-done');
      },
    ),
    (
      name: 'tạo sự kiện từ ghi chú',
      page: const NoteToEventPage(noteId: 'n1'),
      overrides: (g) async => [
            calendarRepositoryProvider.overrideWithValue(_Events(g)),
            noteDocumentsRepositoryProvider.overrideWithValue(_Docs(Gate(), {'n1': _doc('n1', const [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Gặp khách lúc 14:00 ngày 20/12')])})),
            notesRepositoryProvider.overrideWithValue(_Notes()),
          ],
      act: (t) async {
        await _tapKey(t, 'toevent-hit-0');
        await _tapKey(t, 'toevent-create');
      },
    ),
  ];

  for (final c in cases) {
    Future<(Gate, GoRouter)> start(WidgetTester tester) async {
      final gate = Gate();
      final router = await openPage(tester, (_) => c.page, await c.overrides(gate));
      await wait(tester);
      await c.act(tester);
      await leave(tester, router);
      return (gate, router);
    }

    for (final fail in [false, true]) {
      testWidgets('${c.name}: rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.byType(SnackBar), findsOneWidget);
        if (!fail) expect(gate.done, 1);
        expect(find.text('HOME'), findsOneWidget, reason: 'xong muộn không kéo người dùng đi nơi khác');
      });
    }

    testWidgets('${c.name}: mở lại màn, lần ghi cũ mới xong thì không lỗi và không bị kéo đi', (tester) async {
      final (gate, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      expect(find.byType(c.page.runtimeType), findsOneWidget);
    });
  }
}

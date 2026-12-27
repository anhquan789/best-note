import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/wait_until.dart';

void main() {
  outboxWiringTests();
  test('mặc định (debug/test) dùng bản giả', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(foldersRepositoryProvider), isA<FakeFoldersRepository>());
    expect(c.read(tagsRepositoryProvider), isA<FakeTagsRepository>());
    expect(c.read(templatesRepositoryProvider), isA<FakeTemplatesRepository>());
    expect(c.read(trashRepositoryProvider), isA<FakeTrashRepository>());
    expect(c.read(membersRepositoryProvider), isA<FakeMembersRepository>());
    expect(c.read(tasksRepositoryProvider), isA<FakeTasksRepository>());
    expect(c.read(calendarRepositoryProvider), isA<FakeCalendarRepository>());
    expect(c.read(eventNotesRepositoryProvider), isA<FakeEventNotesRepository>());
    expect(c.read(notesRepositoryProvider), isA<FakeNotesRepository>());
    expect(c.read(noteDocumentsRepositoryProvider), isA<FakeNoteDocumentsRepository>());
  });

  test('bật dữ liệu thật cục bộ (release) thì dùng bản Drift, không ném lỗi', () {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    expect(c.read(foldersRepositoryProvider), isA<DriftFoldersRepository>());
    expect(c.read(tagsRepositoryProvider), isA<DriftTagsRepository>());
    expect(c.read(templatesRepositoryProvider), isA<DriftTemplatesRepository>());
    expect(c.read(trashRepositoryProvider), isA<DriftTrashRepository>());
    expect(c.read(membersRepositoryProvider), isA<DriftMembersRepository>());
    expect(c.read(tasksRepositoryProvider), isA<DriftTasksRepository>());
    expect(c.read(calendarRepositoryProvider), isA<DriftCalendarRepository>());
    expect(c.read(eventNotesRepositoryProvider), isA<DriftEventNotesRepository>());
    expect(c.read(notesRepositoryProvider), isA<DriftNotesRepository>());
    expect(c.read(noteDocumentsRepositoryProvider), isA<DriftNoteDocumentsRepository>());
  });

  test('repository Drift của provider chạy được trên DB trong bộ nhớ và dùng chung một DB', () async {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    final folder = await c.read(foldersRepositoryProvider).create('A', 1);
    expect((await c.read(foldersRepositoryProvider).load()).single.id, folder.id);
    expect(identical(c.read(appDatabaseProvider), c.read(appDatabaseProvider)), isTrue);
  });

  test('DB bị đóng khi container bị hủy', () async {
    final c = ProviderContainer();
    final db = c.read(appDatabaseProvider);
    await db.raw('select 1'); // mở kết nối
    c.dispose();
    // close() của Drift là bất đồng bộ: đợi tới khi truy vấn bắt đầu lỗi (Q344).
    await waitUntil(() => db.raw('select 1').then((_) => false, onError: (Object _) => true));
    await expectLater(db.raw('select 1'), throwsA(anything));
  });

  test('người dùng hiện tại mặc định là "local" cho tới khi nối Firebase Auth', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(currentUserIdProvider), 'local');
  });
}

// (nối outbox ở release)
void outboxWiringTests() {
  test('release: ghi qua repository của provider xếp thao tác vào outbox (việc, sự kiện, ghi chú)', () async {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    await c.read(tasksRepositoryProvider).create(DayTask.dated(id: 'k1', title: 'A', dueDate: DateTime.utc(2026, 11, 20)));
    await c.read(calendarRepositoryProvider).createEvent(CalendarEvent.timed(id: 'e1', title: 'H', startUtc: DateTime.utc(2026, 11, 20, 2), endUtc: DateTime.utc(2026, 11, 20, 3), tz: 'UTC'));
    await c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: 'n1', title: 'N', blocks: []));
    final counts = await c.read(appDatabaseProvider).outbox.counts();
    expect(counts.pending, 3);
  });

  test('release: thư mục, thẻ, mẫu của team cũng xếp thao tác vào outbox', () async {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    await c.read(foldersRepositoryProvider).create('A', 0);
    await c.read(tagsRepositoryProvider).create('a', 0);
    await c.read(templatesRepositoryProvider).create('M', const []);
    expect((await c.read(appDatabaseProvider).outbox.counts()).pending, 3);
  });

  test('release: thùng rác xếp thao tác vào outbox; đổi vai trò thành viên trên máy thì không (Q193)', () async {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    final db = c.read(appDatabaseProvider);
    await c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: 'n1', title: 'N', blocks: []));
    await db.notes.softDelete('n1', by: 'u1', at: DateTime.utc(2026, 11, 20));
    await c.read(trashRepositoryProvider).restore('n1');
    await db.members.upsert(const Member(id: 'u2', name: 'L', initial: 'L', colorIndex: 0, role: WorkspaceRole.editor));
    await c.read(membersRepositoryProvider).setRole('u2', expected: WorkspaceRole.editor, to: WorkspaceRole.viewer);
    expect((await db.outbox.counts()).pending, 1, reason: 'create ghi chú (restore gộp vào create chưa gửi, Q155); member chưa có đường lên máy chủ');
  });
}

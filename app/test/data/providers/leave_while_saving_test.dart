import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q338: bấm ghi rồi rời màn ngay (notifier tự hủy giữa chừng) thì việc ghi vẫn xong, không ném lỗi.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = DateTime(2026, 12, 27, 9);
  final start = DateTime.utc(2026, 12, 28, 3);
  late AppDatabase db;
  late ProviderContainer c;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    await db.events.upsert(CalendarEvent.timed(id: 'e', title: 'e', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'UTC'));
    await db.notes.insert(NoteRecord(doc: const NoteDocument(id: 'n', title: 'n', revision: 1, blocks: []), updatedAt: now.toUtc(), authorId: 'u1'));
    await db.notes.insert(NoteRecord(doc: const NoteDocument(id: 'gone', title: 'gone', revision: 1, blocks: []), updatedAt: now.toUtc(), authorId: 'u1', deletedAt: now.toUtc(), deletedBy: 'u1'));
    await db.eventNotes.upsert(const EventNoteLink(eventId: 'e', occurrenceStartUtc: null, noteId: 'n'));
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(() => now),
      baseDatabaseProvider.overrideWithValue(db),
      appDatabaseProvider.overrideWithValue(db),
    ]);
    addTearDown(c.dispose);
  });

  Future<int> count(String sql) async => (await db.raw(sql)).length;

  /// Như một màn: xem [provider] cho tới khi nạp xong, gọi [write] lúc DB đang bận, rời màn, rồi mới cho DB chạy tiếp.
  Future<void> leaveWhile<T>(ProviderListenable<AsyncValue<T>> provider, Future<T> Function() loaded, Future<Object?> Function() write) async {
    final screen = c.listen(provider, (_, _) {});
    await loaded();
    final gate = Completer<void>();
    final busy = db.transaction(() => gate.future);
    Object? error;
    final done = () async {
      try {
        await write();
      } catch (e) {
        error = e;
      }
    }();
    screen.close();
    await c.pump();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    gate.complete();
    await busy;
    await done;
    expect(error, isNull);
  }

  Future<void> calendar(Future<Object?> Function() write) => leaveWhile(calendarProvider, () => c.read(calendarProvider.future), write);
  CalendarEvent ev() => c.read(calendarProvider).requireValue.eventById('e')!;

  test('tạo sự kiện', () async {
    await calendar(() => c.read(calendarProvider.notifier).createTimed(id: 'moi', title: 'moi', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'UTC'));
    expect(await db.events.byId('moi'), isNotNull);
  });

  test('sửa sự kiện', () async {
    await calendar(() => c.read(calendarProvider.notifier).edit(ev().copyWith(title: 'sua')));
    expect((await db.events.byId('e'))!.title, 'sua');
  });

  test('xóa sự kiện', () async {
    await calendar(() => c.read(calendarProvider.notifier).delete('e'));
    expect(await db.events.byId('e'), isNull);
  });

  Future<void> tasks(Future<Object?> Function() write) => leaveWhile(tasksProvider, () => c.read(tasksProvider.future), write);

  test('tạo việc', () async {
    await tasks(() => c.read(tasksProvider.notifier).create('viec', DateTime(2026, 12, 28), id: 't'));
    expect(await db.tasks.byId('t'), isNotNull);
  });

  test('thẻ: tạo', () async {
    await leaveWhile(tagsProvider, () => c.read(tagsProvider.future), () => c.read(tagsProvider.notifier).create('the'));
    expect(await count('SELECT id FROM tags'), 1);
  });

  test('thư mục: tạo', () async {
    await leaveWhile(foldersProvider, () => c.read(foldersProvider.future), () => c.read(foldersProvider.notifier).create('muc', 1));
    expect(await count('SELECT id FROM folders'), 1);
  });

  test('mẫu: tạo', () async {
    await leaveWhile(templatesProvider, () => c.read(templatesProvider.future), () => c.read(templatesProvider.notifier).create('mau', const <TemplateBlock>[]));
    expect((await db.templates.all()).any((t) => t.name == 'mau'), isTrue);
  });

  test('thùng rác: khôi phục', () async {
    await leaveWhile(trashProvider, () => c.read(trashProvider.future), () async => c.read(trashProvider.notifier).restore((await c.read(trashProvider.future)).single));
    expect((await db.notes.byId('gone'))!.deletedAt, isNull);
  });

  test('thùng rác: xóa hẳn', () async {
    await leaveWhile(trashProvider, () => c.read(trashProvider.future), () async => c.read(trashProvider.notifier).purge((await c.read(trashProvider.future)).single));
    expect(await db.notes.byId('gone'), isNull);
  });

  test('liên kết ghi chú: gỡ', () async {
    await leaveWhile(eventNotesProvider, () => c.read(eventNotesProvider.future), () => c.read(eventNotesProvider.notifier).unlinkNote('n'));
    expect(await count('SELECT event_id FROM event_notes'), 0);
  });
}

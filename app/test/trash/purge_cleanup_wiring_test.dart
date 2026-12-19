import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Đếm số lần ai đó gọi gỡ liên kết riêng lẻ: dọn liên kết thuộc lớp dữ liệu (cùng giao dịch với xóa), không phải việc của notifier.
class _CountingLinks extends DriftEventNotesRepository {
  _CountingLinks(super.db);
  int unlinkNoteCalls = 0;
  @override
  Future<void> unlinkNote(String noteId) {
    unlinkNoteCalls++;
    return super.unlinkNote(noteId);
  }
}

EventNoteLink link(String e, String note, [DateTime? occ]) => EventNoteLink(eventId: e, occurrenceStartUtc: occ, noteId: note);

Future<(ProviderContainer, AppDatabase, _CountingLinks)> make() async {
  final db = memoryDb();
  await db.notes.insert(note('a'));
  await db.notes.softDelete('a', by: 'u1', at: DateTime.now().toUtc().subtract(const Duration(days: 1)));
  await db.eventNotes.upsert(link('e1', 'a', DateTime.utc(2026, 11, 2)));
  await db.eventNotes.upsert(link('e1', 'other'));
  final links = _CountingLinks(db);
  final c = ProviderContainer(overrides: [
    trashRepositoryProvider.overrideWithValue(DriftTrashRepository(db, now: DateTime.now, actorId: () => 'u1')),
    eventNotesRepositoryProvider.overrideWithValue(links),
    currentRoleProvider.overrideWith(_Owner.new),
  ]);
  addTearDown(c.dispose);
  c.listen(eventNotesProvider, (_, _) {});
  await c.read(eventNotesProvider.future);
  c.listen(trashProvider, (_, _) {});
  await c.read(trashProvider.future);
  return (c, db, links);
}

void main() {
  test('xóa vĩnh viễn qua notifier: liên kết do lớp dữ liệu gỡ (notifier không tự gọi unlinkNote), trạng thái liên kết được nạp lại', () async {
    final (c, db, links) = await make();
    await c.read(trashProvider.notifier).purge(c.read(trashProvider).value!.single);
    expect(links.unlinkNoteCalls, 0);
    expect((await db.eventNotes.all()).map((l) => l.noteId), ['other']);
    await c.read(eventNotesProvider.future);
    expect(c.read(eventNotesProvider).value!.map((l) => l.noteId), ['other']);
  });

  test('bản giả của thùng rác, khi được cấp kho liên kết, cũng gỡ liên kết khi xóa vĩnh viễn (debug giống release)', () async {
    final links = FakeEventNotesRepository();
    await links.link(link('e1', 't1'));
    await links.link(link('e2', 'keep'));
    final trash = FakeTrashRepository(FakeTrashScenario.normal, DateTime.now, links);
    await trash.purge('t1');
    expect((await links.load()).map((l) => l.noteId), ['keep']);
  });

  test('xóa vĩnh viễn lỗi: ném TrashException, danh sách thùng rác và liên kết còn nguyên', () async {
    final db = memoryDb();
    await db.eventNotes.upsert(link('e1', 'a'));
    final c = ProviderContainer(overrides: [
      trashRepositoryProvider.overrideWithValue(_Broken()),
      eventNotesRepositoryProvider.overrideWithValue(DriftEventNotesRepository(db)),
      currentRoleProvider.overrideWith(_Owner.new),
    ]);
    addTearDown(c.dispose);
    c.listen(trashProvider, (_, _) {});
    await c.read(trashProvider.future);
    await expectLater(c.read(trashProvider.notifier).purge(c.read(trashProvider).value!.single), throwsA(isA<TrashException>()));
    expect(c.read(trashProvider).value!.map((e) => e.id), ['a']);
    expect((await db.eventNotes.all()).length, 1);
  });
}

class _Broken implements TrashRepository {
  @override
  Future<List<TrashedNote>> load() async => [TrashedNote(id: 'a', title: 'a', preview: '', deletedBy: 'A', trashedAt: DateTime.now().subtract(const Duration(days: 1)))];
  @override
  Future<void> restore(String id) async {}
  @override
  Future<void> undoRestore(String id) async {}
  @override
  Future<void> purge(String id) async => throw StateError('hỏng');
}

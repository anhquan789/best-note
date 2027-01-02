import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime(2026, 11, 29, 12);
TrashedNote Function(String) pick(ProviderContainer c) => (id) => c.read(trashProvider).value!.firstWhere((e) => e.id == id);

TrashedNote n(String id) => TrashedNote(id: id, title: id, preview: '', deletedBy: 'A', trashedAt: _t0.subtract(const Duration(days: 1)));

/// Mô phỏng repository thật (Drift): xóa vĩnh viễn gỡ luôn liên kết của ghi chú ở cùng bước; lỗi gỡ liên kết = lỗi xóa.
class _Trash implements TrashRepository {
  _Trash(this.items, this.links);
  final List<TrashedNote> items;
  final FakeEventNotesRepository links;
  bool fail = false;
  @override
  Future<List<TrashedNote>> load() async => items;
  @override
  Future<void> restore(String id) async {}
  @override
  Future<void> undoRestore(String id) async {}
  @override
  Future<void> purge(String id) async {
    if (fail) throw const TrashException('Mất mạng');
    await links.unlinkNote(id);
  }
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _BrokenLinks extends FakeEventNotesRepository {
  @override
  Future<void> unlinkNote(String noteId) async => throw StateError('x');
}

EventNoteLink l(String e, String note, [DateTime? o]) => EventNoteLink(eventId: e, occurrenceStartUtc: o, noteId: note);
String ids(List<EventNoteLink> x) => ([for (final k in x) k.noteId]..sort()).join(',');

Future<(ProviderContainer, FakeEventNotesRepository, _Trash)> make({FakeEventNotesRepository? links}) async {
  final repo = links ?? FakeEventNotesRepository();
  await repo.link(l('e1', 'a', DateTime.utc(2026, 11, 2)));
  await repo.link(l('e1', 'b'));
  await repo.link(l('e2', 'c'));
  final trash = _Trash([n('a'), n('b')], repo);
  final c = ProviderContainer(overrides: [trashRepositoryProvider.overrideWithValue(trash), eventNotesRepositoryProvider.overrideWithValue(repo), clockProvider.overrideWithValue(() => _t0), currentRoleProvider.overrideWith(_Owner.new)]);
  addTearDown(c.dispose);
  c.listen(eventNotesProvider, (_, _) {});
  await c.read(eventNotesProvider.future);
  c.listen(trashProvider, (_, _) {});
  await c.read(trashProvider.future);
  return (c, repo, trash);
}

void main() {
  test('xóa vĩnh viễn một ghi chú: gỡ liên kết của nó khỏi mọi buổi, giữ liên kết khác', () async {
    final (c, repo, _) = await make();
    await c.read(trashProvider.notifier).purge(pick(c)('a'));
    expect(ids(await c.read(eventNotesProvider.future)), 'b,c', reason: 'trạng thái liên kết được nạp lại từ repository sau khi xóa');
    expect(ids(await repo.load()), 'b,c');
  });

  test('xóa vĩnh viễn tất cả: gỡ liên kết của mọi ghi chú trong thùng rác', () async {
    final (c, repo, _) = await make();
    await c.read(trashProvider.notifier).purgeAll();
    expect(ids(await repo.load()), 'c');
  });

  test('xóa vĩnh viễn lỗi: liên kết còn nguyên (khôi phục vẫn dùng được)', () async {
    final (c, repo, trash) = await make();
    trash.fail = true;
    await expectLater(c.read(trashProvider.notifier).purge(pick(c)('a')), throwsA(isA<TrashException>()));
    expect(ids(await repo.load()), 'a,b,c');
  });

  test('gỡ liên kết lỗi KHÔNG bị nuốt: xóa vĩnh viễn báo lỗi và ghi chú còn trong danh sách thùng rác', () async {
    final (c, _, _) = await make(links: _BrokenLinks());
    await expectLater(c.read(trashProvider.notifier).purge(pick(c)('a')), throwsA(isA<TrashException>()));
    expect(c.read(trashProvider).value!.map((e) => e.id).toSet(), {'a', 'b'});
  });

  test('khôi phục (không xóa hẳn) giữ liên kết', () async {
    final (c, repo, _) = await make();
    await c.read(trashProvider.notifier).restore(pick(c)('a'));
    expect(ids(await repo.load()), 'a,b,c');
  });
}

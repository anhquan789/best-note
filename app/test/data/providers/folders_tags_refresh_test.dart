import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../sync/pull_engine_test.dart' show Device;

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Kho thật (Drift) với một lần "tạo" chậm: danh sách được tải lại TRƯỚC khi lệnh tạo trả về.
class _SlowReturn implements FoldersRepository {
  _SlowReturn(this.inner, this.beforeReturn);
  final FoldersRepository inner;
  final Future<void> Function() beforeReturn;
  bool failUpdate = false;
  @override
  Future<List<Folder>> load() => inner.load();
  @override
  Future<Folder> create(String name, int colorIndex) async {
    final f = await inner.create(name, colorIndex);
    await beforeReturn();
    return f;
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => failUpdate ? Future.error(Exception('đĩa')) : inner.update(id, name: name, colorIndex: colorIndex);
  @override
  Future<void> reorder(List<String> idsInOrder) => inner.reorder(idsInOrder);
  @override
  Future<void> delete(String id, {required bool notesToTrash}) => inner.delete(id, notesToTrash: notesToTrash);
}

Future<void> _wait() => Future<void>.delayed(const Duration(milliseconds: 100));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  late InMemoryDocStore store;
  late Device me;
  setUp(() {
    store = InMemoryDocStore();
    me = Device('B', store);
  });

  ProviderContainer container({FoldersRepository Function(Ref ref)? folders}) {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Role.new),
      currentUserIdProvider.overrideWithValue('u1'),
      baseDatabaseProvider.overrideWithValue(me.db),
      appDatabaseProvider.overrideWithValue(me.db),
      docStoreProvider.overrideWithValue(store),
      syncBlockProvider.overrideWithValue(SyncBlock.none),
      outboxRecorderProvider.overrideWith((ref) {
        var n = 0;
        return OutboxRecorder(me.db, now: () => DateTime.utc(2026, 12, 16), newOpId: () => 'ui-${n++}', onRecorded: () => Future.microtask(() => ref.read(localWriteTickProvider.notifier).bump()));
      }),
      if (folders != null) foldersRepositoryProvider.overrideWith(folders),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  Future<(ProviderContainer, List<AsyncValue<List<Folder>>>)> listening(ProviderContainer c) async {
    final seen = <AsyncValue<List<Folder>>>[];
    c.listen(foldersProvider, (_, next) => seen.add(next), fireImmediately: true);
    c.listen(tagsProvider, (_, _) {}, fireImmediately: true);
    c.listen(notesProvider, (_, _) {}, fireImmediately: true);
    await c.read(foldersProvider.future);
    await c.read(tagsProvider.future);
    await c.read(notesProvider.future);
    seen.clear();
    return (c, seen);
  }

  Map<String, int> counts(ProviderContainer c) => {for (final f in c.read(foldersProvider).requireValue) f.name: f.count};

  test('thêm, chuyển, xóa ghi chú: số của thư mục đổi theo và khớp số ghi chú, không nháy khung xương', () async {
    final work = await me.folders.create('Việc', 1), home = await me.folders.create('Nhà', 2);
    final (c, seen) = await listening(container());
    expect(counts(c), {'Việc': 0, 'Nhà': 0});

    final writes = c.read(outboxRecorderProvider);
    Future<void> changed() async {
      writes.onRecorded?.call();
      await _wait();
    }

    final n = await me.create('Một', folderId: work.id);
    await me.create('Hai', folderId: work.id);
    await changed();
    expect(counts(c), {'Việc': 2, 'Nhà': 0});

    await me.actions.moveToFolder(n.id, home.id);
    await changed();
    expect(counts(c), {'Việc': 1, 'Nhà': 1});
    expect(c.read(notesProvider).requireValue.notes.length, 2);

    await me.actions.trash(n.id);
    await changed();
    expect(counts(c), {'Việc': 1, 'Nhà': 0});
    expect(seen.where((s) => s.isLoading), isEmpty, reason: 'tải lại ngầm, không quay về trạng thái đang tải');
  });

  test('thư mục và thẻ mới kéo từ máy chủ về thì danh sách tự có', () async {
    final other = Device('A', store);
    final (c, _) = await listening(container());
    final f = await other.folders.create('Từ máy khác', 3);
    await other.create('Ghi chú kèm', folderId: f.id);
    await other.db.tags.insert(const Tag(id: 'A-t1', name: 'gap', count: 0, colorIndex: 1));
    await other.rec.record(entity: 'tag', entityId: 'A-t1', kind: OutboxKind.create, payload: tagPayload(const Tag(id: 'A-t1', name: 'gap', count: 0, colorIndex: 1)), baseRevision: -1);
    await other.sync();

    await c.read(syncNowActionProvider)();
    await _wait();
    expect(counts(c), {'Từ máy khác': 1});
    expect([for (final t in c.read(tagsProvider).requireValue) t.name], ['gap']);
  });

  test('tạo thư mục không hiện hai bản khi danh sách tải lại giữa chừng', () async {
    late ProviderContainer c;
    c = container(folders: (ref) => _SlowReturn(DriftFoldersRepository(me.db, now: () => DateTime.utc(2026, 12, 16), actorId: () => 'u1', outbox: ref.watch(outboxRecorderProvider)), _wait));
    await listening(c);
    await c.read(foldersProvider.notifier).create('Mới', 1);
    await _wait();
    expect([for (final f in c.read(foldersProvider).requireValue) f.name], ['Mới']);
  });

  test('lỗi ghi vẫn hoàn lại tên cũ', () async {
    await me.folders.create('Giữ', 1);
    late _SlowReturn repo;
    final c = container(folders: (ref) => repo = _SlowReturn(me.folders, () async {}));
    await listening(c);
    repo.failUpdate = true;
    final id = c.read(foldersProvider).requireValue.single.id;
    await expectLater(c.read(foldersProvider.notifier).edit(id, 'Đổi', 2), throwsA(isA<FolderException>()));
    await _wait();
    expect(c.read(foldersProvider).requireValue.single.name, 'Giữ');
  });
}

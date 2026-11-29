import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

class FlakyFolders implements FoldersRepository {
  FlakyFolders({this.fail = false});
  bool fail;

  /// Khi bật, `create` chờ tới khi gọi [release] (mô phỏng mạng chậm).
  bool slow = false;
  final _gate = Completer<void>();
  void release() => _gate.complete();
  final calls = <String>[];
  List<Folder> items = const [
    Folder(id: 'a', name: 'Họp', count: 1, colorIndex: 0),
    Folder(id: 'b', name: 'Ý tưởng', count: 2, colorIndex: 1),
    Folder(id: 'c', name: 'Khách', count: 3, colorIndex: 2),
  ];

  void _check(String name) {
    if (fail) throw const FolderException('Mất mạng');
    calls.add(name);
  }

  @override
  Future<List<Folder>> load() async => items;
  @override
  Future<Folder> create(String name, int colorIndex) async {
    if (slow) await _gate.future;
    _check('create:$name');
    return Folder(id: 'n', name: name, count: 0, colorIndex: colorIndex);
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) async => _check('update:$id:$name');
  @override
  Future<void> reorder(List<String> idsInOrder) async => _check('reorder:${idsInOrder.join()}');
  @override
  Future<void> delete(String id, {required bool notesToTrash}) async => _check('delete:$id:$notesToTrash');
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<(ProviderContainer, FlakyFolders)> make({bool fail = false, WorkspaceRole role = WorkspaceRole.owner, List<Override> extra = const []}) async {
  final repo = FlakyFolders(fail: fail);
  final c = ProviderContainer(overrides: [foldersRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(role)), ...extra]);
  addTearDown(c.dispose);
  await c.read(foldersProvider.future);
  return (c, repo);
}

List<String> names(ProviderContainer c) => c.read(foldersProvider).requireValue.map((f) => f.name).toList();

void main() {
  const existing = [Folder(id: 'a', name: 'Họp', count: 1, colorIndex: 0), Folder(id: 'b', name: 'Ý tưởng', count: 2, colorIndex: 1)];

  group('validateFolderName', () {
    test('rỗng, quá dài, trùng (không phân biệt hoa thường), hợp lệ', () {
      expect(validateFolderName('   ', existing), 'Hãy nhập tên thư mục');
      expect(validateFolderName('a' * 41, existing), 'Tên tối đa 40 ký tự, đang dư 1');
      expect(validateFolderName('a' * 40, existing), isNull);
      expect(validateFolderName('  họp ', existing), 'Đã có thư mục tên này');
      expect(validateFolderName('Họp', existing, exceptId: 'a'), isNull, reason: 'giữ nguyên tên của chính nó khi sửa màu');
      expect(validateFolderName('Khách hàng', existing), isNull);
    });

    test('đếm theo ký tự, không theo đơn vị UTF-16', () {
      expect(validateFolderName('😀' * 40, existing), isNull);
      expect(validateFolderName('😀' * 41, existing), isNotNull);
    });
  });

  group('thành công', () {
    test('tạo, sửa, đổi thứ tự, xóa', () async {
      final (c, repo) = await make();
      final n = c.read(foldersProvider.notifier);
      await n.create('  Mới ', 3);
      expect(names(c), ['Họp', 'Ý tưởng', 'Khách', 'Mới']);
      await n.edit('b', 'Ý tưởng mới', 4);
      expect(names(c)[1], 'Ý tưởng mới');
      expect(await n.move('c', -1), isTrue);
      expect(names(c), ['Họp', 'Khách', 'Ý tưởng mới', 'Mới']);
      expect(await n.move('a', -1), isFalse, reason: 'đã ở đầu');
      expect(await n.move('n', 1), isFalse, reason: 'đã ở cuối');
      await n.delete('a', notesToTrash: true);
      expect(names(c), ['Khách', 'Ý tưởng mới', 'Mới']);
      expect(repo.calls, contains('delete:a:true'));
    });

    test('hoàn tác thứ tự', () async {
      final (c, _) = await make();
      final n = c.read(foldersProvider.notifier);
      final before = c.read(foldersProvider).requireValue.map((f) => f.id).toList();
      await n.move('c', -1);
      await n.restoreOrder(before);
      expect(names(c), ['Họp', 'Ý tưởng', 'Khách']);
    });
  });

  group('tên không hợp lệ bị chặn trong notifier, không gọi repository', () {
    test('rỗng, trùng khi tạo và khi sửa', () async {
      final (c, repo) = await make();
      final n = c.read(foldersProvider.notifier);
      await expectLater(n.create('', 0), throwsA(isA<FolderException>()));
      await expectLater(n.create('họp', 0), throwsA(isA<FolderException>()));
      await expectLater(n.edit('b', 'HỌP', 0), throwsA(isA<FolderException>()));
      expect(repo.calls, isEmpty);
      expect(names(c), ['Họp', 'Ý tưởng', 'Khách']);
    });
  });

  group('repository lỗi: hoàn lại danh sách và báo lỗi', () {
    for (final (name, run) in <(String, Future<Object?> Function(FoldersNotifier))>[
      ('create', (n) => n.create('Mới', 0)),
      ('edit', (n) => n.edit('a', 'Đổi tên', 1)),
      ('move', (n) => n.move('c', -1)),
      ('delete', (n) => n.delete('a', notesToTrash: false)),
      ('restoreOrder', (n) => n.restoreOrder(['c', 'b', 'a'])),
    ]) {
      test(name, () async {
        final (c, repo) = await make(fail: true);
        await expectLater(run(c.read(foldersProvider.notifier)), throwsA(isA<FolderException>()));
        expect(names(c), ['Họp', 'Ý tưởng', 'Khách']);
        expect(repo.calls, isEmpty);
      });
    }
  });

  test('tạo thư mục khi danh sách đổi trong lúc chờ: giữ thay đổi đó', () async {
    final repo = FlakyFolders()..slow = true;
    final c = ProviderContainer(overrides: [foldersRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
    addTearDown(c.dispose);
    await c.read(foldersProvider.future);
    final n = c.read(foldersProvider.notifier);
    final creating = n.create('Mới', 3); // dừng ở repository
    await n.move('c', -1); // đổi thứ tự trong lúc chờ
    repo.release();
    await creating;
    expect(names(c), ['Họp', 'Khách', 'Ý tưởng', 'Mới'], reason: 'không dùng bản chụp cũ trước await');
  });

  group('hoàn tác thứ tự không làm mất thư mục tạo sau đó', () {
    test('thư mục mới sau khi đổi thứ tự vẫn còn sau khi hoàn tác (notifier và repository)', () async {
      final (c, repo) = await make();
      final n = c.read(foldersProvider.notifier);
      final before = c.read(foldersProvider).requireValue.map((f) => f.id).toList();
      await n.move('c', -1);
      await n.create('Mới', 3);
      await n.restoreOrder(before);
      expect(names(c), ['Họp', 'Ý tưởng', 'Khách', 'Mới']);
      expect(repo.calls.last, 'reorder:abcn', reason: 'thứ tự gửi lên repository gồm cả thư mục mới ở cuối');
    });
  });

  group('quyền được kiểm trong notifier', () {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      test('${role.name} không tạo/sửa/đổi thứ tự/xóa được, repository không bị gọi', () async {
        final (c, repo) = await make(role: role);
        final n = c.read(foldersProvider.notifier);
        await expectLater(n.create('Mới', 0), throwsA(isA<FolderException>()));
        await expectLater(n.edit('a', 'Đổi', 0), throwsA(isA<FolderException>()));
        await expectLater(n.move('a', 1), throwsA(isA<FolderException>()));
        await expectLater(n.restoreOrder(['c', 'b', 'a']), throwsA(isA<FolderException>()));
        await expectLater(n.delete('a', notesToTrash: false), throwsA(isA<FolderException>()));
        expect(repo.calls, isEmpty);
        expect(names(c), ['Họp', 'Ý tưởng', 'Khách']);
      });
    }

    test('editor và admin thì được', () async {
      for (final role in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
        final (c, _) = await make(role: role);
        await c.read(foldersProvider.notifier).create('Mới ${role.name}', 0);
        expect(names(c).last, 'Mới ${role.name}');
      }
    });
  });

  group('xóa thư mục làm mới danh sách ghi chú và thùng rác', () {
    test('notesProvider và trashProvider được tải lại sau khi xóa thành công', () async {
      final notesRepo = CountingNotes();
      final trashRepo = CountingTrash();
      final (c, _) = await make(extra: [notesRepositoryProvider.overrideWithValue(notesRepo), trashRepositoryProvider.overrideWithValue(trashRepo)]);
      // giữ hai provider sống như khi màn hình đang mở
      final s1 = c.listen(notesProvider, (_, _) {});
      final s2 = c.listen(trashProvider, (_, _) {});
      await c.read(notesProvider.future);
      await c.read(trashProvider.future);
      expect(notesRepo.loads, 1);
      expect(trashRepo.loads, 1);
      await c.read(foldersProvider.notifier).delete('a', notesToTrash: true);
      await c.read(notesProvider.future);
      await c.read(trashProvider.future);
      expect(notesRepo.loads, 2);
      expect(trashRepo.loads, 2);
      s1.close();
      s2.close();
    });

    test('xóa lỗi thì không làm mới gì cả', () async {
      final notesRepo = CountingNotes();
      final (c, repo) = await make(fail: true, extra: [notesRepositoryProvider.overrideWithValue(notesRepo)]);
      final s1 = c.listen(notesProvider, (_, _) {});
      await c.read(notesProvider.future);
      await expectLater(c.read(foldersProvider.notifier).delete('a', notesToTrash: true), throwsA(isA<FolderException>()));
      expect(notesRepo.loads, 1);
      expect(repo.calls, isEmpty);
      s1.close();
    });
  });
}

class CountingNotes extends FakeNotesRepository {
  int loads = 0;
  @override
  Future<NotesSnapshot> loadNotes() {
    loads++;
    return super.loadNotes();
  }
}

class CountingTrash extends FakeTrashRepository {
  int loads = 0;
  @override
  Future<List<TrashedNote>> load() {
    loads++;
    return super.load();
  }
}

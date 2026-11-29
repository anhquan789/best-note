import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:best_note/features/folders/folders_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FlakyFolders implements FoldersRepository {
  FlakyFolders({this.fail = false});
  bool fail;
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

Future<(ProviderContainer, FlakyFolders)> make({bool fail = false}) async {
  final repo = FlakyFolders(fail: fail);
  final c = ProviderContainer(overrides: [foldersRepositoryProvider.overrideWithValue(repo)]);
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
}

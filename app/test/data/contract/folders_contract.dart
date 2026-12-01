import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hợp đồng chung của FoldersRepository: bản giả và bản Drift phải cư xử giống nhau.
/// [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void foldersContract(String label, FoldersRepository Function() factory) {
  group('FoldersRepository hợp đồng ($label)', () {
    late FoldersRepository repo;
    setUp(() => repo = factory());

    test('ban đầu rỗng', () async {
      expect(await repo.load(), isEmpty);
    });

    test('tạo trả về thư mục đúng tên, màu, count 0 và id khác nhau', () async {
      final a = await repo.create('Họp', 2);
      final b = await repo.create('Ý tưởng', 5);
      expect(a.name, 'Họp');
      expect(a.colorIndex, 2);
      expect(a.count, 0);
      expect(a.id, isNot(b.id));
    });

    test('load giữ thứ tự tạo', () async {
      await repo.create('A', 0);
      await repo.create('B', 1);
      await repo.create('C', 2);
      expect((await repo.load()).map((f) => f.name), ['A', 'B', 'C']);
    });

    test('sửa đổi tên và màu, không đụng thư mục khác', () async {
      final a = await repo.create('A', 0);
      await repo.create('B', 1);
      await repo.update(a.id, name: 'A2', colorIndex: 7);
      final items = await repo.load();
      expect(items.first.name, 'A2');
      expect(items.first.colorIndex, 7);
      expect(items.last.name, 'B');
      expect(items.last.colorIndex, 1);
    });

    test('sửa thư mục không tồn tại: không ném lỗi, không đổi gì', () async {
      await repo.create('A', 0);
      await repo.update('khong-co', name: 'X', colorIndex: 1);
      expect((await repo.load()).map((f) => f.name), ['A']);
    });

    test('xóa bỏ đúng thư mục', () async {
      final a = await repo.create('A', 0);
      await repo.create('B', 1);
      await repo.delete(a.id, notesToTrash: false);
      expect((await repo.load()).map((f) => f.name), ['B']);
    });

    test('xóa thư mục không tồn tại: không ném lỗi, không đổi gì', () async {
      await repo.create('A', 0);
      await repo.delete('khong-co', notesToTrash: true);
      expect((await repo.load()).map((f) => f.name), ['A']);
    });

    test('sắp xếp lại theo danh sách id', () async {
      final a = await repo.create('A', 0);
      final b = await repo.create('B', 0);
      final c = await repo.create('C', 0);
      await repo.reorder([c.id, a.id, b.id]);
      expect((await repo.load()).map((f) => f.name), ['C', 'A', 'B']);
    });

    test('sắp xếp lại: id lạ bị bỏ qua, thư mục không nêu giữ ở cuối', () async {
      final a = await repo.create('A', 0);
      final b = await repo.create('B', 0);
      await repo.create('C', 0);
      await repo.reorder(['khong-co', b.id]);
      expect((await repo.load()).map((f) => f.name), ['B', 'A', 'C']);
      expect(a.id, isNotEmpty);
    });

    test('thứ tự đã sắp xếp được giữ sau khi tạo thêm', () async {
      final a = await repo.create('A', 0);
      final b = await repo.create('B', 0);
      await repo.reorder([b.id, a.id]);
      await repo.create('C', 0);
      expect((await repo.load()).map((f) => f.name), ['B', 'A', 'C']);
    });
  });
}

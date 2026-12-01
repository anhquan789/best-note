import 'package:best_note/data/repositories/tags_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hợp đồng chung của TagsRepository. [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void tagsContract(String label, TagsRepository Function() factory) {
  group('TagsRepository hợp đồng ($label)', () {
    late TagsRepository repo;
    setUp(() => repo = factory());

    test('ban đầu rỗng', () async {
      expect(await repo.load(), isEmpty);
    });

    test('tạo trả về thẻ đúng tên, màu, count 0 và id khác nhau', () async {
      final a = await repo.create('kế-hoạch', 3);
      final b = await repo.create('retro', 1);
      expect(a.name, 'kế-hoạch');
      expect(a.colorIndex, 3);
      expect(a.count, 0);
      expect(a.id, isNot(b.id));
    });

    test('load giữ thứ tự tạo', () async {
      await repo.create('a', 0);
      await repo.create('b', 1);
      await repo.create('c', 2);
      expect((await repo.load()).map((t) => t.name), ['a', 'b', 'c']);
    });

    test('sửa đổi tên và màu, không đụng thẻ khác', () async {
      final a = await repo.create('a', 0);
      await repo.create('b', 1);
      await repo.update(a.id, name: 'a2', colorIndex: 6);
      final items = await repo.load();
      expect(items.first.name, 'a2');
      expect(items.first.colorIndex, 6);
      expect(items.last.name, 'b');
    });

    test('sửa thẻ không tồn tại: không ném lỗi, không đổi gì', () async {
      await repo.create('a', 0);
      await repo.update('khong-co', name: 'x', colorIndex: 1);
      expect((await repo.load()).map((t) => t.name), ['a']);
    });

    test('xóa đúng thẻ', () async {
      final a = await repo.create('a', 0);
      await repo.create('b', 1);
      await repo.delete(a.id);
      expect((await repo.load()).map((t) => t.name), ['b']);
    });

    test('xóa thẻ không tồn tại: không ném lỗi, không đổi gì', () async {
      await repo.create('a', 0);
      await repo.delete('khong-co');
      expect((await repo.load()).map((t) => t.name), ['a']);
    });

    test('gộp thẻ: thẻ nguồn biến mất, thẻ đích còn', () async {
      final a = await repo.create('a', 0);
      final b = await repo.create('b', 1);
      await repo.merge(a.id, b.id);
      final items = await repo.load();
      expect(items.map((t) => t.name), ['b']);
      expect(items.single.id, b.id);
    });
  });
}

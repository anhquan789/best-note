import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _blocks = [TemplateBlock(TemplateBlockKind.heading, 'Mục tiêu'), TemplateBlock(TemplateBlockKind.task, 'Gửi báo giá')];

List<String> _names(List<NoteTemplate> l) => [for (final t in l) t.name];

/// Hợp đồng chung của TemplatesRepository (mẫu của team). [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void templatesContract(String label, TemplatesRepository Function() factory) {
  group('TemplatesRepository hợp đồng ($label)', () {
    late TemplatesRepository repo;
    setUp(() => repo = factory());

    test('ban đầu rỗng', () async {
      expect(await repo.load(), isEmpty);
    });

    test('tạo trả về mẫu của team đúng tên, đúng khối, id khác nhau', () async {
      final a = await repo.create('Họp 1-1', _blocks);
      final b = await repo.create('Retro', const []);
      expect(a.custom, isTrue);
      expect(a.name, 'Họp 1-1');
      expect([for (final x in a.blocks) (x.kind, x.text)], [(TemplateBlockKind.heading, 'Mục tiêu'), (TemplateBlockKind.task, 'Gửi báo giá')]);
      expect(a.id, isNot(b.id));
    });

    test('load trả đúng nội dung đã lưu và giữ thứ tự tạo', () async {
      await repo.create('A', _blocks);
      await repo.create('B', const []);
      final items = await repo.load();
      expect(_names(items), ['A', 'B']);
      expect(items.first.blocks.map((b) => b.text), ['Mục tiêu', 'Gửi báo giá']);
      expect(items.every((t) => t.custom), isTrue);
    });

    test('đổi tên đúng mẫu, không đụng mẫu khác', () async {
      final a = await repo.create('A', _blocks);
      await repo.create('B', _blocks);
      await repo.rename(a.id, 'A2');
      expect(_names(await repo.load()), ['A2', 'B']);
    });

    test('đổi tên mẫu không tồn tại: không ném lỗi, không đổi gì', () async {
      await repo.create('A', _blocks);
      await repo.rename('khong-co', 'X');
      expect(_names(await repo.load()), ['A']);
    });

    test('xóa đúng mẫu; xóa mẫu không tồn tại không ném lỗi', () async {
      final a = await repo.create('A', _blocks);
      await repo.create('B', _blocks);
      await repo.delete(a.id);
      await repo.delete('khong-co');
      expect(_names(await repo.load()), ['B']);
    });

    test('khôi phục chèn lại đúng vị trí cũ', () async {
      final a = await repo.create('A', _blocks);
      await repo.create('B', _blocks);
      await repo.create('C', _blocks);
      await repo.delete(a.id);
      await repo.restore(a, index: 1);
      expect(_names(await repo.load()), ['B', 'A', 'C']);
    });

    test('khôi phục ở đầu và vị trí vượt quá cuối (kẹp về cuối)', () async {
      final a = await repo.create('A', _blocks);
      final b = await repo.create('B', _blocks);
      await repo.delete(a.id);
      await repo.delete(b.id);
      await repo.restore(a, index: 0);
      await repo.restore(b, index: 99);
      expect(_names(await repo.load()), ['A', 'B']);
    });

    test('thứ tự sau khôi phục được giữ khi tạo thêm', () async {
      final a = await repo.create('A', _blocks);
      await repo.create('B', _blocks);
      await repo.delete(a.id);
      await repo.restore(a, index: 1);
      await repo.create('C', _blocks);
      expect(_names(await repo.load()), ['B', 'A', 'C']);
    });
  });
}

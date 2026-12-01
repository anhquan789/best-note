import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'templates_contract.dart';

void main() {
  templatesContract('Drift', () => DriftTemplatesRepository(memoryDb()));

  test('mẫu: lưu cả mô tả/biểu tượng/người tạo mặc định cho mẫu mới', () async {
    final repo = DriftTemplatesRepository(memoryDb(), actorName: () => 'Quân');
    final t = await repo.create('A', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    expect(t.createdBy, 'Quân');
    expect((await repo.load()).single.createdBy, 'Quân');
  });

  group('Drift Trash', () {
    final now = DateTime.utc(2026, 11, 20);
    late DriftTrashRepository repo;
    late dynamic db;
    setUp(() {
      db = memoryDb();
      repo = DriftTrashRepository(db, now: () => now, actorId: () => 'u1');
    });

    test('rỗng khi không có ghi chú bị xóa', () async {
      await db.notes.insert(note('n1'));
      expect(await repo.load(), isEmpty);
    });

    test('liệt kê ghi chú trong thùng rác, xóa gần nhất trước, có xem trước và thông tin gốc', () async {
      await db.notes.insert(note('n1', title: 'Cũ', colorIndex: 2));
      await db.notes.insert(note('n2', title: 'Mới', blocks: const [], colorIndex: 4));
      await db.notes.softDelete('n1', by: 'u7', at: DateTime.utc(2026, 11, 10));
      await db.notes.softDelete('n2', by: 'u8', at: DateTime.utc(2026, 11, 15));
      final items = await repo.load();
      expect(items.map((e) => e.id), ['n2', 'n1']);
      expect(items.last.title, 'Cũ');
      expect(items.last.preview, 'Nội dung n1');
      expect(items.last.deletedBy, 'u7');
      expect(items.last.trashedAt, DateTime.utc(2026, 11, 10));
      expect(items.last.colorIndex, 2);
      expect(items.first.preview, '');
    });

    test('khôi phục đưa ghi chú ra khỏi thùng rác', () async {
      await db.notes.insert(note('n1'));
      await db.notes.softDelete('n1', by: 'u1', at: now);
      await repo.restore('n1');
      expect(await repo.load(), isEmpty);
      expect((await db.notes.byId('n1'))!.deletedAt, isNull);
    });

    test('hoàn tác khôi phục đưa lại vào thùng rác lúc `now` bởi người đang dùng', () async {
      await db.notes.insert(note('n1'));
      await repo.undoRestore('n1');
      final n = await db.notes.byId('n1');
      expect(n!.deletedAt, now);
      expect(n.deletedBy, 'u1');
    });

    test('xóa vĩnh viễn gỡ hẳn ghi chú', () async {
      await db.notes.insert(note('n1'));
      await db.notes.softDelete('n1', by: 'u1', at: now);
      await repo.purge('n1');
      expect(await db.notes.byId('n1'), isNull);
    });

    test('thao tác trên id không tồn tại không ném lỗi', () async {
      await repo.restore('x');
      await repo.undoRestore('x');
      await repo.purge('x');
      expect(await repo.load(), isEmpty);
    });

    test('xóa vĩnh viễn chỉ áp dụng cho ghi chú đang ở thùng rác (không xóa nhầm ghi chú còn dùng)', () async {
      await db.notes.insert(note('n1'));
      await repo.purge('n1');
      expect(await db.notes.byId('n1'), isNotNull);
    });
  });
}

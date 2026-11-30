import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

void main() {
  group('thư mục', () {
    test('thêm, đọc (theo thứ tự thêm), sửa tên/màu, đếm ghi chú còn hoạt động', () async {
      final db = memoryDb();
      await db.folders.insert(folder('f2', name: 'Khách hàng', colorIndex: 4));
      await db.folders.insert(folder('f1', name: 'Họp hằng tuần'));
      await db.notes.insert(note('a', folderId: 'f1'));
      await db.notes.insert(note('b', folderId: 'f1'));
      await db.notes.insert(note('c', folderId: 'f1'));
      await db.notes.softDelete('c', by: 'u', at: t0); // ghi chú trong thùng rác không tính vào số đếm
      var all = await db.folders.all();
      expect(all.map((f) => f.id), ['f2', 'f1']);
      expect(all.firstWhere((f) => f.id == 'f1').count, 2);
      expect(all.firstWhere((f) => f.id == 'f2').count, 0);
      await db.folders.update('f1', name: 'Họp tuần', colorIndex: 6);
      all = await db.folders.all();
      final f1 = all.firstWhere((f) => f.id == 'f1');
      expect((f1.name, f1.colorIndex), ('Họp tuần', 6));
    });

    test('ghi chú tham chiếu thư mục không tồn tại bị từ chối (khóa ngoài)', () async {
      final db = memoryDb();
      await expectLater(db.notes.insert(note('n1', folderId: 'khong-co')), throwsA(anything));
      expect(await db.notes.byId('n1'), isNull, reason: 'giao dịch phải hoàn lại hoàn toàn');
      expect((await db.raw('select count(*) c from note_blocks')).first['c'], 0);
    });

    test('xóa thư mục: ghi chú không bị xóa mà về không thư mục', () async {
      final db = memoryDb();
      await db.folders.insert(folder('f1'));
      await db.notes.insert(note('n1', folderId: 'f1'));
      expect(await db.folders.delete('f1'), 1);
      expect((await db.notes.byId('n1'))!.doc.folderId, '');
      expect(await db.folders.delete('f1'), 0);
    });

    test('chuyển ghi chú vào thư mục không tồn tại bị từ chối', () async {
      final db = memoryDb();
      await db.notes.insert(note('n1'));
      await expectLater(db.notes.moveToFolder('n1', 'khong-co'), throwsA(anything));
      expect((await db.notes.byId('n1'))!.doc.folderId, '');
    });
  });

  group('thẻ', () {
    test('thêm, đọc, sửa, đếm ghi chú dùng thẻ (không tính ghi chú đã xóa)', () async {
      final db = memoryDb();
      await db.tags.insert(tag('t1', 'kế-hoạch', colorIndex: 2));
      await db.tags.insert(tag('t2', '設計'));
      await db.notes.insert(note('a', tagIds: ['t1']));
      await db.notes.insert(note('b', tagIds: ['t1', 't2']));
      await db.notes.insert(note('c', tagIds: ['t1']));
      await db.notes.softDelete('c', by: 'u', at: t0);
      var all = await db.tags.all();
      expect(all.map((t) => t.name), ['kế-hoạch', '設計']);
      expect(all.map((t) => t.count), [2, 1]);
      await db.tags.update('t1', name: 'ưu-tiên', colorIndex: 5);
      all = await db.tags.all();
      expect((all.first.name, all.first.colorIndex), ('ưu-tiên', 5));
    });

    test('tên thẻ là duy nhất; sửa thành tên đã có bị từ chối và không đổi gì', () async {
      final db = memoryDb();
      await db.tags.insert(tag('t1', 'a'));
      await db.tags.insert(tag('t2', 'b'));
      await expectLater(db.tags.insert(tag('t3', 'a')), throwsA(anything));
      await expectLater(db.tags.update('t2', name: 'a'), throwsA(anything));
      expect((await db.tags.all()).map((t) => t.name), ['a', 'b']);
    });

    test('gắn thẻ không tồn tại bị từ chối (khóa ngoài), ghi chú không đổi', () async {
      final db = memoryDb();
      await db.tags.insert(tag('t1', 'a'));
      await db.notes.insert(note('n1', tagIds: ['t1']));
      await expectLater(db.notes.setTags('n1', ['t1', 'khong-co']), throwsA(anything));
      expect((await db.notes.byId('n1'))!.tagIds, ['t1'], reason: 'setTags là một giao dịch');
      await expectLater(db.notes.insert(note('n2', tagIds: ['khong-co'])), throwsA(anything));
      expect(await db.notes.byId('n2'), isNull);
    });

    test('xóa thẻ gỡ khỏi mọi ghi chú nhưng ghi chú còn nguyên', () async {
      final db = memoryDb();
      await db.tags.insert(tag('t1', 'a'));
      await db.tags.insert(tag('t2', 'b'));
      await db.notes.insert(note('n1', tagIds: ['t1', 't2']));
      expect(await db.tags.delete('t1'), 1);
      expect((await db.notes.byId('n1'))!.tagIds, ['t2']);
      expect(await db.tags.delete('t1'), 0);
    });
  });
}

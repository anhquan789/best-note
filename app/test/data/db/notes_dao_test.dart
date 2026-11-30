import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

void main() {
  test('ghi rồi đọc lại đủ trường, khối giữ đúng thứ tự và Unicode (Việt, Nhật, emoji)', () async {
    final db = memoryDb();
    final blocks = [
      const DocBlock(id: 'b1', kind: DocBlockKind.heading, text: 'Mục tiêu 🎯'),
      const DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: '顧客インタビュー'),
      const DocBlock(id: 'b3', kind: DocBlockKind.task, text: 'Chốt phạm vi', done: true),
      const DocBlock(id: 'b4', kind: DocBlockKind.task, text: 'Phân công'),
    ];
    await db.folders.insert(folder('f1'));
    await db.tags.insert(tag('t1', 'kế-hoạch'));
    await db.notes.insert(note('n1', title: 'Họp kế hoạch quý 4', folderId: 'f1', blocks: blocks, pinned: true, colorIndex: 3, revision: 7, tagIds: ['t1']));
    final got = (await db.notes.byId('n1'))!;
    expect(got.doc.title, 'Họp kế hoạch quý 4');
    expect(got.doc.folderId, 'f1');
    expect(got.doc.revision, 7);
    expect(got.pinned, isTrue);
    expect(got.colorIndex, 3);
    expect(got.authorId, 'u1');
    expect(got.updatedAt, t0);
    expect(got.updatedAt.isUtc, isTrue);
    expect(got.tagIds, ['t1']);
    expect([for (final b in got.doc.blocks) (b.id, b.kind, b.text, b.done)], [for (final b in blocks) (b.id, b.kind, b.text, b.done)]);
  });

  test('byId không có thì null; insert trùng id ném lỗi, không mất bản cũ', () async {
    final db = memoryDb();
    expect(await db.notes.byId('x'), isNull);
    await db.notes.insert(note('n1', title: 'Bản đầu'));
    await expectLater(db.notes.insert(note('n1', title: 'Bản trùng')), throwsA(anything));
    expect((await db.notes.byId('n1'))!.doc.title, 'Bản đầu');
  });

  test('upsert thay toàn bộ khối và thẻ (không để khối cũ sót lại); chưa có thì thêm', () async {
    final db = memoryDb();
    await db.tags.insert(tag('t1', 'a'));
    await db.tags.insert(tag('t2', 'b'));
    await db.notes.upsert(note('n1', blocks: const [DocBlock(id: 'x1', kind: DocBlockKind.paragraph, text: 'một'), DocBlock(id: 'x2', kind: DocBlockKind.paragraph, text: 'hai')], tagIds: ['t1']));
    await db.notes.upsert(note('n1', title: 'Đã sửa', blocks: const [DocBlock(id: 'x3', kind: DocBlockKind.task, text: 'ba')], tagIds: ['t2'], revision: 2));
    final got = (await db.notes.byId('n1'))!;
    expect(got.doc.title, 'Đã sửa');
    expect(got.doc.blocks.map((b) => b.id), ['x3']);
    expect(got.tagIds, ['t2']);
    expect(got.doc.revision, 2);
    final rows = await db.raw('select count(*) c from note_blocks');
    expect(rows.first['c'], 1);
  });

  test('ghi chú không có khối vẫn ghi/đọc được', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1', blocks: const []));
    expect((await db.notes.byId('n1'))!.doc.blocks, isEmpty);
  });

  test('listActive: ghim trước, rồi sửa gần nhất trước, rồi theo id; không có ghi chú đã xóa', () async {
    final db = memoryDb();
    await db.notes.insert(note('a', updatedAt: t0));
    await db.notes.insert(note('b', updatedAt: t0.add(const Duration(hours: 1))));
    await db.notes.insert(note('c', pinned: true, updatedAt: t0.subtract(const Duration(days: 3))));
    await db.notes.insert(note('d', updatedAt: t0)); // trùng giờ với a: theo id
    await db.notes.insert(note('z', updatedAt: t0.add(const Duration(hours: 5))));
    await db.notes.softDelete('z', by: 'u2', at: t0);
    expect((await db.notes.listActive()).map((n) => n.id), ['c', 'b', 'a', 'd']);
  });

  test('ghim, chuyển thư mục, gắn thẻ', () async {
    final db = memoryDb();
    await db.folders.insert(folder('f1'));
    await db.folders.insert(folder('f2', name: 'Khách hàng'));
    await db.tags.insert(tag('t1', 'a'));
    await db.tags.insert(tag('t2', 'b'));
    await db.notes.insert(note('n1', folderId: 'f1'));
    await db.notes.setPinned('n1', true);
    await db.notes.moveToFolder('n1', 'f2');
    await db.notes.setTags('n1', ['t2', 't1']);
    var n = (await db.notes.byId('n1'))!;
    expect(n.pinned, true);
    expect(n.doc.folderId, 'f2');
    expect([...n.tagIds]..sort(), ['t1', 't2']);
    await db.notes.moveToFolder('n1', null);
    await db.notes.setTags('n1', []);
    await db.notes.setPinned('n1', false);
    n = (await db.notes.byId('n1'))!;
    expect(n.pinned, false);
    expect(n.doc.folderId, '');
    expect(n.tagIds, isEmpty);
  });

  test('thao tác trên id không tồn tại không ném và không tạo bản ghi', () async {
    final db = memoryDb();
    await db.notes.setPinned('x', true);
    await db.notes.moveToFolder('x', null);
    await db.notes.restore('x');
    await db.notes.softDelete('x', by: 'u1', at: t0);
    expect(await db.notes.byId('x'), isNull);
    expect(await db.notes.purge('x'), 0);
  });

  test('xóa mềm vào thùng rác rồi khôi phục; listTrashed xóa gần nhất trước', () async {
    final db = memoryDb();
    await db.notes.insert(note('a'));
    await db.notes.insert(note('b'));
    await db.notes.softDelete('a', by: 'u2', at: t0);
    await db.notes.softDelete('b', by: 'u3', at: t0.add(const Duration(days: 1)));
    expect((await db.notes.listActive()), isEmpty);
    final trash = await db.notes.listTrashed();
    expect(trash.map((n) => n.id), ['b', 'a']);
    expect(trash.first.deletedBy, 'u3');
    expect(trash.first.deletedAt, t0.add(const Duration(days: 1)));
    expect(trash.first.isTrashed, isTrue);
    await db.notes.restore('a');
    expect((await db.notes.listActive()).map((n) => n.id), ['a']);
    final a = (await db.notes.byId('a'))!;
    expect((a.deletedAt, a.deletedBy, a.isTrashed), (null, '', false));
  });

  test('purge xóa hẳn kèm khối và liên kết thẻ, thẻ vẫn còn', () async {
    final db = memoryDb();
    await db.tags.insert(tag('t1', 'a'));
    await db.notes.insert(note('n1', tagIds: ['t1']));
    expect(await db.notes.purge('n1'), 1);
    expect(await db.notes.byId('n1'), isNull);
    expect((await db.raw('select count(*) c from note_blocks')).first['c'], 0);
    expect((await db.raw('select count(*) c from note_tags')).first['c'], 0);
    expect((await db.tags.all()).length, 1);
  });

  test('purgeTrashedBefore: chỉ xóa ghi chú trong thùng rác có deletedAt TRƯỚC mốc (nghiêm ngặt)', () async {
    final db = memoryDb();
    for (final id in ['old', 'edge', 'new', 'live']) {
      await db.notes.insert(note(id));
    }
    final cutoff = t0;
    await db.notes.softDelete('old', by: 'u', at: cutoff.subtract(const Duration(seconds: 1)));
    await db.notes.softDelete('edge', by: 'u', at: cutoff);
    await db.notes.softDelete('new', by: 'u', at: cutoff.add(const Duration(seconds: 1)));
    expect(await db.notes.purgeTrashedBefore(cutoff), 1);
    expect(await db.notes.byId('old'), isNull);
    expect(await db.notes.byId('edge'), isNotNull);
    expect(await db.notes.byId('new'), isNotNull);
    expect(await db.notes.byId('live'), isNotNull);
  });
}

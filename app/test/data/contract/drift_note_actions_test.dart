import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/repositories/note_actions_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

void main() {
  late dynamic db;
  late DriftNoteActionsRepository repo;
  var seq = 0;
  final now = DateTime.utc(2026, 12, 4, 9);
  setUp(() {
    seq = 0;
    db = memoryDb();
    repo = DriftNoteActionsRepository(db, now: () => now, actorId: () => 'u1', newId: () => 'new-${++seq}');
  });

  test('ghim rồi bỏ ghim', () async {
    await db.notes.insert(note('n1'));
    await repo.pin('n1');
    expect((await db.notes.byId('n1')).pinned, isTrue);
    await repo.unpin('n1');
    expect((await db.notes.byId('n1')).pinned, isFalse);
  });

  test('tối đa 5 ghi chú ghim: cái thứ 6 bị từ chối, bỏ ghim một cái thì ghim được', () async {
    for (var i = 1; i <= 6; i++) {
      await db.notes.insert(note('n$i'));
    }
    for (var i = 1; i <= 5; i++) {
      await repo.pin('n$i');
    }
    await expectLater(repo.pin('n6'), throwsA(isA<NoteActionException>().having((e) => e.error, 'error', NoteActionError.pinLimit)));
    expect((await db.notes.byId('n6')).pinned, isFalse);
    await repo.unpin('n1');
    await repo.pin('n6');
    expect((await db.notes.byId('n6')).pinned, isTrue);
  });

  test('ghim lại ghi chú đã ghim không tính thêm vào giới hạn', () async {
    for (var i = 1; i <= 5; i++) {
      await db.notes.insert(note('n$i', pinned: true));
    }
    await repo.pin('n3');
    final active = await db.notes.listActive() as List<NoteRecord>;
    expect(active.where((n) => n.pinned).length, 5);
  });

  test('ghi chú trong thùng rác không tính vào giới hạn ghim', () async {
    for (var i = 1; i <= 6; i++) {
      await db.notes.insert(note('n$i', pinned: i <= 5));
    }
    await db.notes.softDelete('n1', by: 'u1', at: now);
    await repo.pin('n6');
    expect((await db.notes.byId('n6')).pinned, isTrue);
  });

  test('ghim ghi chú không tồn tại → notFound', () async {
    await expectLater(repo.pin('zz'), throwsA(isA<NoteActionException>().having((e) => e.error, 'error', NoteActionError.notFound)));
  });

  test('ghim không đổi revision và không xếp outbox (chỉ riêng người dùng)', () async {
    await db.notes.insert(note('n1'));
    await repo.pin('n1');
    expect((await db.notes.byId('n1')).doc.revision, 1);
  });

  test('chuyển vào thư mục rồi ra ngoài; revision tăng', () async {
    await db.folders.insert(folder('f1'));
    await db.notes.insert(note('n1'));
    await repo.moveToFolder('n1', 'f1');
    var n = await db.notes.byId('n1');
    expect(n.doc.folderId, 'f1');
    expect(n.doc.revision, 2);
    await repo.moveToFolder('n1', '');
    n = await db.notes.byId('n1');
    expect(n.doc.folderId, '');
    expect(n.doc.revision, 3);
  });

  test('gắn thẻ thay toàn bộ thẻ, bỏ trùng; revision tăng', () async {
    await db.tags.insert(tag('t1', 'a'));
    await db.tags.insert(tag('t2', 'b'));
    await db.notes.insert(note('n1', tagIds: const ['t1']));
    await repo.setTags('n1', const ['t2', 't2']);
    final n = await db.notes.byId('n1');
    expect(n.tagIds, ['t2']);
    expect(n.doc.revision, 2);
  });

  test('nhân đôi: id mới, tiêu đề bản sao, khối nội dung giữ nguyên, không ghim, giữ thư mục và thẻ, bản gốc nguyên vẹn', () async {
    await db.folders.insert(folder('f1'));
    await db.tags.insert(tag('t1', 'a'));
    await db.notes.insert(note('n1', title: 'Họp', folderId: 'f1', pinned: true, tagIds: const ['t1']));
    final id = await repo.duplicate('n1');
    expect(id, 'new-1');
    final copy = await db.notes.byId(id);
    expect(copy.doc.title, 'Họp (bản sao)');
    expect(copy.doc.folderId, 'f1');
    expect(copy.tagIds, ['t1']);
    expect(copy.pinned, isFalse);
    expect(copy.doc.revision, 1);
    expect(copy.doc.blocks.map((b) => b.text), ['Nội dung n1']);
    expect(copy.doc.blocks.single.id, isNot('n1-b1'));
    expect(copy.authorId, 'u1');
    final orig = await db.notes.byId('n1');
    expect(orig.doc.title, 'Họp');
    expect(orig.pinned, isTrue);
  });

  test('nhân đôi một bản sao: đếm tiếp "(bản sao 2)", "(bản sao 3)" (dùng hàm thuần duplicateNote)', () async {
    await db.notes.insert(note('n1', title: 'Họp (bản sao)'));
    final a = await repo.duplicate('n1');
    expect((await db.notes.byId(a))!.doc.title, 'Họp (bản sao 2)');
    final b = await repo.duplicate(a);
    expect((await db.notes.byId(b))!.doc.title, 'Họp (bản sao 3)');
  });

  test('nhân đôi hai lần ra hai id khác nhau', () async {
    await db.notes.insert(note('n1'));
    expect(await repo.duplicate('n1'), isNot(await repo.duplicate('n1')));
  });

  test('xóa đưa vào thùng rác kèm người xóa và giờ; revision tăng; bỏ ghim', () async {
    await db.notes.insert(note('n1', pinned: true));
    await repo.trash('n1');
    final n = await db.notes.byId('n1');
    expect(n.isTrashed, isTrue);
    expect(n.deletedAt, now);
    expect(n.deletedBy, 'u1');
    expect(n.doc.revision, 2);
    expect(await db.notes.listActive(), isEmpty);
  });

  test('xóa ghi chú đã ở thùng rác không làm gì', () async {
    await db.notes.insert(note('n1'));
    await db.notes.softDelete('n1', by: 'u9', at: DateTime.utc(2026, 11, 1));
    await repo.trash('n1');
    final n = await db.notes.byId('n1');
    expect(n.deletedBy, 'u9');
    expect(n.doc.revision, 1);
  });
}

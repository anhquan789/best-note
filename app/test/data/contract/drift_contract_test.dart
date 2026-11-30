import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'folders_contract.dart';
import 'tags_contract.dart';

void main() {
  foldersContract('Drift', () => DriftFoldersRepository(memoryDb(), now: () => t0, actorId: () => 'u1'));
  tagsContract('Drift', () => DriftTagsRepository(memoryDb()));

  group('Drift: ràng buộc dữ liệu thật', () {
    test('xóa thư mục, ghi chú chuyển ra "không thư mục"', () async {
      final db = memoryDb();
      final repo = DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1');
      final f = await repo.create('A', 0);
      await db.notes.insert(note('n1', folderId: f.id));
      await repo.delete(f.id, notesToTrash: false);
      final n = await db.notes.byId('n1');
      expect(n!.doc.folderId, '');
      expect(n.deletedAt, isNull);
    });

    test('xóa thư mục với notesToTrash: ghi chú vào thùng rác lúc `now`', () async {
      final db = memoryDb();
      final repo = DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1');
      final f = await repo.create('A', 0);
      await db.notes.insert(note('n1', folderId: f.id));
      await DriftFoldersRepository(db, now: () => t0, actorId: () => 'u9').delete(f.id, notesToTrash: true);
      final n = await db.notes.byId('n1');
      expect(n!.deletedAt, t0);
      expect(n.deletedBy, 'u9', reason: 'khớp NotesDao.softDelete: ghi cả người xóa');
    });

    test('count của thư mục không tính ghi chú trong thùng rác', () async {
      final db = memoryDb();
      final repo = DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1');
      final f = await repo.create('A', 0);
      await db.notes.insert(note('n1', folderId: f.id));
      await db.notes.insert(note('n2', folderId: f.id));
      await db.notes.softDelete('n2', by: 'u1', at: t0);
      expect((await repo.load()).single.count, 1);
    });

    test('gộp thẻ chuyển ghi chú sang thẻ đích, không nhân đôi', () async {
      final db = memoryDb();
      final repo = DriftTagsRepository(db);
      final a = await repo.create('a', 0);
      final b = await repo.create('b', 1);
      await db.notes.insert(note('n1', tagIds: [a.id]));
      await db.notes.insert(note('n2', tagIds: [a.id, b.id]));
      await repo.merge(a.id, b.id);
      expect((await db.notes.byId('n1'))!.tagIds, [b.id]);
      expect((await db.notes.byId('n2'))!.tagIds, [b.id]);
      expect((await repo.load()).single.count, 2);
    });

    test('xóa thẻ gỡ khỏi ghi chú', () async {
      final db = memoryDb();
      final repo = DriftTagsRepository(db);
      final a = await repo.create('a', 0);
      await db.notes.insert(note('n1', tagIds: [a.id]));
      await repo.delete(a.id);
      expect((await db.notes.byId('n1'))!.tagIds, isEmpty);
    });
  });
}

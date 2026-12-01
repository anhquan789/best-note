import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'documents_contract.dart';

void main() {
  var seq = 0;
  DriftNoteDocumentsRepository make(dynamic db) => DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'id-${seq++}');

  documentsContract('Drift', () => make(memoryDb()));

  group('Drift Documents: dữ liệu thật', () {
    test('tải ghi chú không tồn tại ném lỗi thường (không phải noAccess, không phải xung đột)', () async {
      final repo = make(memoryDb());
      try {
        await repo.load('khong-co');
        fail('phải ném DocumentException');
      } on DocumentException catch (e) {
        expect(e.isConflict, isFalse);
        expect(e.noAccess, isFalse);
      }
    });

    test('lưu ghi chú không tồn tại ném lỗi thường, không tự tạo', () async {
      final db = memoryDb();
      final repo = make(db);
      await expectLater(repo.save(const NoteDocument(id: 'khong-co', title: 'x', blocks: [], revision: 1)), throwsA(isA<DocumentException>().having((e) => e.isConflict, 'isConflict', false)));
      expect(await db.notes.byId('khong-co'), isNull);
    });

    test('tạo ghi `updatedAt` = now và tác giả = người đang dùng', () async {
      final db = memoryDb();
      final repo = make(db);
      final d = await repo.create(const NoteDocument(id: 'n1', title: 'x', blocks: []));
      final rec = (await db.notes.byId(d.id))!;
      expect(rec.updatedAt, t0);
      expect(rec.authorId, 'u1');
    });

    test('lưu giữ nguyên ghim, màu, thẻ, tác giả, trạng thái thùng rác; cập nhật `updatedAt`', () async {
      final db = memoryDb();
      await db.notes.insert(note('n1', pinned: true, colorIndex: 3, tagIds: [], updatedAt: DateTime.utc(2020)));
      final later = DateTime.utc(2026, 11, 20);
      final repo = DriftNoteDocumentsRepository(db, now: () => later, actorId: () => 'u9', newId: () => 'z');
      final cur = await repo.load('n1');
      await repo.save(cur.copyWith(title: 'Mới'));
      final rec = (await db.notes.byId('n1'))!;
      expect(rec.doc.title, 'Mới');
      expect(rec.pinned, isTrue);
      expect(rec.colorIndex, 3);
      expect(rec.authorId, 'u1', reason: 'tác giả gốc không đổi khi người khác sửa');
      expect(rec.updatedAt, later);
    });

    test('thư mục được lưu khi thư mục tồn tại; thư mục không tồn tại bị khóa ngoài từ chối', () async {
      final db = memoryDb();
      final repo = make(db);
      await db.folders.insert(folder('f1'));
      await repo.create(const NoteDocument(id: 'n1', title: 'x', folderId: 'f1', blocks: []));
      expect((await repo.load('n1')).folderId, 'f1');
      await expectLater(repo.create(const NoteDocument(id: 'n2', title: 'x', folderId: 'khong-co', blocks: [])), throwsA(anything));
      expect(await db.notes.byId('n2'), isNull, reason: 'giao dịch hoàn tác, không để lại ghi chú nửa vời');
    });

    test('discard xóa hẳn ghi chú (dùng cho ghi chú mới còn trống)', () async {
      final db = memoryDb();
      final repo = make(db);
      final d = await repo.create(const NoteDocument(id: 'n1', title: '', blocks: []));
      await repo.discard(d.id);
      expect(await db.notes.byId('n1'), isNull);
    });
  });
}

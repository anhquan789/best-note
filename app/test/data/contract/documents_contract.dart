import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _blocks = [
  DocBlock(id: 'b1', kind: DocBlockKind.heading, text: 'Mục tiêu'),
  DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Ra bản beta.'),
  DocBlock(id: 'b3', kind: DocBlockKind.task, text: 'Chốt phạm vi', done: true),
  DocBlock(id: 'b4', kind: DocBlockKind.task, text: 'Phân công'),
];

NoteDocument _draft({String id = '', String title = 'Họp', String folderId = ''}) => NoteDocument(id: id, title: title, folderId: folderId, blocks: _blocks);

List<(String, DocBlockKind, String, bool)> _flat(NoteDocument d) => [for (final b in d.blocks) (b.id, b.kind, b.text, b.done)];

/// Hợp đồng chung của NoteDocumentsRepository. [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void documentsContract(String label, NoteDocumentsRepository Function() factory) {
  group('NoteDocumentsRepository hợp đồng ($label)', () {
    late NoteDocumentsRepository repo;
    setUp(() => repo = factory());

    test('tạo với id rỗng: cấp id mới khác nhau, revision 1, load lại đúng nội dung và thứ tự khối', () async {
      final a = await repo.create(_draft());
      final b = await repo.create(_draft(title: 'Khác'));
      expect(a.id, isNotEmpty);
      expect(a.id, isNot(b.id));
      expect(a.revision, 1);
      final loaded = await repo.load(a.id);
      expect(loaded.title, 'Họp');
      expect(_flat(loaded), _flat(_draft()));
      expect(loaded.revision, 1);
    });

    test('tạo với id do máy khách sinh thì dùng đúng id đó và lưu thư mục', () async {
      final a = await repo.create(_draft(id: 'client-1', folderId: 'f1'));
      expect(a.id, 'client-1');
      final loaded = await repo.load('client-1');
      expect(loaded.folderId, 'f1');
    });

    test('gửi lại create cùng id sau khi đã sửa: không ghi đè, trả bản đang lưu (revision 2)', () async {
      final d = _draft(id: 'client-1', title: 'Gốc');
      final v1 = await repo.create(d);
      final v2 = await repo.save(v1.copyWith(title: 'Đã sửa'));
      expect(v2.revision, 2);
      final replay = await repo.create(d);
      expect(replay.title, 'Đã sửa');
      expect(replay.revision, 2);
      expect((await repo.load('client-1')).title, 'Đã sửa');
    });

    test('lưu: revision tăng đơn điệu và nội dung mới được lưu đủ (khối, trạng thái xong)', () async {
      var cur = await repo.create(_draft());
      final revs = [cur.revision];
      for (var i = 0; i < 3; i++) {
        cur = await repo.save(cur.copyWith(title: 'Lần $i', blocks: [..._blocks, DocBlock(id: 'x$i', kind: DocBlockKind.paragraph, text: 'thêm $i')]));
        revs.add(cur.revision);
      }
      expect([for (var i = 1; i < revs.length; i++) revs[i] > revs[i - 1]], everyElement(isTrue));
      final loaded = await repo.load(cur.id);
      expect(loaded.title, 'Lần 2');
      expect(loaded.blocks.length, _blocks.length + 1);
      expect(loaded.revision, cur.revision);
    });

    test('lưu với revision cũ ném xung đột kèm bản hiện có và không ghi đè', () async {
      final v1 = await repo.create(_draft(title: 'V1'));
      final v2 = await repo.save(v1.copyWith(title: 'V2'));
      try {
        await repo.save(v1.copyWith(title: 'Ghi đè'));
        fail('phải ném DocumentException.conflict');
      } on DocumentException catch (e) {
        expect(e.isConflict, isTrue);
        expect(e.remote!.title, 'V2');
        expect(e.remote!.revision, v2.revision);
      }
      expect((await repo.load(v1.id)).title, 'V2');
    });

    test('bỏ ghi chú (discard) không ném lỗi kể cả khi id không tồn tại', () async {
      final a = await repo.create(_draft());
      await repo.discard(a.id);
      await repo.discard('khong-co');
    });
  });
}

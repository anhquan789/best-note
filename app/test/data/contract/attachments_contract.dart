import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/repositories/attachments_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hợp đồng chung của AttachmentsRepository: bản giả và bản Drift phải cư xử giống nhau.
/// [factory] trả về repository RỖNG; ghi chú `n1` và `n2` phải tồn tại.
void attachmentsContract(String label, Future<AttachmentsRepository> Function() factory) {
  group('AttachmentsRepository hợp đồng ($label)', () {
    late AttachmentsRepository repo;
    setUp(() async => repo = await factory());

    Matcher problem(AttachmentProblem p) => throwsA(isA<AttachmentException>().having((e) => e.problem, 'problem', p));

    test('ban đầu rỗng', () async => expect(await repo.list('n1'), isEmpty));

    test('thêm: trả về tệp có id, đúng tên/cỡ, trạng thái chờ tải lên, người thêm và giờ thêm', () async {
      final a = await repo.add('n1', name: 'Bao-gia.pdf', sizeBytes: 2400000);
      expect(a.id, isNotEmpty);
      expect((a.noteId, a.name, a.sizeBytes), ('n1', 'Bao-gia.pdf', 2400000));
      expect(a.status, AttachmentStatus.local);
      expect(a.addedBy, isNotEmpty);
      expect((await repo.list('n1')).single.id, a.id);
    });

    test('list giữ thứ tự thêm và tách theo ghi chú', () async {
      await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      await repo.add('n2', name: 'x.pdf', sizeBytes: 10);
      await repo.add('n1', name: 'b.pdf', sizeBytes: 10);
      expect((await repo.list('n1')).map((e) => e.name), ['a.pdf', 'b.pdf']);
      expect((await repo.list('n2')).map((e) => e.name), ['x.pdf']);
    });

    test('mỗi tệp một id khác nhau', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      final b = await repo.add('n1', name: 'b.pdf', sizeBytes: 10);
      expect(a.id, isNot(b.id));
    });

    test('tên được làm sạch (bỏ đường dẫn) và đổi tên nếu trùng trong cùng ghi chú', () async {
      final a = await repo.add('n1', name: '/tmp/x/Bao-gia.pdf', sizeBytes: 10);
      expect(a.name, 'Bao-gia.pdf');
      final b = await repo.add('n1', name: 'bao-gia.PDF', sizeBytes: 10);
      expect(b.name, 'bao-gia (2).PDF');
      final c = await repo.add('n2', name: 'Bao-gia.pdf', sizeBytes: 10);
      expect(c.name, 'Bao-gia.pdf', reason: 'ghi chú khác: không đổi tên');
    });

    test('tiếng Nhật và tiếng Việt có dấu được giữ nguyên', () async {
      expect((await repo.add('n1', name: '議事録_10月.docx', sizeBytes: 180000)).name, '議事録_10月.docx');
      expect((await repo.add('n1', name: 'Hợp-đồng.pdf', sizeBytes: 10)).name, 'Hợp-đồng.pdf');
    });

    test('tệp không hợp lệ bị từ chối với đúng lý do và không lưu gì', () async {
      await expectLater(repo.add('n1', name: 'installer.exe', sizeBytes: 10), problem(AttachmentProblem.typeNotAllowed));
      await expectLater(repo.add('n1', name: 'a.pdf', sizeBytes: attachmentMaxBytes + 1), problem(AttachmentProblem.tooLarge));
      await expectLater(repo.add('n1', name: 'a.pdf', sizeBytes: 0), problem(AttachmentProblem.empty));
      await expectLater(repo.add('n1', name: 'a:b.pdf', sizeBytes: 10), problem(AttachmentProblem.badName));
      expect(await repo.list('n1'), isEmpty);
    });

    test('gỡ tệp: chỉ tệp đó mất; gỡ lại hoặc gỡ tệp lạ không lỗi', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      final b = await repo.add('n1', name: 'b.pdf', sizeBytes: 10);
      await repo.remove(a.id);
      expect((await repo.list('n1')).map((e) => e.id), [b.id]);
      await repo.remove(a.id);
      await repo.remove('khong-co');
      expect((await repo.list('n1')).length, 1);
    });

    test('tên đã gỡ dùng lại được (không đổi tên)', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      await repo.remove(a.id);
      expect((await repo.add('n1', name: 'a.pdf', sizeBytes: 10)).name, 'a.pdf');
    });

    test('thất bại rồi thử lại: failed → local; thử lại tệp không thất bại thì không đổi', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      await repo.retry(a.id);
      expect((await repo.list('n1')).single.status, AttachmentStatus.local);
      await repo.markFailed(a.id);
      expect((await repo.list('n1')).single.status, AttachmentStatus.failed);
      await repo.retry(a.id);
      expect((await repo.list('n1')).single.status, AttachmentStatus.local);
    });

    test('markFailed/retry tệp lạ không lỗi', () async {
      await repo.markFailed('khong-co');
      await repo.retry('khong-co');
    });
  });
}

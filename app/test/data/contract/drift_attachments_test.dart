import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_attachments_repository.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'attachments_contract.dart';

DriftAttachmentsRepository drift(AppDatabase db, {OutboxRecorder? outbox}) {
  var n = 0;
  return DriftAttachmentsRepository(db, now: () => DateTime.utc(2026, 12, 4, 6, 45).add(Duration(seconds: n)), actorId: () => 'u1', newId: () => 'att-${++n}', outbox: outbox);
}

void main() {
  attachmentsContract('Fake', () async => FakeAttachmentsRepository(seed: false));
  attachmentsContract('Drift', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1'));
    await db.notes.insert(note('n2'));
    return drift(db);
  });

  group('Drift riêng', () {
    late AppDatabase db;
    var ops = 0;
    late OutboxRecorder rec;
    late DriftAttachmentsRepository repo;
    setUp(() async {
      ops = 0;
      db = memoryDb();
      rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${ops++}', localOnly: const {});
      await db.notes.insert(note('n1'));
      await db.notes.insert(note('n2'));
      repo = drift(db, outbox: rec);
    });

    test('thêm xếp một thao tác create vào outbox với tên, cỡ, ghi chú', () async {
      final a = await repo.add('n1', name: 'Bao-gia.pdf', sizeBytes: 2400000);
      final q = await db.outbox.byStatus(OutboxStatus.pending);
      expect(q.single.entity, 'attachment');
      expect(q.single.entityId, a.id);
      expect(q.single.kind, OutboxKind.create);
      expect(q.single.payload, allOf(contains('Bao-gia.pdf'), contains('2400000'), contains('n1')));
    });

    test('tệp không hợp lệ không xếp gì vào outbox', () async {
      await expectLater(repo.add('n1', name: 'x.exe', sizeBytes: 10), throwsA(isA<Object>()));
      expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
    });

    test('gỡ tệp chưa gửi: hủy luôn thao tác create trong hàng đợi, không gửi gì', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      await repo.remove(a.id);
      expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
    });

    test('gỡ tệp đã gửi: xếp thao tác delete', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      await db.outbox.removeForEntity('attachment', a.id); // coi như đã gửi xong
      await repo.remove(a.id);
      final q = await db.outbox.byStatus(OutboxStatus.pending);
      expect((q.single.kind, q.single.entityId), (OutboxKind.delete, a.id));
    });

    test('xóa hẳn ghi chú kéo theo tệp đính kèm (khóa ngoài)', () async {
      await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      await repo.add('n2', name: 'b.pdf', sizeBytes: 10);
      await db.notes.purge('n1');
      expect(await repo.list('n1'), isEmpty);
      expect((await repo.list('n2')).length, 1);
    });

    test('tệp thất bại ở lại sau khi mở lại danh sách và giữ nguyên tên/cỡ', () async {
      final a = await repo.add('n1', name: '議事録.docx', sizeBytes: 180000);
      await repo.markFailed(a.id);
      final l = (await repo.list('n1')).single;
      expect((l.name, l.sizeBytes, l.status.name), ('議事録.docx', 180000, 'failed'));
    });

    test('lưu đường dẫn tệp cục bộ nếu có', () async {
      final a = await repo.add('n1', name: 'a.pdf', sizeBytes: 10, localPath: '/data/att/a.pdf');
      expect((await repo.list('n1')).single.localPath, '/data/att/a.pdf');
      expect(a.localPath, '/data/att/a.pdf');
    });
  });
}

import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_attachments_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/storage/local_files.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Ghi lại các lần xóa tệp (không động vào ổ đĩa).
class _Files {
  final removed = <String>[];
  var calls = 0;
  Future<void> call(List<String> paths) async {
    calls++;
    removed.addAll(paths);
  }
}

/// Ném lỗi khi xếp thao tác của `attachment` (để kiểm giao dịch hoàn tác).
class _FailOnAttachment extends OutboxRecorder {
  _FailOnAttachment(super.db) : super(now: () => t0, newOpId: () => 'bad-${DateTime.now().microsecondsSinceEpoch}');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) {
    if (entity == 'attachment') throw StateError('hỏng giữa chừng');
    return super.record(entity: entity, entityId: entityId, kind: kind, payload: payload, baseRevision: baseRevision);
  }
}

NoteAttachment att(String id, String note, String path) => NoteAttachment(id: id, noteId: note, name: '$id.pdf', sizeBytes: 10, addedBy: 'u1', addedAt: DateTime.utc(2026, 12, 4), localPath: path);

/// Xóa vĩnh viễn ghi chú phải xóa luôn đính kèm: hàng dữ liệu, thao tác outbox và tệp cục bộ (xem docs/features/attachments).
void main() {
  late AppDatabase db;
  late OutboxRecorder rec;
  late _Files files;
  late DriftTrashRepository trash;
  var ops = 0;

  Future<void> trashed(String id) => db.notes.softDelete(id, by: 'u1', at: DateTime.utc(2026, 11, 1));

  setUp(() async {
    ops = 0;
    db = memoryDb();
    files = _Files();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${ops++}', localOnly: const {});
    trash = DriftTrashRepository(db, now: () => t0, actorId: () => 'u1', outbox: rec, removeFiles: files.call);
    await db.notes.insert(note('n1'));
    await db.notes.insert(note('n2'));
    await db.attachments.insert(att('a1', 'n1', '/data/a1.pdf'));
    await db.attachments.insert(att('a2', 'n1', ''));
    await db.attachments.insert(att('a3', 'n2', '/data/a3.pdf'));
  });

  group('xóa vĩnh viễn từ thùng rác', () {
    test('gỡ hàng đính kèm của ghi chú và xóa tệp cục bộ (bỏ đường dẫn rỗng); ghi chú khác không đụng tới', () async {
      await trashed('n1');
      await trash.purge('n1');
      expect(await db.attachments.forNote('n1'), isEmpty);
      expect(files.removed, ['/data/a1.pdf']);
      expect((await db.attachments.forNote('n2')).single.id, 'a3');
    });

    test('đính kèm chưa gửi (thao tác tạo còn trong outbox): hủy hàng đợi, không xếp thao tác xóa thừa', () async {
      final repo = DriftAttachmentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'x1', outbox: rec);
      await repo.add('n1', name: 'moi.pdf', sizeBytes: 10, localPath: '/data/moi.pdf');
      await trashed('n1');
      await trash.purge('n1');
      // a1, a2 chèn thẳng vào DB nên coi như đã gửi (có thao tác xóa); riêng `x1` còn thao tác tạo chưa gửi thì không để lại gì.
      final x1 = [for (final o in await db.outbox.byStatus(OutboxStatus.pending)) if (o.entity == 'attachment' && o.entityId == 'x1') o.kind];
      expect(x1, isEmpty);
    });

    test('đính kèm đã gửi lên máy chủ: xếp thao tác xóa `attachment` vào outbox (cùng giao dịch)', () async {
      final repo = DriftAttachmentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'x1', outbox: rec);
      final sent = await repo.add('n1', name: 'daGui.pdf', sizeBytes: 10);
      await db.outbox.removeForEntity('attachment', sent.id); // coi như đã gửi xong
      await trashed('n1');
      await trash.purge('n1');
      final q = [for (final o in await db.outbox.byStatus(OutboxStatus.pending)) if (o.entity == 'attachment') (o.kind, o.entityId)];
      expect(q.toSet(), {(OutboxKind.delete, sent.id), (OutboxKind.delete, 'a1'), (OutboxKind.delete, 'a2')});
      expect(q.length, 3, reason: 'mỗi đính kèm một thao tác xóa, không trùng');
    });

    test('khôi phục từ thùng rác (trước khi xóa vĩnh viễn) giữ nguyên đính kèm và không xóa tệp', () async {
      await trashed('n1');
      await trash.restore('n1');
      expect((await db.attachments.forNote('n1')).map((a) => a.id), ['a1', 'a2']);
      expect(files.calls, 0);
    });

    test('ghi chú còn dùng (không ở thùng rác): purge không làm gì, đính kèm và tệp còn nguyên', () async {
      await trash.purge('n1');
      expect(await db.attachments.forNote('n1'), hasLength(2));
      expect(files.calls, 0);
    });

    test('tệp được ghi chú khác dùng chung đường dẫn thì giữ lại', () async {
      await db.attachments.insert(att('a4', 'n2', '/data/a1.pdf'));
      await trashed('n1');
      await trash.purge('n1');
      expect(files.removed, isEmpty, reason: '/data/a1.pdf vẫn còn đính kèm a4 của n2');
      await trashed('n2');
      await trash.purge('n2');
      expect(files.removed.toSet(), {'/data/a1.pdf', '/data/a3.pdf'});
    });

    test('lỗi giữa chừng: ghi chú, đính kèm, outbox còn nguyên và không xóa tệp (cùng giao dịch)', () async {
      final bad = DriftTrashRepository(db, now: () => t0, actorId: () => 'u1', outbox: _FailOnAttachment(db), removeFiles: files.call);
      final repo = DriftAttachmentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'x1', outbox: rec);
      final sent = await repo.add('n1', name: 'daGui.pdf', sizeBytes: 10);
      await db.outbox.removeForEntity('attachment', sent.id);
      await trashed('n1');
      await expectLater(bad.purge('n1'), throwsStateError);
      expect(await db.notes.byId('n1'), isNotNull);
      expect(await db.attachments.forNote('n1'), hasLength(3));
      expect(files.calls, 0);
    });

    test('xóa tệp thất bại không làm hỏng việc xóa ghi chú (dữ liệu đã xóa, chỉ còn tệp mồ côi)', () async {
      final t = DriftTrashRepository(db, now: () => t0, actorId: () => 'u1', outbox: rec, removeFiles: (_) async => throw const FileSystemException('không xóa được'));
      await trashed('n1');
      await t.purge('n1');
      expect(await db.notes.byId('n1'), isNull);
      expect(await db.attachments.forNote('n1'), isEmpty);
    });

    test('không có removeFiles (bản giả/thử nghiệm): vẫn gỡ dữ liệu, không lỗi', () async {
      final t = DriftTrashRepository(db, now: () => t0, actorId: () => 'u1', outbox: rec);
      await trashed('n1');
      await t.purge('n1');
      expect(await db.attachments.forNote('n1'), isEmpty);
    });

    test('dọn thùng rác nhiều ghi chú: mỗi ghi chú gỡ đính kèm và tệp của mình', () async {
      await trashed('n1');
      await trashed('n2');
      await trash.purge('n1');
      await trash.purge('n2');
      expect(files.removed.toSet(), {'/data/a1.pdf', '/data/a3.pdf'});
      expect(await db.raw('select * from note_attachments'), isEmpty);
    });
  });

  group('bỏ ghi chú theo đường khác', () {
    test('bỏ bản nháp ghi chú (discard của kho tài liệu) cũng xóa đính kèm và tệp', () async {
      final docs = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'z', outbox: rec, removeFiles: files.call);
      await docs.discard('n1');
      expect(await db.attachments.forNote('n1'), isEmpty);
      expect(files.removed, ['/data/a1.pdf']);
    });

    test('bỏ thay đổi bị từ chối của ghi chú không còn trên máy chủ (RejectedResolver.discard) xóa đính kèm và tệp', () async {
      await db.outbox.enqueue(OutboxOp(opId: 'r1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
      await db.outbox.markRejected('r1', reason: 'note_purged');
      final resolver = RejectedResolver(db, recorder: rec, now: () => t0, newId: () => 'new', removeFiles: files.call);
      await resolver.discard('r1');
      expect(await db.notes.byId('n1'), isNull);
      expect(await db.attachments.forNote('n1'), isEmpty);
      expect(files.removed, ['/data/a1.pdf']);
    });
  });

  group('bỏ lần sửa của ghi chú còn trên máy chủ (Q400)', () {
    test('đính kèm và tệp chỉ có trên máy được giữ', () async {
      await db.outbox.enqueue(OutboxOp(opId: 'r2', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
      await db.outbox.markRejected('r2', reason: 'permission_denied');
      await RejectedResolver(db, recorder: rec, now: () => t0, newId: () => 'new', removeFiles: files.call).discard('r2');
      expect(await db.notes.byId('n1'), isNotNull);
      expect((await db.attachments.forNote('n1')).map((a) => a.id).toSet(), {'a1', 'a2'});
      expect(files.removed, isEmpty);
    });
  });

  group('deleteLocalFiles (ổ đĩa thật)', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('att_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
    });

    test('xóa tệp tồn tại, bỏ qua đường dẫn rỗng và tệp không có, không ném lỗi', () async {
      final f = File('${dir.path}/a.txt')..writeAsStringSync('x');
      await deleteLocalFiles([f.path, '', '${dir.path}/khong-co.txt']);
      expect(f.existsSync(), isFalse);
    });

    test('không bao giờ xóa thư mục (kể cả khi đường dẫn trỏ tới thư mục có tệp bên trong)', () async {
      final sub = Directory('${dir.path}/sub')..createSync();
      final inner = File('${sub.path}/b.txt')..writeAsStringSync('x');
      await deleteLocalFiles([sub.path]);
      expect(sub.existsSync(), isTrue);
      expect(inner.existsSync(), isTrue);
    });

    test('một tệp lỗi không chặn các tệp còn lại', () async {
      final ok = File('${dir.path}/ok.txt')..writeAsStringSync('x');
      await deleteLocalFiles(['\u0000bad', ok.path]);
      expect(ok.existsSync(), isFalse);
    });
  });
}

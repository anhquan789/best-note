import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

final _t0 = DateTime.utc(2026, 5, 1);
const _note = NoteDocument(id: 'n1', title: 'Kế hoạch quý', revision: 3, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Chữ tôi đã gõ')]);

class _BrokenRecorder extends OutboxRecorder {
  _BrokenRecorder(super.db) : super(now: () => _t0, newOpId: () => 'x');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async => throw StateError('đầy đĩa');
}

void main() {
  late AppDatabase db;
  late OutboxRecorder recorder;
  late List<String> removed;
  var ops = 0;

  setUp(() {
    db = memoryDb();
    removed = [];
    // Hàng đợi ghi cả đính kèm (mặc định đính kèm chỉ ở máy) để kiểm hàng đợi trỏ đúng ghi chú.
    recorder = OutboxRecorder(db, now: () => _t0, newOpId: () => 'op${++ops}', localOnly: const {});
  });

  RejectedResolver resolver({OutboxRecorder? rec}) =>
      RejectedResolver(db, recorder: rec ?? recorder, now: () => _t0, newId: () => 'moi', removeFiles: (paths) async => removed.addAll(paths));

  NoteAttachment file(String id) =>
      NoteAttachment(id: id, noteId: 'n1', name: '$id.pdf', sizeBytes: 9, addedBy: 'u1', addedAt: _t0, status: AttachmentStatus.values.first, localPath: '/tmp/$id.pdf');

  Future<String> rejected() async {
    await db.notes.insert(NoteRecord(doc: _note, updatedAt: _t0, authorId: 'u2', colorIndex: 2));
    await db.attachments.insert(file('a1'));
    await db.attachments.insert(file('a2'));
    await recorder.record(entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: documentPayload(_note), baseRevision: 2);
    final op = (await db.outbox.byStatus(OutboxStatus.pending)).single;
    await db.outbox.markRejected(op.opId, reason: 'permission_denied');
    return op.opId;
  }

  test('giữ bản của tôi: đính kèm sang ghi chú mới đúng thứ tự, tệp trên máy còn nguyên', () async {
    final op = await rejected();
    expect(await resolver().keepAsNewNote(op), 'moi');
    expect((await db.attachments.forNote('moi')).map((a) => (a.id, a.localPath)), [('a1', '/tmp/a1.pdf'), ('a2', '/tmp/a2.pdf')]);
    expect(await db.attachments.forNote('n1'), isEmpty);
    expect(removed, isEmpty);
    expect((await db.notes.byId('moi'))!.doc.blocks.single.text, 'Chữ tôi đã gõ');
  });

  test('hàng đợi của tệp trỏ sang ghi chú mới, không còn lệnh xóa tệp', () async {
    final op = await rejected();
    await recorder.record(entity: 'attachment', entityId: 'a1', kind: OutboxKind.create, payload: attachmentPayload(file('a1')), baseRevision: -1);
    await resolver().keepAsNewNote(op);
    final queued = [for (final o in await db.outbox.byStatus(OutboxStatus.pending)) if (o.entity == 'attachment') o];
    expect(queued.map((o) => (o.entityId, o.kind)), unorderedEquals([('a1', OutboxKind.create), ('a2', OutboxKind.update)]));
    for (final o in queued) {
      expect(o.payload, contains('"noteId":"moi"'));
    }
  });

  test('lỗi giữa chừng: tệp, ghi chú và hàng đợi nguyên như cũ', () async {
    final op = await rejected();
    await expectLater(resolver(rec: _BrokenRecorder(db)).keepAsNewNote(op), throwsStateError);
    expect((await db.attachments.forNote('n1')), hasLength(2));
    expect(await db.notes.byId('moi'), isNull);
    expect(await db.notes.byId('n1'), isNotNull);
    expect((await db.outbox.byStatus(OutboxStatus.rejected)).map((o) => o.opId), [op]);
    expect(removed, isEmpty);
  });
}

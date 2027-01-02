import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _BrokenRecorder extends OutboxRecorder {
  _BrokenRecorder(super.db) : super(now: () => t0, newOpId: () => 'x');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async =>
      throw StateError('không xếp hàng được');
}

DocBlock b(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

void main() {
  final now = DateTime.utc(2026, 11, 20, 8);
  var seq = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  late FakeRemoteGateway g;
  late DriftNoteDocumentsRepository notes;
  late SyncEngine engine;
  late ConflictResolver resolver;

  /// Máy chủ đã có bản "của Linh" revision 2 (sau bản revision 1 mà cả hai cùng thấy).
  void serverEdited(List<DocBlock> blocks, {String title = 'Họp'}) => g.setServer('note', 'n1', revision: 2, payload: jsonEncode(documentPayload(NoteDocument(id: 'n1', title: title, blocks: blocks))));

  setUp(() async {
    seq = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
    g = FakeRemoteGateway();
    notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    engine = SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
    resolver = ConflictResolver(db, recorder: rec, now: () => now);
    // Ghi chú n1 đã đồng bộ: local rev 1 = server rev 1. Bản gốc của khối a là 9/12: cả Linh (15/12) và tôi (10/12) đều sửa khối này nên là chỗ trùng thật.
    await notes.create(NoteDocument(id: 'n1', title: 'Họp', blocks: [b('a', 'Mục tiêu 9/12'), b('s', 'chung')]));
    await engine.syncOnce();
    expect(g.revisionOf('note', 'n1'), 1);
  });

  /// Tạo xung đột: Linh sửa khối `a` trên máy chủ, tôi sửa khối `a` khác đi khi ngoại tuyến.
  Future<String> conflict({bool twoLocalEdits = false}) async {
    serverEdited([b('a', 'Mục tiêu 15/12 cho 5 khách'), b('s', 'chung')]);
    final cur = await notes.load('n1');
    final v = await notes.save(cur.copyWith(blocks: [b('a', 'Mục tiêu 10/12'), b('s', 'chung'), b('m', 'việc của tôi')], title: 'Họp'));
    await engine.syncOnce();
    final opId = (await db.outbox.byStatus(OutboxStatus.conflict)).single.opId;
    // Các lần sửa liên tiếp CHƯA gửi nay được gộp thành một (Q155), nên lần sửa thứ hai phải đến SAU khi thao tác đầu đã xung đột mới đứng riêng và bị chặn.
    if (twoLocalEdits) await notes.save(v.copyWith(title: 'Họp (sửa lần 2)'));
    return opId;
  }

  test('load: dựng bản của tôi và bản máy chủ (kèm revision máy chủ), đếm đúng chỗ trùng', () async {
    final opId = await conflict();
    final c = (await resolver.load(opId))!;
    expect(c.merge.theirsDoc.revision, 2);
    expect(c.merge.mineDoc.blocks.map((x) => x.id), ['a', 's', 'm']);
    expect(c.merge.conflictCount, 1, reason: 'khối a; khối m chỉ của tôi được tự gộp');
    expect(c.merge.autoMerged, 1);
  });

  test('load trả null khi thao tác không tồn tại, không phải xung đột, hoặc không phải ghi chú', () async {
    expect(await resolver.load('khong-co'), isNull);
    await db.outbox.enqueue(OutboxOp(opId: 'p', entity: 'note', entityId: 'n9', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
    expect(await resolver.load('p'), isNull, reason: 'đang chờ, không phải xung đột');
    await db.outbox.enqueue(OutboxOp(opId: 't', entity: 'task', entityId: 'k1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0));
    await db.outbox.markConflict('t', remotePayload: '{"revision":3}');
    expect(await resolver.load('t'), isNull, reason: 'chưa hỗ trợ gộp cho việc');
  });

  test('gộp (giữ cả hai): bản gộp được lưu cục bộ ở revision máy chủ + 1, hàng đợi chỉ còn MỘT thao tác update với cơ sở là revision máy chủ', () async {
    final opId = await conflict();
    await resolver.resolve(opId);
    final local = await notes.load('n1');
    expect(local.revision, 3);
    expect(local.blocks.map((x) => x.text), containsAll(['Mục tiêu 10/12', 'Mục tiêu 15/12 cho 5 khách', 'việc của tôi', 'chung']));
    final q = await db.outbox.byStatus(OutboxStatus.pending);
    expect(q, hasLength(1));
    expect((q.single.entity, q.single.kind, q.single.baseRevision), ('note', OutboxKind.update, 2));
    expect(await db.outbox.byStatus(OutboxStatus.conflict), isEmpty);
  });

  test('đầu-cuối: sau khi gộp, đồng bộ thành công, máy chủ revision 3 = cục bộ, và sửa tiếp không xung đột lại', () async {
    final opId = await conflict();
    await resolver.resolve(opId);
    final r = await engine.syncOnce();
    expect((r.pushed, r.conflicts), (1, 0));
    expect(g.revisionOf('note', 'n1'), 3);
    final cur = await notes.load('n1');
    expect(cur.revision, 3);
    await notes.save(cur.copyWith(title: 'Sau khi gộp'));
    final r2 = await engine.syncOnce();
    expect((r2.pushed, r2.conflicts), (1, 0));
  });

  test('có nhiều lần sửa chờ của cùng ghi chú: sau khi gộp chỉ còn bản gộp (các bản chụp cũ bị bỏ)', () async {
    final opId = await conflict(twoLocalEdits: true);
    expect((await db.outbox.counts()).total, 2, reason: 'bản xung đột + bản sửa lần 2 đang bị chặn');
    await resolver.resolve(opId, title: MergeChoice.mine);
    final q = await db.outbox.byStatus(OutboxStatus.pending);
    expect(q, hasLength(1));
    expect((await notes.load('n1')).title, 'Họp (sửa lần 2)', reason: 'tiêu đề lần sửa sau cùng của tôi được giữ khi chọn "của tôi"');
  });

  test('"Giữ bản của tôi": nội dung của tôi thắng ở mọi chỗ trùng, vẫn giữ khối mới của máy chủ', () async {
    serverEdited([b('a', 'Mục tiêu 15/12 cho 5 khách'), b('s', 'chung'), b('t', 'việc của Linh')]);
    final cur = await notes.load('n1');
    await notes.save(cur.copyWith(blocks: [b('a', 'bản của tôi'), b('s', 'chung')]));
    await engine.syncOnce();
    final opId = (await db.outbox.byStatus(OutboxStatus.conflict)).single.opId;
    await resolver.keepMine(opId);
    final texts = (await notes.load('n1')).blocks.map((x) => x.text).toList();
    expect(texts, ['bản của tôi', 'chung', 'việc của Linh']);
    expect((await db.outbox.byStatus(OutboxStatus.pending)).single.baseRevision, 2);
  });

  test('"Dùng bản máy chủ": ghi chú cục bộ thành bản máy chủ, hàng đợi của ghi chú trống, không gửi gì', () async {
    final opId = await conflict(twoLocalEdits: true);
    await resolver.keepTheirs(opId);
    final local = await notes.load('n1');
    expect(local.revision, 2);
    expect(local.blocks.map((x) => x.text), ['Mục tiêu 15/12 cho 5 khách', 'chung']);
    expect((await db.outbox.counts()).total, 0);
  });

  test('gộp lỗi giữa chừng (xếp hàng lỗi): ghi chú cục bộ và danh sách xung đột còn nguyên', () async {
    final opId = await conflict();
    final before = await notes.load('n1');
    await expectLater(ConflictResolver(db, recorder: _BrokenRecorder(db), now: () => now).resolve(opId), throwsStateError);
    final after = await notes.load('n1');
    expect((after.revision, after.title, after.blocks.length), (before.revision, before.title, before.blocks.length));
    expect((await db.outbox.byStatus(OutboxStatus.conflict)).map((o) => o.opId), [opId]);
  });

  test('gộp một thao tác không còn là xung đột (đã được xử lý ở nơi khác): ném lỗi rõ ràng, không đổi gì', () async {
    await expectLater(resolver.resolve('khong-co'), throwsA(isA<StateError>()));
    expect((await db.outbox.counts()).total, 0);
  });
}

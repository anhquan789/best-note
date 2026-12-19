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

DocBlock b(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

/// Q55: bản gốc chung (base) được lưu trong outbox khi sửa ghi chú, và gộp ba bên dùng nó.
void main() {
  final now = DateTime.utc(2026, 11, 20, 8);
  var seq = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  late FakeRemoteGateway g;
  late DriftNoteDocumentsRepository notes;
  late ConflictResolver resolver;
  late SyncEngine engine;
  final original = [b('a', 'A0'), b('b', 'B0'), b('c', 'C0')];

  void server(List<DocBlock> blocks, {String title = 'Họp'}) => g.setServer('note', 'n1', revision: 2, payload: jsonEncode(documentPayload(NoteDocument(id: 'n1', title: title, blocks: blocks))));

  Future<void> editLocal(List<DocBlock> blocks) async {
    final cur = await notes.load('n1');
    await notes.save(cur.copyWith(blocks: blocks));
  }

  setUp(() async {
    seq = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
    g = FakeRemoteGateway();
    notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    resolver = ConflictResolver(db, recorder: rec, now: () => now);
    engine = SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1, autoMerge: resolver.tryAutoMerge);
    await notes.create(NoteDocument(id: 'n1', title: 'Họp', blocks: original));
    await engine.syncOnce();
    expect(g.revisionOf('note', 'n1'), 1);
  });

  group('lưu bản gốc trong outbox', () {
    test('thao tác tạo không có bản gốc; thao tác sửa mang bản ngay trước lần sửa; sửa tiếp giữ bản gốc đầu tiên', () async {
      await editLocal([b('a', 'A1'), b('b', 'B0'), b('c', 'C0')]);
      await editLocal([b('a', 'A2'), b('b', 'B0'), b('c', 'C0')]);
      final q = await db.outbox.byStatus(OutboxStatus.pending);
      expect(q, hasLength(1), reason: 'hai lần sửa liên tiếp chưa gửi được gộp thành một (Q155)');
      final base0 = jsonDecode(q[0].baseDoc!) as Map<String, Object?>;
      expect(documentFromPayload(base0, revision: 1).blocks.map((x) => x.text), ['A0', 'B0', 'C0'], reason: 'thao tác gộp giữ bản gốc của lần sửa ĐẦU TIÊN');
      expect(q[0].bumps, 2);
      expect(documentFromPayload(jsonDecode(q[0].payload) as Map<String, Object?>, revision: 3).blocks.map((x) => x.text), ['A2', 'B0', 'C0'], reason: 'nội dung là lần sửa sau cùng');
    });

    test('đã đồng bộ xong thì lần sửa kế tiếp lấy bản vừa đồng bộ làm gốc', () async {
      await editLocal([b('a', 'A1'), b('b', 'B0'), b('c', 'C0')]);
      await engine.syncOnce();
      await editLocal([b('a', 'A1'), b('b', 'B1'), b('c', 'C0')]);
      final op = (await db.outbox.byStatus(OutboxStatus.pending)).single;
      final base = documentFromPayload(jsonDecode(op.baseDoc!) as Map<String, Object?>, revision: 2);
      expect(base.blocks.map((x) => x.text), ['A1', 'B0', 'C0']);
    });
  });

  group('gộp ba bên khi xung đột', () {
    test('hai khối khác nhau: tự gộp, không có chỗ trùng', () async {
      server([b('a', 'A0'), b('b', 'B-Linh'), b('c', 'C0')]);
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      await engine.syncOnce();
      // Engine đã tự gộp nên không còn xung đột nào (xem test auto-merge); ở đây dựng lại xung đột để kiểm hàm load.
      expect(await db.outbox.byStatus(OutboxStatus.conflict), isEmpty);
    });

    test('load: cùng một khối cả hai sửa khác nhau → vẫn là chỗ trùng để người dùng chọn', () async {
      server([b('a', 'A-Linh'), b('b', 'B0'), b('c', 'C0')]);
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      await engine.syncOnce();
      final c = (await resolver.load((await db.outbox.byStatus(OutboxStatus.conflict)).single.opId))!;
      expect(c.merge.conflictCount, 1);
    });

    test('một bên xóa, một bên sửa: giữ khối đã sửa, không mất chữ', () async {
      server([b('a', 'A0'), b('b', 'B0')]); // Linh xóa khối c
      await editLocal([b('a', 'A0'), b('b', 'B0'), b('c', 'C-tôi sửa')]);
      await engine.syncOnce();
      final cur = await notes.load('n1');
      expect(cur.blocks.map((x) => x.text), ['A0', 'B0', 'C-tôi sửa']);
      expect(await db.outbox.byStatus(OutboxStatus.conflict), isEmpty);
    });

    test('một bên xóa, bên kia không đụng tới: khối bị xóa thật', () async {
      server([b('a', 'A0'), b('b', 'B0')]); // Linh xóa khối c
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      await engine.syncOnce();
      expect((await notes.load('n1')).blocks.map((x) => x.text), ['A-tôi', 'B0']);
    });

    test('thao tác cũ không có bản gốc: rơi về gộp hai bên (như trước), không tự gộp', () async {
      server([b('a', 'A0'), b('b', 'B-Linh'), b('c', 'C0')]);
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      await db.customStatement('UPDATE outbox SET base_doc = NULL');
      final r = await engine.syncOnce();
      expect((r.conflicts, r.autoMerged), (1, 0));
      final c = (await resolver.load((await db.outbox.byStatus(OutboxStatus.conflict)).single.opId))!;
      expect(c.merge.conflictCount, greaterThan(0), reason: 'gộp hai bên không phân biệt được ai sửa nên hỏi người dùng');
      await resolver.resolve((await db.outbox.byStatus(OutboxStatus.conflict)).single.opId);
      expect((await notes.load('n1')).revision, 3);
    });
  });

  group('tự gộp trong bộ đồng bộ', () {
    test('hai khối khác nhau: gộp không hỏi, gửi bản gộp, máy chủ có cả hai thay đổi', () async {
      server([b('a', 'A0'), b('b', 'B-Linh'), b('c', 'C0')]);
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      final r = await engine.syncOnce();
      expect((r.conflicts, r.autoMerged, r.pushed), (0, 1, 1));
      expect(g.revisionOf('note', 'n1'), 3);
      expect((await notes.load('n1')).blocks.map((x) => x.text), ['A-tôi', 'B-Linh', 'C0']);
      expect((await db.outbox.counts()).total, 0);
    });

    test('cùng một khối: không tự gộp, hiện xung đột sẵn có', () async {
      server([b('a', 'A-Linh'), b('b', 'B0'), b('c', 'C0')]);
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      final r = await engine.syncOnce();
      expect((r.conflicts, r.autoMerged, r.pushed), (1, 0, 0));
      expect((await db.outbox.byStatus(OutboxStatus.conflict)), hasLength(1));
    });

    test('engine không có hàm tự gộp: hành vi cũ (mọi xung đột chờ người dùng)', () async {
      final plain = SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
      server([b('a', 'A0'), b('b', 'B-Linh'), b('c', 'C0')]);
      await editLocal([b('a', 'A-tôi'), b('b', 'B0'), b('c', 'C0')]);
      final r = await plain.syncOnce();
      expect((r.conflicts, r.autoMerged), (1, 0));
    });

    test('xung đột lần gộp ở thao tác không phải ghi chú: không tự gộp', () async {
      final ok = await resolver.tryAutoMerge('khong-co');
      expect(ok, isFalse);
    });
  });
}

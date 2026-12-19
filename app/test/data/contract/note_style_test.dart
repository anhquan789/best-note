import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/fake/fake_note_actions_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/repositories/note_actions_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Đặt màu và biểu tượng ghi chú (SCR-NOTE-STYLE): lưu bền, tăng revision, xếp outbox, chuẩn hóa giá trị lạ — bản Drift và bản giả cùng luật.
void main() {
  group('Drift', () {
    late dynamic db;
    late DriftNoteActionsRepository repo;
    var ops = 0;
    final now = DateTime.utc(2026, 12, 4, 9);
    setUp(() {
      ops = 0;
      db = memoryDb();
      repo = DriftNoteActionsRepository(db, now: () => now, actorId: () => 'u1', newId: () => 'x', outbox: OutboxRecorder(db, now: () => now, newOpId: () => 'op-${ops++}'));
    });

    test('ghi chú mới có biểu tượng rỗng (mặc định) và lưu được màu + biểu tượng', () async {
      await db.notes.insert(note('n1'));
      expect((await db.notes.byId('n1')).icon, '');
      await repo.setStyle('n1', colorIndex: 4, icon: 'star');
      final n = await db.notes.byId('n1');
      expect((n.colorIndex, n.icon), (4, 'star'));
    });

    test('danh sách ghi chú trả về màu và biểu tượng đã đặt', () async {
      await db.notes.insert(note('n1'));
      await repo.setStyle('n1', colorIndex: 6, icon: 'flag');
      final list = DriftNotesRepository(db, now: () => now, timeZone: () => 'Asia/Ho_Chi_Minh');
      final item = (await list.loadNotes()).notes.single;
      expect((item.colorIndex, item.icon), (6, 'flag'));
    });

    test('revision tăng và xếp một thao tác update với màu + biểu tượng, base revision cũ', () async {
      await db.notes.insert(note('n1', revision: 3));
      await repo.setStyle('n1', colorIndex: 2, icon: 'globe');
      expect((await db.notes.byId('n1')).doc.revision, 4);
      final q = await db.outbox.byStatus(OutboxStatus.pending);
      expect((q.single.entity, q.single.entityId, q.single.kind, q.single.baseRevision), ('note', 'n1', OutboxKind.update, 3));
      expect(jsonDecode(q.single.payload), {'colorIndex': 2, 'icon': 'globe'});
    });

    test('giá trị lạ được chuẩn hóa trước khi lưu và gửi', () async {
      await db.notes.insert(note('n1', colorIndex: 3));
      await repo.setStyle('n1', colorIndex: 42, icon: 'khong-co');
      final n = await db.notes.byId('n1');
      expect((n.colorIndex, n.icon), (0, 'note'));
      expect(jsonDecode((await db.outbox.byStatus(OutboxStatus.pending)).single.payload), {'colorIndex': 0, 'icon': 'note'});
    });

    test('không có ghi chú hoặc ghi chú trong thùng rác thì notFound và không xếp outbox', () async {
      await expectLater(repo.setStyle('zz', colorIndex: 1, icon: 'star'), throwsA(isA<NoteActionException>().having((e) => e.error, 'error', NoteActionError.notFound)));
      await db.notes.insert(note('n1'));
      await db.notes.softDelete('n1', by: 'u1', at: now);
      await expectLater(repo.setStyle('n1', colorIndex: 1, icon: 'star'), throwsA(isA<NoteActionException>()));
      expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
    });

    test('nhân đôi giữ màu và biểu tượng', () async {
      await db.notes.insert(note('n1'));
      await repo.setStyle('n1', colorIndex: 5, icon: 'mail');
      final id = await repo.duplicate('n1');
      final copy = await db.notes.byId(id);
      expect((copy.colorIndex, copy.icon), (5, 'mail'));
    });
  });

  group('bản giả', () {
    test('đặt màu và biểu tượng, chuẩn hóa giá trị lạ, ghi chú không có thì notFound', () async {
      final store = FakeNotesStore();
      final repo = FakeNoteActionsRepository(store);
      final id = store.items.first.id;
      await repo.setStyle(id, colorIndex: 4, icon: 'star');
      expect((store.items.first.colorIndex, store.items.first.icon), (4, 'star'));
      await repo.setStyle(id, colorIndex: 99, icon: '???');
      expect((store.items.first.colorIndex, store.items.first.icon), (0, 'note'));
      await expectLater(repo.setStyle('zz', colorIndex: 1, icon: 'star'), throwsA(isA<NoteActionException>()));
    });
  });
}

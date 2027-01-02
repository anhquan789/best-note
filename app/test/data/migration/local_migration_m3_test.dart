import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/db_helper.dart';

/// Q183 (lát M3 của MIGRATION-DESIGN): hoàn tác 7 ngày (chỉ gỡ bản ghi do lượt đưa tạo và chưa sửa, không đụng DB `local`), dừng/tiếp khi hạn mức.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase source, target;
  late InMemoryLocalMigrationStore store;
  late Set<String> locked;
  late DateTime clock;
  var opSeq = 0;

  setUp(() {
    opSeq = 0;
    clock = t0;
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    store = InMemoryLocalMigrationStore();
    locked = {};
    addTearDown(source.close);
    addTearDown(target.close);
  });

  LocalDataMigrator migrator({String uid = 'u1', int batchSize = 50, LocalMigrationStore? st, Future<bool> Function()? pauseWhen}) => LocalDataMigrator(
        source: source,
        target: target,
        uid: uid,
        outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'op${++opSeq}'),
        isLocked: locked.contains,
        store: st ?? store,
        batchSize: batchSize,
        pauseWhen: pauseWhen,
        now: () => clock,
      );

  NoteRecord rec(String id, {String folderId = '', List<String> tagIds = const []}) => NoteRecord(
        doc: NoteDocument(id: id, title: 'Ghi chú $id', folderId: folderId, revision: 1, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'nd')]),
        updatedAt: t0,
        pinned: false,
        colorIndex: 0,
        icon: '',
        authorId: 'local',
        tagIds: tagIds,
        deletedAt: null,
        deletedBy: '',
      );

  Future<void> seed() async {
    await source.folders.insert(folder('f1'));
    await source.tags.insert(tag('t1', 'gấp'));
    await source.notes.insert(rec('n1', folderId: 'f1', tagIds: ['t1']));
    await source.notes.insert(rec('n2'));
    await source.events.upsert(CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: t0, endUtc: t0.add(const Duration(hours: 1)), tz: 'UTC', noteId: 'n1'));
    await source.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc', dueDate: DateTime.utc(2026, 10, 21)));
    await source.eventNotes.upsert(EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'));
  }

  Future<int> targetCount() async => (await target.notes.listActive()).length + (await target.events.all()).length + (await target.tasks.all()).length + (await target.folders.all()).length + (await target.tags.all()).length;

  test('hoàn tác trong 7 ngày gỡ mọi bản ghi do lượt đưa tạo, xếp thao tác xóa, và không đụng DB local', () async {
    await seed();
    final m = migrator();
    await m.run();
    await target.outbox.removeForEntity('note', 'n1'); // giả lập n1 đã gửi lên máy chủ (không còn thao tác tạo chờ)
    expect(await m.canUndo(), isTrue);
    clock = t0.add(const Duration(days: 6, hours: 23));
    expect(await m.canUndo(), isTrue);

    final r = await m.undo();
    expect(r.removed, greaterThanOrEqualTo(6));
    expect(r.keptEdited, 0);
    expect(await targetCount(), 0);
    expect(await target.eventNotes.all(), isEmpty);
    expect((await target.outbox.byStatus(OutboxStatus.pending)).where((o) => o.kind == OutboxKind.delete && o.entityId == 'n1'), isNotEmpty, reason: 'n1 đã gửi nên phải xếp lệnh xóa');
    expect((await target.outbox.byStatus(OutboxStatus.pending)).where((o) => o.kind == OutboxKind.create), isEmpty, reason: 'thao tác tạo chưa gửi bị hủy thay vì gửi rồi xóa');
    expect((await source.notes.listActive()).map((n) => n.doc.id), ['n1', 'n2']);
    expect((await source.tasks.all()).length, 1);

    expect(await m.canUndo(), isFalse, reason: 'đã hoàn tác thì hết hoàn tác');
    final mark = (await store.read())!;
    expect(mark.state, LocalMigrationState.declined);
    expect(await m.shouldPrompt(), isFalse, reason: 'hoàn tác không làm hỏi lại ngay');
  });

  test('đã gửi nhưng mất phản hồi (thao tác tạo còn trong hàng đợi) thì hoàn tác vẫn xếp lệnh xóa cho máy chủ', () async {
    await seed();
    final m = migrator();
    await m.run();
    final create = (await target.outbox.byStatus(OutboxStatus.pending)).firstWhere((o) => o.entityId == 'n1');
    await target.outbox.markSending([create.opId]);

    await m.undo();
    final left = await target.outbox.byStatus(OutboxStatus.pending);
    expect([for (final o in left) if (o.entityId == 'n1') o.kind], [OutboxKind.create, OutboxKind.delete], reason: 'máy chủ có thể đang giữ n1');
    expect(left.where((o) => o.entityId == 'n2'), isEmpty);
  });

  test('bản ghi đã sửa sau khi đưa thì được giữ; thư mục/thẻ còn được ghi chú giữ lại dùng cũng được giữ', () async {
    await seed();
    final m = migrator();
    await m.run();
    final n1 = (await target.notes.byId('n1'))!;
    await target.notes.upsert(NoteRecord(doc: n1.doc.copyWith(revision: 2, title: 'Đã sửa'), updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: 'u1', tagIds: n1.tagIds, deletedAt: null, deletedBy: ''));
    final k1 = (await target.tasks.byId('k1'))!;
    await target.tasks.upsert(k1.copyWith(revision: 2, done: true));

    final r = await m.undo();
    expect(r.keptEdited, 4, reason: 'ghi chú n1, việc k1 đã sửa; thư mục f1 và thẻ t1 còn được n1 dùng');
    expect((await target.notes.byId('n1'))!.doc.title, 'Đã sửa');
    expect(await target.notes.byId('n2'), isNull);
    expect(await target.events.byId('e1'), isNull);
    expect(await target.tasks.byId('k1'), isNotNull);
    expect((await target.folders.all()).map((f) => f.id), ['f1'], reason: 'n1 còn dùng thư mục');
    expect((await target.tags.all()).map((t) => t.id), ['t1']);
  });

  test('thư mục/thẻ/mẫu bị đổi tên sau khi đưa thì được giữ', () async {
    await seed();
    final m = migrator();
    await m.run();
    await target.folders.update('f1', name: 'Tên mới');
    final r = await m.undo();
    expect((await target.folders.all()).single.name, 'Tên mới');
    expect(r.keptEdited, greaterThanOrEqualTo(1));
    expect((await target.tags.all()), isEmpty);
  });

  test('quá 7 ngày, chưa xong, đã hủy hoặc tài khoản khác: không hoàn tác được và undo không xóa gì', () async {
    await seed();
    final m = migrator();
    expect(await m.canUndo(), isFalse, reason: 'chưa đưa lần nào');
    await m.run();
    clock = t0.add(const Duration(days: 7, minutes: 1));
    expect(await m.canUndo(), isFalse);
    final r = await m.undo();
    expect(r.removed, 0);
    expect(await target.notes.byId('n2'), isNotNull);
    clock = t0;
    expect(await migrator(uid: 'u2').canUndo(), isFalse);
    await m.decline();
    expect(await m.canUndo(), isFalse);
  });

  test('bản ghi đã có sẵn ở tài khoản (bỏ qua lúc đưa) không bị hoàn tác xóa', () async {
    await seed();
    await target.notes.insert(rec('n2'));
    final m = migrator();
    final run = await m.run();
    expect(run.skippedExisting, greaterThanOrEqualTo(1));
    await m.undo();
    expect(await target.notes.byId('n2'), isNotNull);
    expect(await target.notes.byId('n1'), isNull);
  });

  test('bản sao ghi chú khóa được gỡ khi hoàn tác nhưng không xếp lệnh xóa (nó chưa từng được gửi)', () async {
    await seed();
    locked = {'n2'};
    final m = migrator();
    await m.run();
    expect(await target.notes.byId('n2'), isNotNull);
    await m.undo();
    expect(await target.notes.byId('n2'), isNull);
    expect((await target.outbox.byStatus(OutboxStatus.pending)).where((o) => o.entityId == 'n2'), isEmpty);
  });

  test('hạn mức: dừng giữa chừng (paused), vẫn hỏi lại cho đúng tài khoản để tiếp, tiếp không nhân đôi và hoàn tác phủ cả hai lượt', () async {
    await seed();
    var stop = false;
    var calls = 0;
    final m = migrator(batchSize: 1, pauseWhen: () async {
      calls++;
      return stop && calls > 2;
    });
    stop = true;
    final first = await m.run();
    expect(first.paused, isTrue);
    expect(first.complete, isFalse);
    final mark = (await store.read())!;
    expect(mark.state, LocalMigrationState.paused);
    final partial = await targetCount();
    expect(partial, greaterThan(0));
    expect(await m.shouldPrompt(), isTrue);
    expect(await migrator(uid: 'u2').shouldPrompt(), isFalse);

    stop = false;
    final second = await m.run();
    expect(second.paused, isFalse);
    expect(second.complete, isTrue);
    expect((await target.notes.listActive()).map((n) => n.doc.id).toSet(), {'n1', 'n2'});
    expect((await target.events.all()).length, 1);
    expect((await target.tasks.all()).length, 1);

    final u = await m.undo();
    expect(u.removed, greaterThanOrEqualTo(6));
    expect(await targetCount(), 0);
  });

  test('dừng ngay từ trước lô đầu: không tạo gì, vẫn ghi paused', () async {
    await seed();
    final m = migrator(pauseWhen: () async => true);
    final r = await m.run();
    expect(r.paused, isTrue);
    expect(await targetCount(), 0);
    expect((await store.read())!.state, LocalMigrationState.paused);
  });

  test('sổ hoàn tác lưu bền qua SharedPreferences và bỏ qua dữ liệu hỏng', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s = PrefsLocalMigrationStore(prefs);
    expect(await s.readLedger(), isEmpty);
    await s.writeLedger(['note:n1', 'task:k1']);
    expect(await PrefsLocalMigrationStore(prefs).readLedger(), ['note:n1', 'task:k1']);
    await prefs.setString('local_migration_ledger', '{không phải json');
    expect(await s.readLedger(), isEmpty);
    await prefs.setString('local_migration_ledger', '{"a":1}');
    expect(await s.readLedger(), isEmpty);
    await prefs.setString('local_migration_ledger', '[1,"note:x"]');
    expect(await s.readLedger(), ['note:x']);
  });

  test('dấu paused đọc/ghi qua JSON', () {
    const mark = LocalMigrationMark(uidHash: 'h', state: LocalMigrationState.paused, sourceCount: 3, sourceNewestMs: 5, doneAtMs: null);
    expect(LocalMigrationMark.fromJson(mark.toJson())!.state, LocalMigrationState.paused);
  });

  test('outboxBacklogFull: đủ ngưỡng thao tác chờ thì báo đầy', () async {
    await seed();
    await migrator().run();
    final pending = (await target.outbox.counts()).pending;
    expect(pending, greaterThan(3));
    expect(await outboxBacklogFull(target, limit: pending), isTrue);
    expect(await outboxBacklogFull(target, limit: pending + 1), isFalse);
    expect(await outboxBacklogFull(target), isFalse, reason: 'ngưỡng mặc định 400');
  });

  test('status: chưa đưa → state null; xong → done + số ngày còn lại làm tròn lên; tài khoản khác → null', () async {
    await seed();
    final m = migrator();
    var s = await m.status();
    expect((s.state, s.canUndo, s.undoDaysLeft, s.preview.notes), (null, false, 0, 2));
    await m.run();
    clock = t0.add(const Duration(days: 6, hours: 23));
    s = await m.status();
    expect((s.state, s.canUndo, s.undoDaysLeft), (LocalMigrationState.done, true, 1));
    expect((await migrator(uid: 'u2').status()).state, isNull);
    await m.decline();
    expect((await m.status()).state, isNull, reason: 'declined hiện như chưa đưa');
  });

  test('review: tệp đính kèm người dùng thêm SAU khi đưa: hoàn tác giữ ghi chú và tệp (tính vào keptEdited); tệp do lượt đưa tạo thì gỡ cùng ghi chú', () async {
    await seed();
    await source.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n2', name: 'a.pdf', sizeBytes: 3, addedBy: 'local', addedAt: t0, status: AttachmentStatus.local, localPath: '/x/a.pdf'));
    final m = migrator();
    await m.run();
    await target.attachments.insert(NoteAttachment(id: 'a2', noteId: 'n1', name: 'b.pdf', sizeBytes: 3, addedBy: 'u1', addedAt: t0, status: AttachmentStatus.local, localPath: '/x/b.pdf'));
    final r = await m.undo();
    expect(await target.notes.byId('n1'), isNotNull);
    expect((await target.attachments.forNote('n1')).map((a) => a.id), ['a2']);
    expect(r.keptEdited, greaterThanOrEqualTo(1));
    expect(await target.notes.byId('n2'), isNull);
    expect(await target.attachments.forNote('n2'), isEmpty, reason: 'tệp của lượt đưa đi cùng ghi chú');
  });

  test('review: đồng bộ không chạy thì không dừng vì hàng đợi đầy (outbox vốn không vơi); hơn 400 bản ghi vẫn xong trong một lượt', () async {
    await seed();
    final m = migrator();
    await m.run();
    final pending = (await target.outbox.counts()).pending;
    expect(await outboxBacklogFull(target, limit: pending, syncing: false), isFalse);
    expect(await outboxBacklogFull(target, limit: pending, syncing: true), isTrue);

    final big = migrator(uid: 'u1', pauseWhen: () => outboxBacklogFull(target, limit: 1, syncing: false));
    await source.tasks.upsert(DayTask.dated(id: 'k9', title: 'Thêm', dueDate: DateTime.utc(2026, 10, 22)));
    final r = await big.run();
    expect(r.paused, isFalse);
    expect(r.complete, isTrue);
  });

  // Q229: thẻ/màu/biểu tượng đi cùng thao tác TẠO (một thao tác), không xếp thành cập nhật riêng làm máy chủ tính thêm một lần sửa.
  group('ghi chú có thẻ, màu, biểu tượng (Q229)', () {
    Future<void> seedStyled() async {
      await source.tags.insert(tag('t1', 'gấp'));
      await source.tags.insert(tag('t2', 'khác'));
      await source.notes.insert(NoteRecord(doc: NoteDocument(id: 's1', title: 'Có thẻ', folderId: '', revision: 1, blocks: const []), updatedAt: t0, pinned: false, colorIndex: 3, icon: 'star', authorId: 'local', tagIds: const ['t1'], deletedAt: null, deletedBy: ''));
      await source.notes.insert(rec('s2'));
    }

    late InMemoryDocStore store; // mỗi ca một máy chủ riêng
    late AppDatabase other; // máy thứ hai cùng tài khoản
    Future<void> sync() async {
      final gw = FirestoreRemoteGateway(store: store, uid: 'u1');
      await gw.ensurePersonalWorkspace('Nhà');
      final push = await SyncEngine(db: target, gateway: gw, now: () => t0, jitter: () => 0.5).syncOnce();
      expect((push.failed, push.rejected, push.conflicts), (0, 0, 0));
      await PullEngine(db: target, store: store, uid: 'u1').pull();
      await PullEngine(db: other, store: store, uid: 'u1').pull();
    }

    setUp(() {
      store = InMemoryDocStore();
      other = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
      addTearDown(other.close);
    });

    test('mỗi ghi chú chỉ một thao tác tạo, mang đủ thẻ, màu, biểu tượng; không có thao tác cập nhật', () async {
      await seedStyled();
      await migrator().run();
      final ops = (await target.outbox.byStatus(OutboxStatus.pending)).where((o) => o.entity == 'note' && o.entityId == 's1').toList();
      expect(ops.map((o) => o.kind), [OutboxKind.create]);
      expect(ops.single.bumps, 1);
      expect(jsonDecode(ops.single.payload), containsPair('tagIds', ['t1']));
      expect(jsonDecode(ops.single.payload), containsPair('colorIndex', 3));
      expect(jsonDecode(ops.single.payload), containsPair('icon', 'star'));
    });

    test('sau khi đồng bộ: revision vẫn 1 ở cả hai máy, thẻ/màu/biểu tượng đúng; hoàn tác gỡ được trên máy chủ và máy thứ hai', () async {
      await seedStyled();
      final m = migrator();
      await m.run();
      await sync();
      for (final db in [target, other]) {
        final n = (await db.notes.byId('s1'))!;
        expect((n.doc.revision, n.colorIndex, n.icon), (1, 3, 'star'));
        expect(n.tagIds, ['t1']);
      }
      final r = await m.undo();
      expect(r.keptEdited, 0);
      expect(r.removed, greaterThanOrEqualTo(3));
      await sync();
      expect(await target.notes.byId('s1'), isNull);
      expect(await other.notes.byId('s1'), isNull, reason: 'máy thứ hai cũng thấy đã gỡ');
      expect((await store.get('workspaces/p_u1/notes/s1'))?['purged'], true);
    });

    test('đổi thẻ hay sửa chữ sau khi đưa thì được giữ (revision tăng); số keptEdited khớp', () async {
      await seedStyled();
      final m = migrator();
      await m.run();
      await sync();
      final actions = DriftNoteActionsRepository(target, now: () => t0, actorId: () => 'u1', newId: () => 'x', outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'e${++opSeq}'));
      await actions.setTags('s1', ['t1', 't2']);
      final r = await m.undo();
      expect((await target.notes.byId('s1'))!.tagIds, ['t1', 't2']);
      expect(await target.notes.byId('s2'), isNull, reason: 'bản chưa đụng bị gỡ');
      expect(r.keptEdited, greaterThanOrEqualTo(1));
    });
  });
}

import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/db_helper.dart';

/// Q176 (lát M1 của MIGRATION-DESIGN): đưa dữ liệu DB `local` vào DB tài khoản qua outbox, giữ mã, bỏ ghi chú khóa/bản hỏng, idempotent, tiến độ bền.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase source, target;
  late InMemoryLocalMigrationStore store;
  late Set<String> locked;
  var opSeq = 0;

  setUp(() {
    opSeq = 0;
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    store = InMemoryLocalMigrationStore();
    locked = {};
    addTearDown(source.close);
    addTearDown(target.close);
  });

  LocalDataMigrator migrator({AppDatabase? to, String uid = 'u1', int batchSize = 50, LocalMigrationStore? st, LocalMigrationHook? onBatch}) {
    final db = to ?? target;
    return LocalDataMigrator(
      source: source,
      target: db,
      uid: uid,
      outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'op${++opSeq}'),
      isLocked: locked.contains,
      store: st ?? store,
      batchSize: batchSize,
      onBatch: onBatch,
    );
  }

  NoteRecord rec(String id, {String title = 'Ghi chú', String folderId = '', List<String> tagIds = const [], DateTime? deletedAt, String author = 'local', bool pinned = false, int revision = 5}) => NoteRecord(
        doc: NoteDocument(id: id, title: title, folderId: folderId, revision: revision, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'nd $id')]),
        updatedAt: t0,
        pinned: pinned,
        colorIndex: 2,
        icon: 'star',
        authorId: author,
        tagIds: tagIds,
        deletedAt: deletedAt,
        deletedBy: deletedAt == null ? '' : 'local',
      );

  Future<void> seed() async {
    await source.folders.insert(folder('f1', name: 'Thư mục 1'));
    await source.tags.insert(tag('t1', 'gấp'));
    await source.templates.insert(NoteTemplate(id: 'tp1', name: 'Mẫu', description: '', icon: '', colorIndex: 1, createdBy: 'local', custom: true, blocks: const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]));
    await source.notes.insert(rec('n1', folderId: 'f1', tagIds: ['t1'], pinned: true));
    await source.notes.insert(rec('n2'));
    await source.events.upsert(CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: t0, endUtc: t0.add(const Duration(hours: 1)), tz: 'UTC', noteId: 'n1', attendees: const ['local', 'khac'], revision: 7));
    await source.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc', dueDate: DateTime.utc(2026, 10, 21), assigneeId: 'local', noteId: 'n1', revision: 3));
    await source.eventNotes.upsert(EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'));
    await source.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n1', name: 'anh.png', sizeBytes: 10, addedBy: 'local', addedAt: t0, localPath: '/tmp/anh.png'));
  }

  Future<List<OutboxOp>> pending() => target.outbox.byStatus(OutboxStatus.pending);

  test('đưa đủ mọi loại, giữ nguyên mã và liên kết; nguồn không bị đụng', () async {
    await seed();
    final r = await migrator().run();
    expect(r.complete, isTrue);
    expect((r.folders, r.tags, r.templates, r.notes, r.events, r.tasks, r.eventNotes, r.attachments), (1, 1, 1, 2, 1, 1, 1, 1));
    expect((await target.folders.all()).map((f) => f.id), ['f1']);
    expect((await target.tags.all()).map((f) => f.id), ['t1']);
    expect((await target.templates.all()).map((f) => f.id), ['tp1']);
    final n1 = (await target.notes.byId('n1'))!;
    expect(n1.doc.folderId, 'f1');
    expect(n1.tagIds, ['t1']);
    expect(n1.doc.blocks.single.text, 'nd n1');
    expect(n1.colorIndex, 2);
    expect(n1.icon, 'star');
    expect(n1.pinned, isTrue);
    expect((await target.events.byId('e1'))!.noteId, 'n1');
    expect((await target.tasks.byId('k1'))!.noteId, 'n1');
    expect((await target.eventNotes.all()).single.noteId, 'n1');
    final att = (await target.attachments.forNote('n1')).single;
    expect((att.id, att.localPath), ('a1', '/tmp/anh.png'));
    expect((await source.notes.listActive()).length, 2);
    expect((await source.events.all()).length, 1);
    expect((await source.attachments.forNote('n1')).length, 1);
  });

  test('mọi bản ghi đi qua outbox của tài khoản (create); tệp đính kèm không có thao tác gửi', () async {
    await seed();
    await migrator().run();
    final ops = await pending();
    for (final e in ['folder', 'tag', 'template', 'note', 'event', 'task', 'event_note']) {
      expect(ops.any((o) => o.entity == e), isTrue, reason: e);
    }
    expect(ops.where((o) => o.entity == 'attachment'), isEmpty);
    expect([for (final o in ops) if (o.entity == 'note') o.entityId]..sort(), ['n1', 'n2']);
    expect(await target.raw('SELECT DISTINCT workspace_id AS w FROM outbox'), [{'w': 'p_u1'}]);
  });

  test('bản ghi mới ở tài khoản bắt đầu từ revision 1, thao tác tạo có baseRevision 0 (máy chủ chưa có)', () async {
    await seed();
    await migrator().run();
    expect((await target.notes.byId('n1'))!.doc.revision, 1);
    final op = (await pending()).firstWhere((o) => o.entity == 'note' && o.entityId == 'n2');
    expect(op.baseRevision, 0);
    expect((await target.events.byId('e1'))!.revision, 1);
    expect((await target.tasks.byId('k1'))!.revision, 1);
  });

  test("đổi tác giả 'local' → uid ở ghi chú, mẫu, việc, người tham gia sự kiện; người khác giữ nguyên", () async {
    await seed();
    await migrator().run();
    expect((await target.notes.byId('n1'))!.authorId, 'u1');
    expect((await target.templates.byId('tp1'))!.createdBy, 'u1');
    expect((await target.tasks.byId('k1'))!.assigneeId, 'u1');
    expect((await target.events.byId('e1'))!.attendees, ['u1', 'khac']);
  });

  test('ghi chú khóa chỉ được SAO sang (dạng chỉ ở máy này, không vào outbox), được báo trong kết quả; liên kết sự kiện của nó không sang', () async {
    await seed();
    locked = {'n1'};
    final r = await migrator().run();
    expect(r.notes, 1);
    expect(r.lockedNoteIds, ['n1']);
    expect(await target.notes.byId('n1'), isNotNull, reason: 'quyết định câu 3 của chủ dự án: sao sang tài khoản dạng chỉ ở máy này');
    expect(await target.eventNotes.all(), isEmpty);
    expect([for (final o in await pending()) if (o.entity == 'note') o.entityId], ['n2']);
    expect(await source.notes.byId('n1'), isNotNull, reason: 'vẫn ở DB local');
  });

  test('ghi chú trong thùng rác không sang, được đếm', () async {
    await source.notes.insert(rec('n1'));
    await source.notes.insert(rec('nx', deletedAt: t0));
    final r = await migrator().run();
    expect((r.notes, r.trashedNotes), (1, 1));
    expect(await target.notes.byId('nx'), isNull);
  });

  test('bản ghi hỏng bị bỏ và được đếm, không chặn cả lượt', () async {
    await seed();
    await source.customStatement("INSERT INTO events (workspace_id, id, title, all_day) VALUES ('p_local', 'hong', 'Hỏng', 0)");
    final r = await migrator().run();
    expect(r.broken, ['event:hong']);
    expect(r.events, 1);
    expect(r.notes, 2);
    expect(r.complete, isTrue);
  });

  test('thư mục không còn ở nguồn thì ghi chú về "không thư mục"', () async {
    await source.notes.insert(rec('n1'));
    await source.customStatement('PRAGMA foreign_keys = OFF');
    await source.customStatement("UPDATE notes SET folder_id = 'ma' WHERE id = 'n1'");
    await migrator().run();
    expect((await target.notes.byId('n1'))!.doc.folderId, '');
  });

  test('chạy hai lần: lần hai không thêm gì, không nhân đôi bản ghi hay thao tác', () async {
    await seed();
    await migrator().run();
    final ops = (await target.outbox.counts()).pending;
    final r2 = await migrator().run();
    expect((r2.notes, r2.events, r2.tasks, r2.folders), (0, 0, 0, 0));
    expect(r2.skippedExisting, greaterThan(0));
    expect((await target.outbox.counts()).pending, ops);
    expect((await target.notes.listActive()).length, 2);
  });

  test('không ghi đè bản đã có ở tài khoản (người dùng đã sửa sau lần đưa trước)', () async {
    await source.notes.insert(rec('n1', title: 'Cũ'));
    await migrator().run();
    await target.notes.upsert(rec('n1', title: 'Đã sửa', author: 'u1', revision: 2));
    await migrator().run();
    expect((await target.notes.byId('n1'))!.doc.title, 'Đã sửa');
  });

  test('ngắt giữa chừng rồi chạy tiếp: đủ bản ghi, không trùng; trạng thái đang dở rồi xong', () async {
    for (var i = 0; i < 5; i++) {
      await source.notes.insert(rec('n$i'));
    }
    var calls = 0;
    final broken = migrator(batchSize: 2, onBatch: (_) async {
      if (++calls == 2) throw StateError('tắt app');
    });
    await expectLater(broken.run(), throwsStateError);
    expect((await store.read())!.state, LocalMigrationState.inProgress);
    expect((await target.notes.listActive()).length, inInclusiveRange(1, 4));
    final r = await migrator(batchSize: 2).run();
    expect(r.complete, isTrue);
    expect((await target.notes.listActive()).length, 5);
    expect((await target.outbox.counts()).pending, 5);
    expect((await store.read())!.state, LocalMigrationState.done);
  });

  test('theo lô: onBatch báo số đã xong và tổng, lô không lớn hơn batchSize', () async {
    for (var i = 0; i < 5; i++) {
      await source.notes.insert(rec('n$i'));
    }
    final seen = <LocalMigrationProgress>[];
    await migrator(batchSize: 2, onBatch: (p) async => seen.add(p)).run();
    final notes = seen.where((p) => p.stage == 'notes').toList();
    expect(notes.map((p) => p.done), [2, 4, 5]);
    expect(notes.every((p) => p.total == 5), isTrue);
  });

  test('DB local rỗng: không có gì để đưa, không hỏi', () async {
    expect(await migrator().shouldPrompt(), isFalse);
    final r = await migrator().run();
    expect(r.isEmpty, isTrue);
  });

  test('hỏi khi có dữ liệu và chưa xử lý; sau khi đưa không hỏi lại cho tới khi local có bản ghi MỚI', () async {
    await seed();
    expect(await migrator().shouldPrompt(), isTrue);
    await migrator().run();
    expect(await migrator().shouldPrompt(), isFalse);
    await source.notes.insert(rec('moi'));
    expect(await migrator().shouldPrompt(), isTrue);
    await migrator().run();
    expect(await migrator().shouldPrompt(), isFalse);
    expect(await target.notes.byId('moi'), isNotNull);
  });

  test('hai tài khoản lần lượt: tài khoản sau KHÔNG bị hỏi và không nhận dữ liệu local của người trước', () async {
    await seed();
    await migrator().run();
    final other = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u2');
    addTearDown(other.close);
    final m2 = migrator(to: other, uid: 'u2');
    expect(await m2.shouldPrompt(), isFalse);
    await source.notes.insert(rec('moi'));
    expect(await m2.shouldPrompt(), isFalse, reason: 'đã xử lý cho tài khoản khác thì không hỏi tài khoản này');
    expect(await other.notes.listActive(), isEmpty);
  });

  test('hai tài khoản có DB riêng không lẫn nhau khi cùng đưa (kho dấu riêng)', () async {
    await seed();
    final other = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u2');
    addTearDown(other.close);
    await migrator(to: other, uid: 'u2', st: InMemoryLocalMigrationStore()).run();
    expect((await other.notes.listActive()).length, 2);
    expect(await target.notes.listActive(), isEmpty);
  });

  test('dấu đã xử lý chỉ lưu băm của uid, không lưu uid thô; đọc lại được sau khi khởi động lại', () async {
    await seed();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final prefsStore = PrefsLocalMigrationStore(prefs);
    await migrator(uid: 'uid-bi-mat-123', st: prefsStore).run();
    final raw = jsonEncode({for (final k in prefs.getKeys()) k: prefs.get(k)});
    expect(raw.contains('uid-bi-mat-123'), isFalse);
    final mark = (await prefsStore.read())!;
    expect(mark.uidHash, hashUid('uid-bi-mat-123'));
    expect(mark.uidHash, isNot('uid-bi-mat-123'));
    expect(mark.state, LocalMigrationState.done);
    expect((await PrefsLocalMigrationStore(prefs).read())!.uidHash, mark.uidHash);
  });

  test('kho prefs: chưa có thì null; ghi rồi đọc lại đúng từng trường; dữ liệu hỏng coi như chưa có', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s = PrefsLocalMigrationStore(prefs);
    expect(await s.read(), isNull);
    await s.write(const LocalMigrationMark(uidHash: 'h', state: LocalMigrationState.inProgress, sourceCount: 7, sourceNewestMs: 99, doneAtMs: null));
    final back = (await s.read())!;
    expect((back.uidHash, back.state, back.sourceCount, back.sourceNewestMs, back.doneAtMs), ('h', LocalMigrationState.inProgress, 7, 99, null));
    await prefs.setString('local_migration_mark', '{không phải json');
    expect(await s.read(), isNull);
  });
}

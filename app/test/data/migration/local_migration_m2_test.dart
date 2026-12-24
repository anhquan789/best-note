import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q179 (lát M2): phần logic của hộp hỏi: ghi chú khóa được SAO sang tài khoản dạng "chỉ ở máy này" (không vào outbox),
/// đếm trước khi hỏi, "Không đưa" ghi dấu, tiếp tục lượt dở, báo tiến độ qua `run(onProgress)`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final t0 = DateTime.utc(2026, 5, 1, 9);
  late AppDatabase source, target;
  late InMemoryLocalMigrationStore store;
  var locked = <String>{};
  var opSeq = 0;

  setUp(() {
    opSeq = 0;
    locked = {};
    source = AppDatabase(NativeDatabase.memory());
    target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    store = InMemoryLocalMigrationStore();
    addTearDown(source.close);
    addTearDown(target.close);
  });

  LocalDataMigrator migrator({LocalMigrationHook? onBatch, String uid = 'u1'}) => LocalDataMigrator(
        source: source,
        target: target,
        uid: uid,
        outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'op${++opSeq}'),
        isLocked: locked.contains,
        store: store,
        batchSize: 1,
        onBatch: onBatch,
      );

  NoteRecord rec(String id, {DateTime? deletedAt}) => NoteRecord(
        doc: NoteDocument(id: id, title: 'T $id', folderId: '', revision: 4, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'nd $id')]),
        updatedAt: t0,
        pinned: false,
        colorIndex: 0,
        icon: '',
        authorId: 'local',
        tagIds: const [],
        deletedAt: deletedAt,
        deletedBy: deletedAt == null ? '' : 'local',
      );

  Future<void> seed() async {
    await source.notes.insert(rec('n1'));
    await source.notes.insert(rec('n2'));
    await source.notes.insert(rec('n3', deletedAt: t0));
    await source.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc', dueDate: DateTime.utc(2026, 5, 2), assigneeId: 'local', revision: 3));
    await source.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n1', name: 'a.pdf', sizeBytes: 3, addedBy: 'local', addedAt: t0, status: AttachmentStatus.local, localPath: '/x/a.pdf'));
  }

  Future<List<OutboxOp>> pending() => target.outbox.byStatus(OutboxStatus.pending);

  test('ghi chú khóa được SAO sang tài khoản nhưng không vào outbox (chỉ ở máy này); ghi chú thường vẫn vào outbox', () async {
    await seed();
    locked = {'n1'};
    final r = await migrator().run();
    expect(r.notes, 1, reason: 'chỉ đếm ghi chú sẽ đồng bộ');
    expect(r.lockedNoteIds, ['n1'], reason: 'danh sách ghi chú khóa đã sao dạng chỉ ở máy này');
    final copy = await target.notes.byId('n1');
    expect(copy, isNotNull);
    expect(copy!.doc.title, 'T n1');
    expect(copy.authorId, 'u1');
    expect([for (final o in await pending()) if (o.entity == 'note') o.entityId], ['n2'], reason: 'n1 không bao giờ vào outbox');
    expect((await target.attachments.forNote('n1')).map((a) => a.id), ['a1'], reason: 'tệp đính kèm của ghi chú khóa đi theo bản sao');
    expect(await source.notes.byId('n1'), isNotNull, reason: 'DB local giữ nguyên');
  });

  test('chạy lại sau khi sao ghi chú khóa: không nhân đôi, vẫn không có thao tác outbox cho ghi chú khóa', () async {
    await seed();
    locked = {'n1'};
    await migrator().run();
    final r2 = await migrator().run();
    expect(r2.skippedExisting, greaterThanOrEqualTo(2));
    expect([for (final o in await pending()) if (o.entity == 'note') o.entityId], ['n2']);
  });

  test('preview: đếm ghi chú (cả khóa, không tính thùng rác), việc, sự kiện để hỏi người dùng', () async {
    await seed();
    locked = {'n1'};
    final p = await migrator().preview();
    expect((p.notes, p.tasks, p.events), (2, 1, 0));
  });

  test('"Không đưa": ghi dấu đã xử lý nên không hỏi lại, DB local không đổi, tài khoản không có gì; có bản ghi mới thì hỏi lại', () async {
    await seed();
    final m = migrator();
    expect(await m.shouldPrompt(), true);
    await m.decline();
    expect(await m.shouldPrompt(), false);
    expect(await target.notes.listActive(), isEmpty);
    expect(await source.notes.byId('n1'), isNotNull);
    await source.notes.insert(rec('n9'));
    expect(await migrator().shouldPrompt(), true, reason: 'local có bản ghi mới');
    expect(await migrator(uid: 'u2').shouldPrompt(), false, reason: 'tài khoản khác không được hỏi');
  });

  test('lượt dở (bị ngắt) của chính tài khoản này: lần mở sau vẫn hỏi để tiếp tục, dù local không có gì mới', () async {
    await seed();
    await expectLater(migrator(onBatch: (_) async => throw StateError('tắt app')).run(), throwsStateError);
    expect((await store.read())!.state, LocalMigrationState.inProgress);
    expect(await migrator().shouldPrompt(), true);
    final r = await migrator().run();
    expect(r.complete, true);
    expect(await migrator().shouldPrompt(), false);
    expect(await target.notes.byId('n2'), isNotNull);
  });

  test('run(onProgress) báo tiến độ từng lô, cùng với onBatch của hàm dựng', () async {
    await seed();
    final seen = <String>[];
    await migrator().run(onProgress: (p) async => seen.add('${p.stage}:${p.done}/${p.total}'));
    expect(seen, contains('notes:2/2'));
    expect(seen, contains('tasks:1/1'));
  });
}

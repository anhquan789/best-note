import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:best_note/data/local/local_workspace_store.dart' show localWorkspaceId;
import 'package:best_note/data/repositories/note_documents_repository.dart' show NoteFate;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// Q189: chọn không gian chung ở bảng chuyển thì mọi màn nội dung (ghi chú, thư mục, thẻ, mẫu, lịch, việc, tìm kiếm, thùng rác) đọc/ghi đúng không gian đó
/// (qua `AppDatabase.view`), outbox ghi vào đúng không gian; đồng bộ/chuyển dữ liệu vẫn dùng DB gốc (`baseDatabaseProvider`).
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late sql.Database raw;
  setUp(() => raw = sql.sqlite3.openInMemory());
  tearDown(() => raw.close());

  final t0 = DateTime.utc(2026, 10, 21, 7);
  NoteRecord rec(String id, String title) => NoteRecord(
        doc: NoteDocument(id: id, title: title, folderId: '', revision: 1, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'nd')]),
        updatedAt: t0,
        pinned: false,
        colorIndex: 0,
        icon: '',
        authorId: 'u1',
        tagIds: const [],
      );

  ProviderContainer make({String? cloudUid = 'u1'}) {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue(cloudUid),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  void open(ProviderContainer c, String wid) => c.read(currentWorkspaceIdProvider.notifier).set(wid);

  test('không gian cá nhân (p_<uid>, local-ws) dùng thẳng DB gốc', () {
    final c = make();
    for (final id in ['local-ws', 'p_u1']) {
      open(c, id);
      expect(c.read(appDatabaseProvider).workspaceId, 'p_u1');
      expect(identical(c.read(appDatabaseProvider), c.read(baseDatabaseProvider)), isTrue);
    }
  });

  test('chọn không gian chung: appDatabaseProvider là khung nhìn của đúng không gian, DB gốc vẫn là cá nhân', () {
    final c = make();
    open(c, 'w1');
    expect(c.read(appDatabaseProvider).workspaceId, 'w1');
    expect(c.read(baseDatabaseProvider).workspaceId, 'p_u1');
    open(c, 'w2');
    expect(c.read(appDatabaseProvider).workspaceId, 'w2');
    expect(c.read(baseDatabaseProvider).workspaceId, 'p_u1');
    open(c, 'local-ws');
    expect(c.read(appDatabaseProvider).workspaceId, 'p_u1');
  });

  test('không chạy quản trị trên máy chủ (bản giả/cục bộ): không đổi DB dù id là w1', () {
    final c = make(cloudUid: null);
    open(c, 'w1');
    expect(c.read(appDatabaseProvider).workspaceId, 'p_u1');
  });

  test('ghi chú tạo ở w1 không hiện ở không gian cá nhân và ngược lại (qua repository danh sách)', () async {
    final c = make();
    open(c, 'w1');
    await c.read(appDatabaseProvider).notes.insert(rec('nw', 'Của nhóm'));
    open(c, 'local-ws');
    await c.read(appDatabaseProvider).notes.insert(rec('np', 'Cá nhân'));
    Future<List<String>> titles() async => [for (final n in (await c.read(notesRepositoryProvider).loadNotes()).notes) n.title];
    expect(await titles(), ['Cá nhân']);
    open(c, 'w1');
    expect(await titles(), ['Của nhóm']);
    expect(await c.read(baseDatabaseProvider).notes.byId('nw'), isNull);
  });

  test('outbox ghi đúng không gian đang mở; DB gốc không thấy thao tác của w1', () async {
    final c = make();
    open(c, 'w1');
    await c.read(outboxRecorderProvider).record(entity: 'note', entityId: 'nw', kind: OutboxKind.create, payload: const {}, baseRevision: 0);
    expect((await c.read(appDatabaseProvider).outbox.byStatus(OutboxStatus.pending)).map((o) => o.entityId), ['nw']);
    expect(await c.read(baseDatabaseProvider).outbox.byStatus(OutboxStatus.pending), isEmpty);
  });

  test('đổi không gian khi đang mở trình soạn: lưu vẫn vào không gian của ghi chú, không ghi nhầm sang không gian mới', () async {
    final c = make();
    open(c, 'w1');
    await c.read(appDatabaseProvider).notes.insert(rec('nw', 'Gốc'));
    const args = EditorArgs(noteId: 'nw');
    final sub = c.listen(editorProvider(args), (_, _) {});
    addTearDown(sub.close);
    await c.read(editorProvider(args).future);
    open(c, 'local-ws');
    final ed = c.read(editorProvider(args).notifier);
    ed.setTitle('Sửa sau khi đổi không gian');
    await ed.flush();
    expect((await c.read(baseDatabaseProvider).notes.byId('nw')), isNull, reason: 'không tạo/ghi vào cá nhân');
    final w1 = AppDatabase.view(c.read(baseDatabaseProvider), 'w1');
    expect((await w1.notes.byId('nw'))!.doc.title, 'Sửa sau khi đổi không gian');
  });

  group('bị đuổi khi đang soạn (review Q189 phần 2)', () {
    test('ghi chú đã có: không ghi vào không gian đã mất, chữ còn nguyên trên màn, báo lưu lỗi', () async {
      final c = make();
      open(c, 'w1');
      await c.read(appDatabaseProvider).notes.insert(rec('nw', 'Gốc'));
      const args = EditorArgs(noteId: 'nw');
      final sub = c.listen(editorProvider(args), (_, _) {});
      addTearDown(sub.close);
      await c.read(editorProvider(args).future);
      c.read(lostWorkspaceIdsProvider.notifier).add('w1');
      final ed = c.read(editorProvider(args).notifier);
      ed.setTitle('Chữ đang gõ');
      await ed.flush();
      final w1 = AppDatabase.view(c.read(baseDatabaseProvider), 'w1');
      expect((await w1.notes.byId('nw'))!.doc.title, 'Gốc');
      expect(c.read(editorProvider(args)).requireValue.save, SaveStatus.failed);
      expect(c.read(editorProvider(args)).requireValue.doc.title, 'Chữ đang gõ');
    });

    test('ghi chú mới chưa lưu: không create() vào không gian đã mất, không có thao tác chờ mồ côi', () async {
      final c = make();
      open(c, 'w1');
      const args = EditorArgs();
      final sub = c.listen(editorProvider(args), (_, _) {});
      addTearDown(sub.close);
      await c.read(editorProvider(args).future);
      c.read(lostWorkspaceIdsProvider.notifier).add('w1');
      final ed = c.read(editorProvider(args).notifier);
      ed.setTitle('Ghi chú mới');
      await ed.flush();
      final w1 = AppDatabase.view(c.read(baseDatabaseProvider), 'w1');
      expect(await w1.notes.listActive(), isEmpty);
      expect(await w1.outbox.byStatus(OutboxStatus.pending), isEmpty);
      expect(c.read(editorProvider(args)).requireValue.save, SaveStatus.failed);
      expect(c.read(editorProvider(args)).requireValue.doc.title, 'Ghi chú mới');
    });

    test('"Giữ thành ghi chú mới" sau khi bị gỡ: chữ thành ghi chú ở không gian cá nhân, không vào không gian đã mất', () async {
      final c = make();
      open(c, 'w1');
      await c.read(appDatabaseProvider).notes.insert(rec('nw', 'Gốc'));
      const args = EditorArgs(noteId: 'nw');
      final sub = c.listen(editorProvider(args), (_, _) {});
      addTearDown(sub.close);
      await c.read(editorProvider(args).future);
      // Bị gỡ: hub xóa dữ liệu không gian, app về không gian cá nhân.
      c.read(lostWorkspaceIdsProvider.notifier).add('w1');
      await c.read(baseDatabaseProvider).purgeWorkspace('w1');
      final ed = c.read(editorProvider(args).notifier);
      ed.setTitle('Chữ đang gõ');
      await ed.flush(); // lưu lỗi vì đã mất quyền
      c.read(localWriteTickProvider.notifier).bump(); // hub vừa xóa dữ liệu: màn sửa đọc lại số phận ghi chú, thấy đã xóa hẳn
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(c.read(editorProvider(args)).requireValue.fate, NoteFate.purged);
      open(c, localWorkspaceId);
      final id = await ed.keepAsNew();
      expect(id, isNotNull, reason: 'chữ phải giữ lại được, không báo "chưa làm được"');
      final personal = c.read(baseDatabaseProvider);
      expect([for (final n in await personal.notes.listActive()) n.doc.title], ['Chữ đang gõ']);
      final w1 = AppDatabase.view(c.read(baseDatabaseProvider), 'w1');
      expect(await w1.notes.listActive(), isEmpty);
      expect(await w1.outbox.byStatus(OutboxStatus.pending), isEmpty, reason: 'không có thao tác chờ mồ côi ở không gian đã mất');
    });

    test('không gian khác (còn quyền) vẫn lưu bình thường', () async {
      final c = make();
      open(c, 'w1');
      await c.read(appDatabaseProvider).notes.insert(rec('nw', 'Gốc'));
      const args = EditorArgs(noteId: 'nw');
      final sub = c.listen(editorProvider(args), (_, _) {});
      addTearDown(sub.close);
      await c.read(editorProvider(args).future);
      c.read(lostWorkspaceIdsProvider.notifier).add('w9');
      final ed = c.read(editorProvider(args).notifier);
      ed.setTitle('Vẫn lưu');
      await ed.flush();
      expect((await AppDatabase.view(c.read(baseDatabaseProvider), 'w1').notes.byId('nw'))!.doc.title, 'Vẫn lưu');
    });
  });
}

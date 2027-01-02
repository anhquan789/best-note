import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../db/db_helper.dart' show t0;

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Review Q189 phần 1: những nơi PHẢI theo DB gốc (cá nhân) không được bị kéo theo không gian đang mở.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late sql.Database raw;
  setUp(() => raw = sql.sqlite3.openInMemory());
  tearDown(() => raw.close());

  ProviderContainer make() {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
    ]);
    addTearDown(c.dispose);
    c.read(currentWorkspaceIdProvider.notifier).set('w1');
    return c;
  }

  Future<List<OutboxOp>> ops(AppDatabase db) => db.outbox.byStatus(OutboxStatus.pending);

  test('1. đang mở w1: lượt đưa dữ liệu local và hoàn tác ghi outbox ở DB gốc, outbox của w1 rỗng', () async {
    final c = make();
    final base = c.read(baseDatabaseProvider);
    final w1 = AppDatabase.view(base, 'w1');
    final source = AppDatabase(NativeDatabase.memory());
    addTearDown(source.close);
    await source.notes.insert(NoteRecord(
      doc: NoteDocument(id: 'n1', title: 'Cá nhân', folderId: '', revision: 3, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'x')]),
      updatedAt: t0,
      pinned: false,
      colorIndex: 0,
      icon: '',
      authorId: 'local',
      tagIds: const [],
    ));
    final m = c.read(localMigratorBuilderProvider)(source: source, uid: 'u1', store: InMemoryLocalMigrationStore());
    await m.run();
    expect((await ops(base)).map((o) => o.entityId), contains('n1'));
    expect(await ops(w1), isEmpty, reason: 'không để thao tác của cá nhân lọt vào outbox của không gian chung');
    expect(await base.notes.byId('n1'), isNotNull);
    expect(await w1.notes.byId('n1'), isNull);
    await base.outbox.removeForEntity('note', 'n1'); // giả lập đã gửi lên máy chủ
    await m.undo();
    expect(await ops(w1), isEmpty);
  });

  test('3. bộ gộp xung đột của bộ máy đồng bộ gốc gắn DB gốc; màn hình vẫn theo không gian đang mở', () {
    final c = make();
    final base = c.read(baseDatabaseProvider);
    expect(c.read(baseConflictResolverProvider).db, same(base));
    expect(c.read(baseConflictResolverProvider).recorder.db, same(base));
    expect(c.read(baseFieldConflictResolverProvider).db, same(base));
    expect(c.read(baseFieldConflictResolverProvider).recorder.db, same(base));
    expect(c.read(conflictResolverProvider).db.workspaceId, 'w1');
    expect(c.read(fieldConflictResolverProvider).db.workspaceId, 'w1');
  });

  test('4. đếm thao tác bị từ chối ở không gian khác tính từ DB gốc, không từ không gian đang mở', () async {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
      syncStatusProvider.overrideWith((ref) => const Stream.empty()),
    ]);
    addTearDown(c.dispose);
    c.read(currentWorkspaceIdProvider.notifier).set('w1');
    final base = c.read(baseDatabaseProvider);
    final w1 = AppDatabase.view(base, 'w1');
    OutboxOp rejected(String id) => OutboxOp(opId: id, entity: 'note', entityId: id, kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0, status: OutboxStatus.rejected);
    for (final (db, id) in [(base, 'pa'), (base, 'pb'), (w1, 'wa')]) {
      await db.outbox.enqueue(rejected(id));
      await db.outbox.markRejected(id, reason: 'x');
    }
    expect(await c.read(sharedRejectedCountProvider.future), 1, reason: 'chỉ thao tác của w1 là "ở không gian khác" so với DB gốc');
  });

  test('5. đổi tên hồ sơ khi đang ở w1 ghi vào DB gốc, không vào outbox của w1', () {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
    ]);
    addTearDown(c.dispose);
    c.read(currentWorkspaceIdProvider.notifier).set('w1');
    final own = c.read(ownMembersRepositoryProvider) as DriftMembersRepository;
    final base = c.read(baseDatabaseProvider);
    expect(own.db, same(base));
    expect(own.outbox!.db, same(base));
  });
}

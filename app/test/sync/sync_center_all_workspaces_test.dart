import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Repo extends FakeWorkspaceAdminRepository {
  @override
  Future<List<WorkspaceSummary>> loadAll() async => const [
        WorkspaceSummary(id: 'local-ws', name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
        WorkspaceSummary(id: 'w1', name: 'Một', initial: 'M', colorIndex: 1, role: WorkspaceRole.editor),
        WorkspaceSummary(id: 'w2', name: 'Hai', initial: 'H', colorIndex: 2, role: WorkspaceRole.editor),
      ];
}

/// Q189 phần 2b: Trung tâm đồng bộ — danh sách hàng đợi/xung đột/bị từ chối khớp số đếm của MỌI không gian và mở được chi tiết (chuyển đúng không gian).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late sql.Database raw;
  setUp(() => raw = sql.sqlite3.openInMemory());
  tearDown(() => raw.close());
  final t0 = DateTime.utc(2026, 11, 1);

  OutboxOp op(String id) => OutboxOp(opId: id, entity: 'note', entityId: 'n$id', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: t0);

  Future<ProviderContainer> make() async {
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      cloudAdminUidProvider.overrideWithValue('u1'),
      workspaceAdminRepositoryProvider.overrideWithValue(_Repo()),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase.opened(raw, closeUnderlyingOnClose: false)),
      syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.pending))),
    ]);
    addTearDown(c.dispose);
    final base = c.read(baseDatabaseProvider);
    await base.outbox.enqueue(op('p1'));
    await base.outbox.markRejected('p1', reason: 'r');
    final w1 = AppDatabase.view(base, 'w1'), w2 = AppDatabase.view(base, 'w2');
    await w1.outbox.enqueue(op('a1'));
    await w1.outbox.enqueue(op('a2'));
    await w1.outbox.markRejected('a2', reason: 'r');
    await w2.outbox.enqueue(op('b1'));
    await w2.outbox.markConflict('b1', remotePayload: '{}');
    await w2.outbox.enqueue(op('b2'));
    await c.read(workspacesProvider.future);
    return c;
  }

  test('byStatusEverywhere trả thao tác của mọi không gian kèm mã không gian, theo thứ tự xếp hàng', () async {
    final c = await make();
    final all = await c.read(baseDatabaseProvider).outbox.byStatusEverywhere(OutboxStatus.pending);
    expect([for (final r in all) (r.workspaceId, r.op.opId)], [('p_u1', 'p1')].take(0).toList() + [('w1', 'a1'), ('w2', 'b2')]);
    expect(await c.read(baseDatabaseProvider).outbox.workspaceOfOp('b1'), 'w2');
    expect(await c.read(baseDatabaseProvider).outbox.workspaceOfOp('khong-co'), isNull);
  });

  test('mở w1: hàng đợi, bị từ chối, xung đột liệt kê của mọi không gian (nơi đang mở xếp trước) — khớp số đếm', () async {
    final c = await make();
    await c.read(workspacesProvider.notifier).switchTo('w1');
    expect([for (final o in await c.read(syncQueueProvider.future)) o.opId], ['a1', 'b2']);
    expect(await c.read(rejectedOpIdsProvider.future), ['a2', 'p1']);
    expect(await c.read(conflictOpIdsProvider.future), ['b1']);
    expect(await c.read(baseDatabaseProvider).outbox.countRejectedElsewhere(), 1, reason: 'số đếm "nơi khác" vẫn đúng với danh sách');
  });

  test('syncOpOpenerProvider: mở thao tác của không gian khác thì chuyển sang đúng không gian (cả về cá nhân) rồi mới mở', () async {
    final c = await make();
    await c.read(workspacesProvider.notifier).switchTo('w1');
    final open = c.read(syncOpOpenerProvider);
    await open('b1');
    expect(c.read(currentWorkspaceIdProvider), 'w2');
    await open('a2');
    expect(c.read(currentWorkspaceIdProvider), 'w1');
    await open('p1');
    expect(c.read(currentWorkspaceIdProvider), 'local-ws');
    await open('p1');
    expect(c.read(currentWorkspaceIdProvider), 'local-ws', reason: 'đã ở đúng nơi thì không đổi');
    await open('khong-co');
    expect(c.read(currentWorkspaceIdProvider), 'local-ws');
  });
}

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
        WorkspaceSummary(id: 'w2', name: 'Hai', initial: 'H', colorIndex: 2, role: WorkspaceRole.viewer),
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
    expect([for (final r in all) (r.workspaceId, r.op.opId)], [('w1', 'a1'), ('w2', 'b2')]);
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

  test('đang là người xem ở w2, mở thao tác của không gian cá nhân: vai về chủ sở hữu, không khóa ghi chú cá nhân', () async {
    final c = await make();
    await c.read(workspacesProvider.notifier).switchTo('w2');
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    await c.read(syncOpOpenerProvider)('p1');
    expect(c.read(currentWorkspaceIdProvider), 'local-ws');
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);
  });

  test('đang mở cá nhân: đếm được xung đột ở không gian khác', () async {
    final c = await make();
    expect(await c.read(baseDatabaseProvider).outbox.countElsewhere(OutboxStatus.conflict), 1);
    expect(await c.read(sharedConflictCountProvider.future), 1);
  });

  for (final kind in ['conflict', 'rejected']) {
    testWidgets('chỉ không gian khác có mục "$kind": hàng vẫn hiện số và chạm được, mở đúng thao tác', (tester) async {
      final opened = <String>[];
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SyncStatusPage())),
        GoRoute(path: '/notes/sync/$kind/:id', builder: (_, s) => Text('chi tiết ${s.pathParameters['id']}')),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.synced))),
          syncQueueProvider.overrideWith((ref) async => const <OutboxOp>[]),
          sharedRejectedCountProvider.overrideWith((ref) async => kind == 'rejected' ? 2 : 0),
          sharedConflictCountProvider.overrideWith((ref) async => kind == 'conflict' ? 2 : 0),
          rejectedOpIdsProvider.overrideWith((ref) async => ['x1']),
          conflictOpIdsProvider.overrideWith((ref) async => ['x1']),
          syncOpOpenerProvider.overrideWithValue((id) async => opened.add(id)),
        ],
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final row = find.byKey(ValueKey('sync-row-$kind'));
      expect(find.descendant(of: row, matching: find.text('2')), findsOneWidget);
      expect(find.text(lookupAppLocalizations(const Locale('vi')).syncHeadSynced), findsNothing);
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(opened, ['x1']);
      expect(find.text('chi tiết x1'), findsOneWidget);
    });
  }
}

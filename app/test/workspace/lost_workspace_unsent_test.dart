import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

/// Q319: bị đưa ra khỏi không gian chung thì dữ liệu máy vẫn bị xóa, nhưng phải nói rõ có bao nhiêu thay đổi chưa gửi không được giữ lại.
class _Repo extends FakeWorkspaceAdminRepository {
  _Repo() : super(now: () => DateTime.utc(2026, 12, 27));
  var items = <WorkspaceSummary>[
    const WorkspaceSummary(id: 'ws1', name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
    const WorkspaceSummary(id: 'w1', name: 'Studio Hoa Mai', initial: 'S', colorIndex: 1, role: WorkspaceRole.editor),
  ];
  @override
  Future<List<WorkspaceSummary>> loadAll() async => List.of(items);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final t0 = DateTime.utc(2026, 12, 27, 8);
  final vi = lookupAppLocalizations(const Locale('vi'));

  test('hub đếm thao tác chưa gửi và bị từ chối trước khi xóa, cộng cả nhiều nơi, và báo trước khi xóa', () async {
    final db = memoryDb();
    addTearDown(db.close);
    Future<void> seed(String wid, String id) => AppDatabase.view(db, wid).outbox.enqueue(OutboxOp(opId: id, entity: 'note', entityId: id, kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: t0));
    await seed('w1', 'a');
    await seed('w1', 'b');
    await seed('w1', 'c');
    await AppDatabase.view(db, 'w1').outbox.markRejected('c', reason: 'permission');
    await seed('w2', 'd');
    final left = <String, int>{};
    final r = await WorkspaceSyncHub(base: db, store: InMemoryDocStore(), uid: 'u1', now: () => t0, beforePurge: (wid) => left[wid] = 0).syncAll();
    expect(r.purged.toSet(), {'w1', 'w2'});
    expect(r.unsentLost, 4);
    expect(left.keys.toSet(), {'w1', 'w2'});
    expect(await db.knownWorkspaceIds(), isEmpty);
  });

  test('không có thao tác chờ thì số mất là 0', () async {
    final db = memoryDb();
    addTearDown(db.close);
    await AppDatabase.view(db, 'w1').syncDeferred.add('notes', 'x');
    final r = await WorkspaceSyncHub(base: db, store: InMemoryDocStore(), uid: 'u1', now: () => t0).syncAll();
    expect((r.purged.length, r.unsentLost), (1, 0));
  });

  Future<ProviderContainer> show(WidgetTester tester) async {
    final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true), workspaceAdminRepositoryProvider.overrideWithValue(_Repo()), workspaceAbsentCheckProvider.overrideWithValue(() async {})]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, builder: (context, child) => WorkspaceNoticeHost(child: child!), home: const Scaffold(body: Text('HOME'))),
    ));
    await c.read(workspacesProvider.future);
    return c;
  }

  Future<void> lose(WidgetTester tester, ProviderContainer c, int unsent) async {
    c.read(lostUnsentProvider.notifier).add(unsent);
    await c.read(workspaceLostHandlerProvider)({'w1'});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('đang mở nơi bị mất và còn 3 thay đổi chưa gửi: câu báo nói rõ con số', (tester) async {
    final c = await show(tester);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    await lose(tester, c, 3);
    expect(find.text(vi.wsLostNoticeUnsent('Studio Hoa Mai', 3)), findsOneWidget);
    // Chỉ một câu: không kèm câu cũ, cũng không kèm câu của trường hợp "ở nơi khác".
    expect(find.text(vi.wsLostNotice('Studio Hoa Mai')), findsNothing);
    expect(find.text(vi.wsLostUnsentElsewhere(3)), findsNothing);
    expect(c.read(lostUnsentProvider), 0);
  });

  testWidgets('không còn gì chưa gửi: câu cũ', (tester) async {
    final c = await show(tester);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    await lose(tester, c, 0);
    expect(find.text(vi.wsLostNotice('Studio Hoa Mai')), findsOneWidget);
  });

  testWidgets('đang ở nơi khác: vẫn báo phần chưa gửi bị mất', (tester) async {
    final c = await show(tester);
    await lose(tester, c, 2);
    expect(find.text(vi.wsLostUnsentElsewhere(2)), findsOneWidget);
    expect(c.read(lostUnsentProvider), 0);
  });
}

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart' show localWorkspaceId;
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart' show LocalWorkspaceStore;
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../support/fake_functions_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/wait_until.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

class _Repo extends FakeWorkspaceAdminRepository {
  List<WorkspaceSummary> items = [
    const WorkspaceSummary(id: localWorkspaceId, name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
    const WorkspaceSummary(id: 'w1', name: 'Studio Hoa Mai', initial: 'S', colorIndex: 1, role: WorkspaceRole.viewer),
  ];
  @override
  Future<List<WorkspaceSummary>> loadAll() async => List.of(items);
}

class _OfflineStore extends InMemoryDocStore {
  bool offline = false;
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => offline ? Future.error(const DocUnavailable()) : super.list(collectionPath, limit: limit);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.viewer;
}

/// Q189 phần 2a: bị đuổi/không gian bị xóa khi đang mở thì về không gian cá nhân (vai theo không gian cá nhân), có thông báo.
void main() {
  late _Repo repo;
  var absentChecks = 0;
  ProviderContainer make() {
    repo = _Repo();
    absentChecks = 0;
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      workspaceAdminRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(_Owner.new),
      workspaceAbsentCheckProvider.overrideWithValue(() async => absentChecks++),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  /// Chỉ cho ca khẳng định "không đổi gì"; ca có kết quả dương dùng waitUntil.
  Future<void> settle() => settleFor(const Duration(milliseconds: 50));

  test('đang mở w1 (vai người xem) rồi bị gỡ khỏi w1: về cá nhân, vai là chủ sở hữu (không khóa ghi chú cá nhân), có thông báo tên không gian', () async {
    final c = make();
    c.listen(workspaceGuardProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    repo.items = [repo.items.first, const WorkspaceSummary(id: 'w1', name: 'Studio Hoa Mai', initial: 'S', colorIndex: 1, role: WorkspaceRole.viewer, removed: true)];
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await waitUntil(() => c.read(currentWorkspaceIdProvider) == localWorkspaceId);
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    expect(c.read(workspaceNoticeProvider), 'Studio Hoa Mai');
  });

  test('không gian vắng khỏi danh sách: KHÔNG kết luận bị đuổi, chỉ xin một lượt đồng bộ để hub (máy chủ xác nhận) quyết định', () async {
    final c = make();
    c.listen(workspaceGuardProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    repo.items = [repo.items.first];
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await settle();
    expect(c.read(currentWorkspaceIdProvider), 'w1');
    expect(c.read(workspaceNoticeProvider), isNull);
    expect(absentChecks, 1);
  });

  test('bản cloud ngoại tuyến (loadAll chỉ trả không gian trên máy): không bị đá về cá nhân', () async {
    SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
    final store = _OfflineStore();
    final cloud = CloudWorkspaceAdminRepository(
      local: LocalWorkspaceAdminRepository(LocalWorkspaceStore(await SharedPreferences.getInstance())),
      store: store,
      functions: FakeFunctionsGateway(),
      uid: 'me',
      wipe: (_) async {},
      now: () => DateTime.utc(2026),
    );
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      workspaceAdminRepositoryProvider.overrideWithValue(cloud),
      workspaceAbsentCheckProvider.overrideWithValue(() async => absentChecks++),
    ]);
    addTearDown(c.dispose);
    c.listen(workspaceGuardProvider, (_, _) {});
    c.read(currentWorkspaceIdProvider.notifier).set('b');
    await c.read(workspacesProvider.future);
    store.offline = true;
    c.invalidate(workspacesProvider);
    final list = await c.read(workspacesProvider.future);
    await settle();
    expect(list.any((w) => w.id == 'b'), isFalse, reason: 'ngoại tuyến chỉ có không gian trên máy');
    expect(c.read(currentWorkspaceIdProvider), 'b');
    expect(c.read(workspaceNoticeProvider), isNull);
  });

  test('handler: người dùng vừa chuyển nơi khác trong lúc chờ danh sách thì không kéo về cá nhân, không báo', () async {
    final c = make();
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    final f = c.read(workspaceLostHandlerProvider)({'w1'});
    c.read(currentWorkspaceIdProvider.notifier).set('w2');
    await f;
    expect(c.read(currentWorkspaceIdProvider), 'w2');
    expect(c.read(workspaceNoticeProvider), isNull);
  });

  test('handler: làm mới danh sách (bảng chuyển hết thấy nơi vừa mất) và ghi nhận nơi đã mất', () async {
    final c = make();
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    repo.items = [repo.items.first];
    await c.read(workspaceLostHandlerProvider)({'w1'});
    final list = await c.read(workspacesProvider.future);
    expect(list.any((w) => w.id == 'w1'), isFalse);
    expect(c.read(lostWorkspaceIdsProvider), {'w1'});
  });

  test('bị đuổi rồi được mời lại: nơi đó không còn bị coi là đã mất (trình soạn lưu lại được)', () async {
    final c = make();
    c.listen(workspaceGuardProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    final w1 = repo.items.last;
    repo.items = [repo.items.first];
    await c.read(workspaceLostHandlerProvider)({'w1'});
    await c.read(workspacesProvider.future);
    await waitUntil(() => c.read(lostWorkspaceIdsProvider).contains('w1'));
    expect(c.read(lostWorkspaceIdsProvider), {'w1'});
    repo.items = [repo.items.first, w1];
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await waitUntil(() => c.read(lostWorkspaceIdsProvider).isEmpty);
    expect(c.read(lostWorkspaceIdsProvider), isEmpty);
  });

  test('đang ở cá nhân, hoặc w1 còn nguyên: không đổi gì, không thông báo', () async {
    final c = make();
    c.listen(workspaceGuardProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await settle();
    expect(c.read(currentWorkspaceIdProvider), 'w1');
    expect(c.read(workspaceNoticeProvider), isNull);
  });

  test('hub báo đã xóa dữ liệu của không gian đang mở: về cá nhân có thông báo; không gian khác thì không đụng', () async {
    final c = make();
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    await c.read(workspaceLostHandlerProvider)({'w9'});
    expect(c.read(currentWorkspaceIdProvider), 'w1');
    await c.read(workspaceLostHandlerProvider)({'w1'});
    await waitUntil(() => c.read(currentWorkspaceIdProvider) == localWorkspaceId);
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(c.read(workspaceNoticeProvider), 'Studio Hoa Mai');
  });

  testWidgets('máy chủ thông báo hiện một lần bằng SnackBar đúng ngôn ngữ rồi được xóa', (tester) async {
    final c = make();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => WorkspaceNoticeHost(child: child!),
        home: const Scaffold(body: Text('HOME')),
      ),
    ));
    c.read(workspaceNoticeProvider.notifier).set('Studio Hoa Mai');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(vi.wsLostNotice('Studio Hoa Mai')), findsOneWidget);
    expect(c.read(workspaceNoticeProvider), isNull);
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    c.read(workspaceNoticeProvider.notifier).set('');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(vi.wsLostNoticeUnknown), findsOneWidget);
  });
}

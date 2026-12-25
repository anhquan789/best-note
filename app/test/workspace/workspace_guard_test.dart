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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

class _Repo extends FakeWorkspaceAdminRepository {
  List<WorkspaceSummary> items = [
    const WorkspaceSummary(id: localWorkspaceId, name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
    const WorkspaceSummary(id: 'w1', name: 'Studio Hoa Mai', initial: 'S', colorIndex: 1, role: WorkspaceRole.viewer),
  ];
  @override
  Future<List<WorkspaceSummary>> loadAll() async => List.of(items);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.viewer;
}

/// Q189 phần 2a: bị đuổi/không gian bị xóa khi đang mở thì về không gian cá nhân (vai theo không gian cá nhân), có thông báo.
void main() {
  late _Repo repo;
  ProviderContainer make() {
    repo = _Repo();
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      workspaceAdminRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(_Owner.new),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

  test('đang mở w1 (vai người xem) rồi bị gỡ khỏi w1: về cá nhân, vai là chủ sở hữu (không khóa ghi chú cá nhân), có thông báo tên không gian', () async {
    final c = make();
    c.listen(workspaceGuardProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    repo.items = [repo.items.first, const WorkspaceSummary(id: 'w1', name: 'Studio Hoa Mai', initial: 'S', colorIndex: 1, role: WorkspaceRole.viewer, removed: true)];
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await settle();
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    expect(c.read(workspaceNoticeProvider), 'Studio Hoa Mai');
  });

  test('không gian biến mất khỏi danh sách (bị xóa): cũng về cá nhân, thông báo dùng tên đã biết trước đó', () async {
    final c = make();
    c.listen(workspaceGuardProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w1');
    repo.items = [repo.items.first];
    c.invalidate(workspacesProvider);
    await c.read(workspacesProvider.future);
    await settle();
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(c.read(workspaceNoticeProvider), 'Studio Hoa Mai');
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
    await settle();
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

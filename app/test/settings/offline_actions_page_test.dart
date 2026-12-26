import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/offline_actions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/data/providers/sync_providers.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

Future<ProviderContainer> pump(WidgetTester tester, {required WorkspaceRole role, required bool offline}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [connectivityServiceProvider.overrideWithValue(FakeConnectivityService(online: !offline)), syncBlockProvider.overrideWithValue(SyncBlock.none)]);
  addTearDown(c.dispose);
  c.read(currentRoleProvider.notifier).set(role);
  c.read(offlineProvider);
  await tester.pump();
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const OfflineActionsPage())));
  await tester.pump();
  return c;
}

/// SCR-SYNC-NEEDNET: màn "Cần mạng hay không?" báo đúng theo quyền và mạng hiện tại.
void main() {
  setUpAll(loadTestFonts);
  testWidgets('hai nhóm; có mạng thì báo "có mạng" thay vì biểu ngữ ngoại tuyến', (tester) async {
    await pump(tester, role: WorkspaceRole.owner, offline: false);
    expect(find.byKey(const Key('group-need')), findsOneWidget);
    expect(find.byKey(const Key('group-now')), findsOneWidget);
    expect(find.byKey(const Key('help-online')), findsOneWidget);
    expect(find.byKey(const Key('connectivity-offline')), findsNothing);
  });
  testWidgets('ngoại tuyến + đủ quyền + cần mạng: mở bảng "Cần mạng để …", Đã hiểu đóng', (tester) async {
    await pump(tester, role: WorkspaceRole.owner, offline: true);
    expect(find.byKey(const Key('connectivity-offline')), findsOneWidget);
    await tester.tap(find.byKey(const Key('action-ws-create')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('neednet-title')), findsOneWidget);
    expect(find.byKey(const Key('result-ws-create')), findsOneWidget);
    await tester.tap(find.byKey(const Key('neednet-ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('neednet-title')), findsNothing);
  });
  testWidgets('thiếu quyền thì báo quyền TRƯỚC, không mở bảng cần mạng', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer, offline: true);
    expect(find.byKey(const Key('perm-invite')), findsOneWidget);
    await tester.tap(find.byKey(const Key('action-invite')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('neednet-title')), findsNothing);
    expect(find.text(vi.connectivityNeedRole('Quản trị viên')), findsWidgets);
  });
  testWidgets('có mạng: thao tác cần mạng được phép', (tester) async {
    await pump(tester, role: WorkspaceRole.owner, offline: false);
    await tester.tap(find.byKey(const Key('action-ws-create')));
    await tester.pump();
    expect(find.text(vi.connectivityResultOnline), findsOneWidget);
    expect(find.byKey(const Key('neednet-title')), findsNothing);
  });
  testWidgets('ngoại tuyến: thao tác làm ngay vẫn được (đọc, sửa)', (tester) async {
    await pump(tester, role: WorkspaceRole.editor, offline: true);
    await tester.tap(find.byKey(const Key('action-edit')));
    await tester.pump();
    expect(find.text(vi.connectivityResultNow), findsOneWidget);
    expect(find.byKey(const Key('neednet-title')), findsNothing);
  });
}

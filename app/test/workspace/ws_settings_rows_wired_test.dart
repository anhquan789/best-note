import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/features/workspace_admin/ws_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';
import 'package:best_note/l10n/app_localizations.dart';


class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

Future<ProviderContainer> pump(
  WidgetTester tester, {
  required String start,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool release = false,
  FakeMembersRepository? members,
  WorkspaceAdminRepository? admin,
  bool dark = false,
  double scale = 1,
  String? meId,
  String lang = 'vi',
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (meId != null) meIdProvider.overrideWithValue(meId),
    membersRepositoryProvider.overrideWithValue(members ?? FakeMembersRepository()),
    if (admin != null) workspaceAdminRepositoryProvider.overrideWithValue(admin),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('SETTINGS'))),
    GoRoute(path: '/settings/members', builder: (_, _) => const Scaffold(body: Text('MEMBERS'))),
    GoRoute(path: '/settings/members/invite', builder: (_, _) => const Scaffold(body: Text('ROUTE:invite'))),
    GoRoute(path: '/settings/export', builder: (_, _) => const Scaffold(body: Text('ROUTE:export'))),
    GoRoute(path: '/settings/workspace', builder: (_, _) => const Scaffold(body: WsSettingsPage())),
    GoRoute(path: '/settings/workspace/transfer', builder: (_, _) => const Scaffold(body: Text('TRANSFER'))),
    GoRoute(path: '/settings/workspace/delete', builder: (_, _) => const Scaffold(body: Text('DELETE'))),
    GoRoute(path: '/settings/workspace/leave', builder: (_, _) => const Scaffold(body: Text('LEAVE'))),
    GoRoute(
      path: '/switcher',
      builder: (_, _) => Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => showWorkspaceSwitcher(c), child: const Text('mở')))),
    ),
  ]);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  return c;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}
final vi = lookupAppLocalizations(const Locale('vi'));


Finder k(String key) => find.byKey(Key(key));

Future<void> tapRow(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.pump();
  await tester.tap(k(key));
  await settle(tester);
}

/// Q139: hai hàng "Liên kết mời" và "Xuất dữ liệu" ở Cài đặt không gian đi tới màn có sẵn, không còn mờ hay báo "sắp có".
void main() {
  setUpAll(loadTestFonts);

  testWidgets('"Quay lại" khi trang là trang duy nhất (mở từ liên kết/khôi phục): về /settings, không đứng yên (Q397)', (tester) async {
    await pump(tester, start: '/settings/workspace');
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(vi.wsAdminBack).first);
    await settle(tester);
    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('chủ sở hữu: "Liên kết mời" mở /settings/members/invite', (tester) async {
    await pump(tester, start: '/settings/workspace');
    await tapRow(tester, 'row-invite-links');
    expect(find.text('ROUTE:invite'), findsOneWidget);
  });

  testWidgets('chủ sở hữu: "Xuất dữ liệu" mở /settings/export', (tester) async {
    await pump(tester, start: '/settings/workspace');
    await tapRow(tester, 'row-export');
    expect(find.text('ROUTE:export'), findsOneWidget);
  });

  testWidgets('quản trị viên cũng thấy và dùng được "Liên kết mời"', (tester) async {
    await pump(tester, start: '/settings/workspace', role: WorkspaceRole.admin);
    await tapRow(tester, 'row-invite-links');
    expect(find.text('ROUTE:invite'), findsOneWidget);
  });

  testWidgets('vai không sửa được (người chỉnh sửa): không có hàng "Liên kết mời", vẫn có "Xuất dữ liệu"', (tester) async {
    await pump(tester, start: '/settings/workspace', role: WorkspaceRole.editor);
    expect(k('row-invite-links'), findsNothing);
    expect(k('row-export'), findsOneWidget);
    await tapRow(tester, 'row-export');
    expect(find.text('ROUTE:export'), findsOneWidget);
  });

  testWidgets('không còn hàng mờ và bấm không báo "sắp có"', (tester) async {
    await pump(tester, start: '/settings/workspace');
    for (final key in ['row-invite-links', 'row-export', 'row-members', 'row-roles']) {
      expect(find.descendant(of: k(key), matching: find.byType(Opacity)), findsNothing, reason: key);
    }
    await tapRow(tester, 'row-export');
  });
}

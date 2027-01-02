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
Finder inCard(String key) => find.descendant(of: k('ws-header-card'), matching: k(key));
Color avatarColor(WidgetTester tester) => ((tester.widget<Container>(k('ws-avatar'))).decoration! as BoxDecoration).color!;

/// Q134: thẻ đầu trang của Cài đặt không gian (prototype ws-settings.html): avatar, tên, số thành viên, nhãn vai trò, ô tên và bảng màu trong cùng thẻ.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('chủ sở hữu: thẻ có avatar chữ cái đầu, tên, "6 thành viên", nhãn vai trò, ô tên và bảng màu', (tester) async {
    await pump(tester, start: '/settings/workspace');
    expect(k('ws-header-card'), findsOneWidget);
    expect(find.descendant(of: k('ws-avatar'), matching: find.text('S')), findsOneWidget);
    expect(find.descendant(of: k('ws-header-name'), matching: find.text('Studio Hoa Mai')), findsOneWidget);
    expect(find.descendant(of: k('ws-header-members'), matching: find.text('6 thành viên')), findsOneWidget);
    expect(find.descendant(of: k('ws-header-role'), matching: find.text('Chủ sở hữu')), findsOneWidget);
    for (final key in ['ws-name', 'color-0', 'color-7', 'ws-save', 'open-switcher']) {
      expect(inCard(key), findsOneWidget, reason: key);
    }
  });

  testWidgets('chủ sở hữu sửa được tên và màu: avatar đổi màu theo màu đang chọn, lưu xong tên ở thẻ đổi', (tester) async {
    final c = await pump(tester, start: '/settings/workspace');
    final before = avatarColor(tester);
    await tester.ensureVisible(k('color-3'));
    await tester.tap(k('color-3'));
    await tester.pump();
    expect(avatarColor(tester), isNot(before));
    await tester.enterText(k('ws-name'), 'Xưởng Mới');
    await tester.pump();
    await tester.ensureVisible(k('ws-save'));
    await tester.tap(k('ws-save'));
    await settle(tester);
    expect(c.read(currentWorkspaceProvider)!.name, 'Xưởng Mới');
    expect(find.descendant(of: k('ws-header-name'), matching: find.text('Xưởng Mới')), findsOneWidget);
    expect(find.descendant(of: k('ws-avatar'), matching: find.text('X')), findsOneWidget);
  });

  testWidgets('thành viên (người chỉnh sửa): thấy thẻ và nhãn vai trò nhưng chỉ xem, không đổi được', (tester) async {
    await pump(tester, start: '/settings/workspace', role: WorkspaceRole.editor);
    expect(find.descendant(of: k('ws-header-role'), matching: find.text('Người chỉnh sửa')), findsOneWidget);
    expect(tester.widget<TextField>(k('ws-name')).enabled, isFalse);
    expect(k('read-only'), findsOneWidget);
    expect(k('ws-save'), findsNothing);
    final before = avatarColor(tester);
    await tester.ensureVisible(k('color-3'));
    await tester.tap(k('color-3'));
    await tester.pump();
    expect(avatarColor(tester), before);
  });

  testWidgets('chuyển không gian vẫn hoạt động: nút trong thẻ mở bảng chuyển, có nhãn Semantics', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester, start: '/settings/workspace');
    expect(tester.getSemantics(k('open-switcher')).label, vi.wsAdminSwitchWs);
    await tester.tap(k('open-switcher'));
    await settle(tester);
    expect(find.text(vi.wsAdminSwitcherTitle), findsOneWidget);
    sem.dispose();
  });

  testWidgets('tên không gian trong thẻ là đầu mục cho trình đọc màn hình', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester, start: '/settings/workspace');
    expect(tester.getSemantics(k('ws-header-name')).flagsCollection.isHeader, isTrue);
    sem.dispose();
  });

  for (final (lang, members, role) in [('en', '6 members', 'Owner'), ('ja', 'メンバー6人', 'オーナー'), ('vi', '6 thành viên', 'Chủ sở hữu')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, start: '/settings/workspace', lang: lang);
      expect(find.descendant(of: k('ws-header-members'), matching: find.text(members)), findsOneWidget);
      expect(find.descendant(of: k('ws-header-role'), matching: find.text(role)), findsOneWidget);
    });
  }

  testWidgets('tối và chữ 200% không tràn; nút chuyển ≥ 44', (tester) async {
    await pump(tester, start: '/settings/workspace', dark: true, scale: 2);
    expect(tester.takeException(), isNull);
    final s = tester.getSize(k('open-switcher'));
    expect(s.width, greaterThanOrEqualTo(44));
    expect(s.height, greaterThanOrEqualTo(44));
  });
}

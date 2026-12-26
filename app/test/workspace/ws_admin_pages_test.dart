import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/role_sheet.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/features/workspace_admin/ws_member_detail_page.dart';
import 'package:best_note/features/workspace_admin/ws_roles_page.dart';
import 'package:best_note/features/workspace_admin/ws_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/admin_l10n.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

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

class _NoOwnerMembers extends FakeMembersRepository {
  @override
  Future<List<Member>> load() async => [for (final m in await super.load()) if (m.role != WorkspaceRole.owner) m];
}

class _OneWorkspace extends FakeWorkspaceAdminRepository {
  @override
  Future<List<WorkspaceSummary>> loadAll() async => [(await super.loadAll()).first];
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
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (meId != null) meIdProvider.overrideWithValue(meId),
    membersRepositoryProvider.overrideWithValue(members ?? FakeMembersRepository()),
    if (admin != null) workspaceAdminRepositoryProvider.overrideWithValue(admin) else if (release) workspaceAdminRepositoryProvider.overrideWithValue(null), // ý của test: chưa có cổng máy chủ
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('SETTINGS'))),
    GoRoute(path: '/settings/members', builder: (_, _) => const Scaffold(body: Text('MEMBERS'))),
    GoRoute(path: '/settings/help', builder: (_, _) => const Scaffold(body: Text('HELP'))),
    GoRoute(path: '/settings/members/roles', builder: (_, _) => const Scaffold(body: WsRolesPage())),
    GoRoute(path: '/settings/members/:id', builder: (_, st) => Scaffold(body: WsMemberDetailPage(memberId: st.pathParameters['id']!))),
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

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

void main() {
  setUpAll(loadTestFonts);

  group('SCR-WS-SETTINGS', () {
    testWidgets('chủ sở hữu: nút lưu tắt tới khi sửa; lưu xong tên đổi ở khắp nơi', (tester) async {
      final c = await pump(tester, start: '/settings/workspace');
      expect(find.text(vi.wsAdminSettingsTitle), findsOneWidget);
      expect(tester.widget<TextField>(find.byKey(const Key('ws-name'))).controller!.text, 'Studio Hoa Mai');
      await tapKey(tester, 'ws-save');
      expect(find.text(vi.wsAdminSaved), findsNothing, reason: 'chưa sửa gì nên nút lưu tắt');
      await tester.enterText(find.byKey(const Key('ws-name')), '  Studio Mới ');
      await tester.pump();
      await tapKey(tester, 'color-3');
      await tapKey(tester, 'ws-save');
      expect(find.text(vi.wsAdminSaved), findsOneWidget);
      final w = c.read(currentWorkspaceProvider)!;
      expect((w.name, w.colorIndex), ('Studio Mới', 3));
    });
    testWidgets('quản trị viên sửa được; chủ sở hữu mới thấy chuyển quyền và xóa', (tester) async {
      await pump(tester, start: '/settings/workspace', role: WorkspaceRole.admin);
      expect(find.byKey(const Key('ws-save')), findsOneWidget);
      expect(find.byKey(const Key('row-transfer')), findsNothing);
      expect(find.byKey(const Key('row-delete')), findsNothing);
      expect(find.byKey(const Key('owner-only-note')), findsOneWidget);
    });
    testWidgets('chủ sở hữu thấy chuyển quyền, xóa và rời; chạm mở đúng màn (Q37)', (tester) async {
      await pump(tester, start: '/settings/workspace');
      expect(find.byKey(const Key('owner-only-note')), findsNothing);
      await tapKey(tester, 'row-transfer');
      expect(find.text('TRANSFER'), findsOneWidget);
    });
    testWidgets('editor/commenter/viewer: chỉ đọc, không có nút lưu', (tester) async {
      for (final r in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        await pump(tester, start: '/settings/workspace', role: r);
        expect(find.byKey(const Key('read-only')), findsOneWidget, reason: r.name);
        expect(find.byKey(const Key('ws-save')), findsNothing, reason: r.name);
        expect(tester.widget<TextField>(find.byKey(const Key('ws-name'))).enabled, isFalse, reason: r.name);
      }
    });
    testWidgets('ngoại tuyến: có biểu ngữ; lưu báo cần mạng và giữ tên cũ', (tester) async {
      final c = await pump(tester, start: '/settings/workspace', offline: true);
      expect(find.text(vi.wsAdminOfflineSettings), findsOneWidget);
      await tester.enterText(find.byKey(const Key('ws-name')), 'Tên khác');
      await tester.pump();
      await tapKey(tester, 'ws-save');
      expect(find.text(vi.wsAdminNeedNet), findsOneWidget);
      expect(c.read(currentWorkspaceProvider)!.name, 'Studio Hoa Mai');
    });
    testWidgets('tên rỗng: báo lỗi, không lưu', (tester) async {
      final c = await pump(tester, start: '/settings/workspace');
      await tester.enterText(find.byKey(const Key('ws-name')), '   ');
      await tester.pump();
      await tapKey(tester, 'ws-save');
      expect(find.text(vi.wsAdminErrorText(WorkspaceAdminError.emptyName)), findsOneWidget);
      expect(c.read(currentWorkspaceProvider)!.name, 'Studio Hoa Mai');
    });
    testWidgets('Hủy trả tên và màu về như cũ', (tester) async {
      await pump(tester, start: '/settings/workspace');
      await tester.enterText(find.byKey(const Key('ws-name')), 'Đang sửa');
      await tester.pump();
      await tester.tap(find.text(vi.wsAdminCancel));
      await tester.pump();
      expect(tester.widget<TextField>(find.byKey(const Key('ws-name'))).controller!.text, 'Studio Hoa Mai');
    });
    testWidgets('release chưa có cổng: báo chưa khả dụng thay vì sập', (tester) async {
      await pump(tester, start: '/settings/workspace', release: true);
      expect(find.byKey(const Key('ws-error')), findsOneWidget);
      expect(find.text(vi.wsAdminUnavailable), findsOneWidget);
    });
    testWidgets('không có chủ sở hữu: hiện lỗi bất thường, không cho tự nhận quyền', (tester) async {
      await pump(tester, start: '/settings/workspace', role: WorkspaceRole.admin, members: _NoOwnerMembers());
      expect(find.byKey(const Key('no-owner')), findsOneWidget);
      expect(find.text(vi.wsAdminNoOwnerTitle), findsOneWidget);
      expect(find.byKey(const Key('row-transfer')), findsNothing);
      await tester.ensureVisible(find.text(vi.wsAdminContactSupport));
      await tester.tap(find.text(vi.wsAdminContactSupport));
      await settle(tester);
      expect(find.text('HELP'), findsOneWidget); // Q260: nút liên hệ mở màn Trợ giúp
    });
    testWidgets('có chủ sở hữu thì không hiện lỗi', (tester) async {
      await pump(tester, start: '/settings/workspace');
      expect(find.byKey(const Key('no-owner')), findsNothing);
    });
    testWidgets('lối vào Vai trò và quyền và Thành viên', (tester) async {
      await pump(tester, start: '/settings/workspace');
      await tapKey(tester, 'row-roles');
      expect(find.text(vi.wsAdminRolesTitle), findsWidgets);
      expect(find.byKey(const Key('role-owner')), findsOneWidget);
    });
    testWidgets('chạm tên không gian mở bảng chuyển nhanh', (tester) async {
      await pump(tester, start: '/settings/workspace');
      await tapKey(tester, 'open-switcher');
      expect(find.text(vi.wsAdminSwitcherTitle), findsOneWidget);
    });
    testWidgets('chữ 200% không tràn bố cục', (tester) async {
      await pump(tester, start: '/settings/workspace', scale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-WS-ROLES', () {
    testWidgets('mặc định chọn vai trò của mình; chọn vai trò khác đổi ô Có/Không', (tester) async {
      await pump(tester, start: '/settings/members/roles', role: WorkspaceRole.viewer);
      expect(find.text('Chỉ đọc.'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('perm-edit')), matching: find.text(vi.wsAdminNo)), findsOneWidget);
      await tester.tap(find.byKey(const Key('role-editor')));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const Key('perm-edit')), matching: find.text(vi.wsAdminYes)), findsOneWidget);
      expect(find.text('Tạo, sửa, xóa ghi chú, sự kiện và công việc.'), findsOneWidget);
    });
    testWidgets('quản trị viên: dòng quản lý thành viên "có điều kiện", chạm để xem điều kiện', (tester) async {
      await pump(tester, start: '/settings/members/roles');
      await tester.tap(find.byKey(const Key('role-admin')));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const Key('perm-manage')), matching: find.text(vi.wsAdminConditional)), findsOneWidget);
      expect(find.byKey(const Key('note-manage')), findsNothing);
      await tester.tap(find.byKey(const Key('perm-manage')));
      await tester.pump();
      expect(find.byKey(const Key('note-manage')), findsOneWidget);
      await tester.tap(find.byKey(const Key('perm-manage')));
      await tester.pump();
      expect(find.byKey(const Key('note-manage')), findsNothing);
    });
    testWidgets('chủ sở hữu có mọi dòng; chuyển quyền/xóa chỉ chủ sở hữu có', (tester) async {
      await pump(tester, start: '/settings/members/roles');
      await tester.tap(find.byKey(const Key('role-admin')));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const Key('perm-transfer')), matching: find.text(vi.wsAdminNo)), findsOneWidget);
      await tester.tap(find.byKey(const Key('role-owner')));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const Key('perm-transfer')), matching: find.text(vi.wsAdminYes)), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('perm-delete')), matching: find.text(vi.wsAdminYes)), findsOneWidget);
    });
    testWidgets('mọi dòng của ma trận hiện ra (khớp danh sách permRows)', (tester) async {
      await pump(tester, start: '/settings/members/roles');
      for (final r in permRows) {
        await tester.scrollUntilVisible(find.byKey(Key('perm-${r.id}')), 100, scrollable: find.byType(Scrollable).first);
        expect(find.byKey(Key('perm-${r.id}')), findsOneWidget, reason: r.id);
      }
    });
  });

  group('SCR-WS-MEMBER-DETAIL', () {
    testWidgets('chủ sở hữu xem editor: có email, đổi vai trò và xóa', (tester) async {
      await pump(tester, start: '/settings/members/u3');
      expect(find.text('田中 優子'), findsOneWidget);
      expect(find.byKey(const Key('member-email')), findsOneWidget);
      expect(find.byKey(const Key('change-role')), findsOneWidget);
      expect(find.byKey(const Key('remove-member')), findsOneWidget);
    });
    testWidgets('người không phải quản trị không thấy email và không có nút nào', (tester) async {
      await pump(tester, start: '/settings/members/u3', role: WorkspaceRole.editor);
      expect(find.byKey(const Key('member-email')), findsNothing);
      expect(find.byKey(const Key('change-role')), findsNothing);
      expect(find.byKey(const Key('remove-member')), findsNothing);
    });
    testWidgets('xem chính mình: báo không đổi được vai trò, không có nút xóa', (tester) async {
      await pump(tester, start: '/settings/members/u1');
      expect(find.text(vi.wsAdminYouCannotChangeSelf), findsOneWidget);
      expect(find.byKey(const Key('remove-member')), findsNothing);
    });
    testWidgets('quản trị viên xem quản trị viên khác: không đổi, không xóa', (tester) async {
      await pump(tester, start: '/settings/members/u2', role: WorkspaceRole.admin);
      expect(find.byKey(const Key('change-role')), findsNothing);
      expect(find.byKey(const Key('remove-member')), findsNothing);
    });
    testWidgets('xem chủ sở hữu (không phải mình): báo dùng "Chuyển quyền chủ sở hữu"', (tester) async {
      await pump(tester, start: '/settings/members/u1', role: WorkspaceRole.admin, meId: 'u2');
      expect(find.text(vi.wsAdminLastOwnerCannot), findsOneWidget);
      expect(find.byKey(const Key('remove-member')), findsNothing);
    });
    testWidgets('thành viên không còn: báo rõ', (tester) async {
      await pump(tester, start: '/settings/members/khong-co');
      expect(find.byKey(const Key('member-gone')), findsOneWidget);
    });
    testWidgets('xóa: hỏi xác nhận; Hủy giữ nguyên, Xóa thì quay lại danh sách', (tester) async {
      final c = await pump(tester, start: '/settings/members/u3');
      await tapKey(tester, 'remove-member');
      expect(find.byKey(const Key('remove-title')), findsOneWidget);
      await tester.tap(find.text(vi.wsAdminCancel));
      await settle(tester);
      expect(c.read(membersProvider).requireValue.map((m) => m.id), contains('u3'));
      await tapKey(tester, 'remove-member');
      await tapKey(tester, 'remove-confirm');
      expect(c.read(membersProvider).requireValue.map((m) => m.id), isNot(contains('u3')));
      expect(find.text('MEMBERS'), findsOneWidget);
    });
    testWidgets('ngoại tuyến: có biểu ngữ; xóa báo cần mạng, không hỏi xác nhận', (tester) async {
      final c = await pump(tester, start: '/settings/members/u3', offline: true);
      expect(find.text(vi.wsAdminOfflineMember), findsOneWidget);
      await tapKey(tester, 'remove-member');
      expect(find.text(vi.wsAdminNeedNet), findsOneWidget);
      expect(find.byKey(const Key('remove-title')), findsNothing);
      expect(c.read(membersProvider).requireValue.map((m) => m.id), contains('u3'));
    });
    testWidgets('đổi vai trò mở bảng chọn vai trò', (tester) async {
      await pump(tester, start: '/settings/members/u3');
      await tapKey(tester, 'change-role');
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Lưu vai trò'), findsOneWidget);
    });
    testWidgets('đổi vai trò ngoại tuyến: báo cần mạng', (tester) async {
      await pump(tester, start: '/settings/members/u3', offline: true);
      await tapKey(tester, 'change-role');
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(vi.wsAdminNeedNet), findsOneWidget);
    });
    testWidgets('đổi vai trò xong có thể hoàn tác', (tester) async {
      final c = await pump(tester, start: '/settings/members/u3');
      await tapKey(tester, 'change-role');
      await tester.tap(find.text('Người xem').last);
      await tester.pump();
      await tester.tap(find.text('Lưu vai trò'));
      await settle(tester);
      expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.viewer);
      await settle(tester);
      await tester.tap(find.text(vi.wsAdminUndo));
      await settle(tester);
      expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.editor);
    });
  });

  group('SCR-WS-SWITCHER', () {
    testWidgets('liệt kê ba không gian, đánh dấu đang mở, số chưa đọc ở nơi khác', (tester) async {
      await pump(tester, start: '/switcher');
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.byKey(const Key('ws-w1')), findsOneWidget);
      expect(find.byKey(const Key('ws-w2')), findsOneWidget);
      expect(find.byKey(const Key('ws-w3')), findsOneWidget);
      expect(find.text(vi.wsAdminUnreadText(3)), findsOneWidget);
    });
    testWidgets('chạm một không gian khác: chuyển và đóng bảng', (tester) async {
      final c = await pump(tester, start: '/switcher');
      await tester.tap(find.text('mở'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('ws-w2')));
      await settle(tester);
      expect(c.read(currentWorkspaceIdProvider), 'w2');
      expect(find.byType(BottomSheet), findsNothing);
    });
    testWidgets('chạm nơi đang mở: chỉ đóng bảng', (tester) async {
      final c = await pump(tester, start: '/switcher');
      await tester.tap(find.text('mở'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('ws-w1')));
      await settle(tester);
      expect(c.read(currentWorkspaceIdProvider), 'w1');
      expect(find.byType(BottomSheet), findsNothing);
    });
    testWidgets('chỉ một không gian: gợi ý tạo thêm hoặc tham gia', (tester) async {
      await pump(tester, start: '/switcher', admin: _OneWorkspace());
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.byKey(const Key('switcher-single')), findsOneWidget);
    });
    testWidgets('nơi đã bị gỡ: báo một dòng, không chuyển vào được', (tester) async {
      await pump(tester, start: '/switcher', admin: FakeWorkspaceAdminRepository(withRemoved: true));
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.byKey(const Key('removed-w4')), findsOneWidget);
      expect(find.byKey(const Key('ws-w4')), findsNothing);
    });
    testWidgets('ngoại tuyến: có biểu ngữ nhưng vẫn chuyển được', (tester) async {
      final c = await pump(tester, start: '/switcher', offline: true);
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.text(vi.wsAdminSwitcherOffline), findsOneWidget);
      await tester.tap(find.byKey(const Key('ws-w3')));
      await settle(tester);
      expect(c.read(currentWorkspaceIdProvider), 'w3');
    });
    testWidgets('release chưa có cổng: báo chưa khả dụng trong bảng', (tester) async {
      await pump(tester, start: '/switcher', release: true);
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.text(vi.wsAdminUnavailable), findsOneWidget);
    });
    testWidgets('chưa tạo được và chưa có mã mời thật: ẩn hai nút, không báo "sẽ có"', (tester) async {
      await pump(tester, start: '/switcher');
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.byKey(const Key('switcher-create')), findsNothing);
      expect(find.byKey(const Key('switcher-invite')), findsNothing);
    });
  });

  test('showRoleSheet vẫn xuất từ core/widgets (dùng chung với Thành viên)', () => expect(showRoleSheet, isNotNull));
}

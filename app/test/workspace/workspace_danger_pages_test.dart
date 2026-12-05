import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/features/workspace_admin/ws_delete_page.dart';
import 'package:best_note/features/workspace_admin/ws_leave_page.dart';
import 'package:best_note/features/workspace_admin/ws_settings_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_confirm_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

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

DateTime clock = DateTime.utc(2026, 12, 5, 9);
late GoRouter router;
String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;

Future<(ProviderContainer, FakeWorkspaceAdminRepository)> pump(
  WidgetTester tester, {
  required String start,
  WorkspaceRole role = WorkspaceRole.owner,
  String me = FakeMembersRepository.meId,
  bool offline = false,
  FakeMembersScenario members = FakeMembersScenario.normal,
  double scale = 1,
  bool dark = false,
}) async {
  clock = DateTime.utc(2026, 12, 5, 9);
  await tester.binding.setSurfaceSize(const Size(402, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeWorkspaceAdminRepository(now: () => clock);
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(false),
    clockProvider.overrideWithValue(() => clock),
    meIdProvider.overrideWithValue(me),
    membersRepositoryProvider.overrideWithValue(FakeMembersRepository(members)),
    workspaceAdminRepositoryProvider.overrideWithValue(repo),
  ]);
  addTearDown(c.dispose);
  c.listen(workspacesProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  Widget stub(String s) => Scaffold(body: Text(s));
  router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/notes', builder: (_, _) => stub('NOTES')),
    GoRoute(path: '/settings/members', builder: (_, _) => stub('MEMBERS')),
    GoRoute(path: '/settings/workspace', builder: (_, _) => const WsSettingsPage()),
    GoRoute(path: '/settings/workspace/transfer', builder: (_, _) => const WsTransferPage()),
    GoRoute(path: '/settings/workspace/transfer/confirm', builder: (_, st) => WsTransferConfirmPage(toId: st.uri.queryParameters['to'] ?? '')),
    GoRoute(path: '/settings/workspace/delete', builder: (_, _) => const WsDeletePage()),
    GoRoute(path: '/settings/workspace/leave', builder: (_, _) => const WsLeavePage()),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump(const Duration(milliseconds: 800));
  return (c, repo);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

/// Giữ nút [key] trong [hold] rồi thả.
Future<void> holdKey(WidgetTester tester, String key, Duration hold) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  final g = await tester.startGesture(tester.getCenter(f));
  await tester.pump(); // khung đầu tiên đặt mốc thời gian của bộ đếm
  await tester.pump(hold);
  await g.up();
  await settle(tester);
}

void main() {
  setUpAll(loadTestFonts);

  group('Cài đặt không gian: lối vào', () {
    testWidgets('chủ sở hữu: Chuyển quyền, Xóa, Rời dẫn tới đúng màn', (tester) async {
      await pump(tester, start: '/settings/workspace');
      await tapKey(tester, 'row-transfer');
      expect(location, '/settings/workspace/transfer');
      router.go('/settings/workspace');
      await settle(tester);
      await tapKey(tester, 'row-delete');
      expect(location, '/settings/workspace/delete');
      router.go('/settings/workspace');
      await settle(tester);
      await tapKey(tester, 'row-leave');
      expect(location, '/settings/workspace/leave');
    });
    testWidgets('thành viên thường: chỉ có Rời, dẫn tới màn Rời', (tester) async {
      await pump(tester, start: '/settings/workspace', role: WorkspaceRole.editor, me: 'u3');
      expect(find.byKey(const Key('row-transfer')), findsNothing);
      expect(find.byKey(const Key('row-delete')), findsNothing);
      await tapKey(tester, 'row-leave');
      expect(location, '/settings/workspace/leave');
    });
  });

  group('SCR-WS-TRANSFER (chọn người nhận)', () {
    testWidgets('liệt kê mọi thành viên khác mình, không có mình; chạm sang màn xác nhận', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer');
      expect(find.byKey(const Key('transfer-cand-u1')), findsNothing);
      for (final id in ['u2', 'u3', 'u4', 'u5', 'u6']) {
        expect(find.byKey(Key('transfer-cand-$id')), findsOneWidget, reason: id);
      }
      await tapKey(tester, 'transfer-cand-u3');
      expect(location, '/settings/workspace/transfer/confirm');
      expect(find.textContaining('田中 優子'), findsWidgets, reason: 'màn xác nhận nêu đúng người nhận');
    });
    testWidgets('không có ai khác: báo chưa có thành viên, gợi ý mời', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer', members: FakeMembersScenario.empty);
      expect(find.byKey(const Key('transfer-empty')), findsOneWidget);
    });
    testWidgets('không phải chủ sở hữu: báo chỉ Chủ sở hữu mới chuyển được, không liệt kê', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer', role: WorkspaceRole.admin);
      expect(find.byKey(const Key('danger-forbidden')), findsOneWidget);
      expect(find.byKey(const Key('transfer-cand-u3')), findsNothing);
    });
    testWidgets('ngoại tuyến: có ghi chú cần mạng', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer', offline: true);
      expect(find.byKey(const Key('danger-offline')), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-WS-TRANSFER-CONFIRM', () {
    testWidgets('nêu điều sẽ thay đổi và tên người nhận; không thể tự lấy lại', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3');
      expect(find.textContaining('田中 優子'), findsWidgets);
      expect(find.textContaining('Bạn trở thành Quản trị viên'), findsOneWidget);
      expect(find.textContaining('không tự lấy lại được'), findsOneWidget);
    });
    testWidgets('chạm nhanh hoặc thả sớm (1 giây): KHÔNG chuyển quyền', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3');
      await tapKey(tester, 'transfer-hold');
      await holdKey(tester, 'transfer-hold', const Duration(seconds: 1));
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.editor);
    });
    testWidgets('giữ đủ 1,5 giây: chuyển quyền, mình thành Quản trị viên, về Cài đặt không gian', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3');
      await holdKey(tester, 'transfer-hold', const Duration(milliseconds: 1700));
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(currentRoleProvider), WorkspaceRole.admin);
      expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.owner);
      expect(location, '/settings/workspace');
    });
    testWidgets('giữ phím Enter đủ 1,5 giây cũng xác nhận (bàn phím)', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3');
      final f = find.byKey(const Key('transfer-hold'));
      await tester.tap(f, warnIfMissed: false);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1700));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.owner);
    });
    testWidgets('ngoại tuyến: nút không hoạt động, nói chưa chuyển quyền, giữ nguyên mọi thứ', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3', offline: true);
      expect(find.byKey(const Key('danger-offline')), findsOneWidget);
      await holdKey(tester, 'transfer-hold', const Duration(milliseconds: 1700));
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    });
    testWidgets('máy chủ lỗi: báo lỗi, không đổi vai trò', (tester) async {
      final (c, repo) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3');
      repo.failDanger = true;
      await holdKey(tester, 'transfer-hold', const Duration(milliseconds: 1700));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('danger-error')), findsOneWidget);
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    });
    testWidgets('người nhận không còn là thành viên: báo, có nút chọn người khác, không chuyển được', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=da-bi-go');
      expect(find.byKey(const Key('transfer-invalid')), findsOneWidget);
      await tapKey(tester, 'transfer-pick-other');
      expect(location, '/settings/workspace/transfer');
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    });
    testWidgets('không phải chủ sở hữu: báo không có quyền', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3', role: WorkspaceRole.admin);
      expect(find.byKey(const Key('danger-forbidden')), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-WS-DELETE', () {
    testWidgets('nêu hậu quả, số thành viên, và lối "chỉ muốn rời? chuyển quyền"', (tester) async {
      await pump(tester, start: '/settings/workspace/delete');
      expect(find.textContaining('6 thành viên'), findsWidgets);
      expect(find.textContaining('Điều gì sẽ xảy ra'), findsOneWidget);
      await tapKey(tester, 'delete-open-transfer');
      expect(location, '/settings/workspace/transfer');
    });
    testWidgets('nút xóa tắt tới khi gõ đúng tên (phân biệt hoa thường, bỏ khoảng trắng thừa)', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/delete');
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'studio hoa mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      expect(c.read(currentWorkspaceProvider)!.pendingDeletion, isFalse);
      await tester.enterText(find.byKey(const Key('delete-name-field')), '  Studio  Hoa Mai ');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(workspacesProvider).requireValue.firstWhere((w) => w.id == 'w1').pendingDeletion, isTrue);
    });
    testWidgets('xóa xong: hiện "Đã xóa", hạn hoàn tác; Hoàn tác đưa không gian trở lại', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/delete');
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'Studio Hoa Mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('delete-done')), findsOneWidget);
      expect(find.textContaining('còn 7 ngày'), findsOneWidget);
      await tapKey(tester, 'delete-undo');
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(workspacesProvider).requireValue.firstWhere((w) => w.id == 'w1').pendingDeletion, isFalse);
      expect(find.byKey(const Key('delete-done')), findsNothing);
    });
    testWidgets('"Chọn không gian khác" sau khi xóa: sang nơi còn lại', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/delete');
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'Studio Hoa Mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      await tester.pump(const Duration(seconds: 1));
      await tapKey(tester, 'delete-switch');
      expect(c.read(currentWorkspaceIdProvider), 'w2');
      expect(location, '/notes');
    });
    testWidgets('mở lại màn khi đang chờ xóa: vào thẳng trạng thái "Đã xóa" còn hoàn tác', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/delete');
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'Studio Hoa Mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      await tester.pump(const Duration(seconds: 1));
      router.go('/settings/workspace');
      await settle(tester);
      router.go('/settings/workspace/delete');
      await settle(tester);
      expect(find.byKey(const Key('delete-done')), findsOneWidget);
      expect(c.read(currentWorkspaceProvider)!.pendingDeletion, isTrue);
    });
    testWidgets('ngoại tuyến: nói cần mạng, chưa có gì bị đánh dấu xóa, nút không hoạt động', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/delete', offline: true);
      expect(find.byKey(const Key('danger-offline')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'Studio Hoa Mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      expect(c.read(currentWorkspaceProvider)!.pendingDeletion, isFalse);
    });
    testWidgets('máy chủ lỗi: báo lỗi, vẫn chưa xóa', (tester) async {
      final (c, repo) = await pump(tester, start: '/settings/workspace/delete');
      repo.failDanger = true;
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'Studio Hoa Mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('danger-error')), findsOneWidget);
      expect(c.read(currentWorkspaceProvider)!.pendingDeletion, isFalse);
    });
    testWidgets('không phải chủ sở hữu: báo chỉ Chủ sở hữu mới xóa được, không có ô gõ tên', (tester) async {
      await pump(tester, start: '/settings/workspace/delete', role: WorkspaceRole.admin);
      expect(find.byKey(const Key('danger-forbidden')), findsOneWidget);
      expect(find.byKey(const Key('delete-name-field')), findsNothing);
    });
    testWidgets('chữ 200% tối không tràn (trước và sau khi xóa)', (tester) async {
      await pump(tester, start: '/settings/workspace/delete', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byKey(const Key('delete-name-field')), 'Studio Hoa Mai');
      await tester.pump();
      await tapKey(tester, 'delete-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-WS-LEAVE', () {
    testWidgets('thành viên thường: nêu hậu quả; nút Rời tắt tới khi tích "Tôi hiểu"', (tester) async {
      final (c, repo) = await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3');
      expect(find.textContaining('Không còn thấy dữ liệu của team'), findsOneWidget);
      await tapKey(tester, 'leave-confirm');
      expect(repo.lastLeaveWipe, isNull);
      expect(c.read(workspacesProvider).requireValue.any((w) => w.id == 'w1'), isTrue);
    });
    testWidgets('tích hiểu rồi Rời: rời, xóa dữ liệu trên máy (mặc định bật), sang nơi khác', (tester) async {
      final (c, repo) = await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3');
      await tapKey(tester, 'leave-understand-switch');
      await tapKey(tester, 'leave-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(repo.lastLeaveWipe, isTrue);
      expect(c.read(currentWorkspaceIdProvider), 'w2');
      expect(location, '/notes');
    });
    testWidgets('tắt "Xóa dữ liệu đã tải trên máy này": rời nhưng giữ dữ liệu', (tester) async {
      final (_, repo) = await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3');
      await tapKey(tester, 'leave-wipe-switch');
      await tapKey(tester, 'leave-understand-switch');
      await tapKey(tester, 'leave-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(repo.lastLeaveWipe, isFalse);
    });
    testWidgets('chủ sở hữu: báo chưa rời ngay được; chuyển quyền hoặc xóa; không có nút Rời', (tester) async {
      await pump(tester, start: '/settings/workspace/leave');
      expect(find.byKey(const Key('leave-blocked')), findsOneWidget);
      expect(find.byKey(const Key('leave-confirm')), findsNothing);
      await tapKey(tester, 'leave-go-transfer');
      expect(location, '/settings/workspace/transfer');
    });
    testWidgets('chủ sở hữu là thành viên duy nhất: chỉ có xóa, không có chuyển quyền', (tester) async {
      await pump(tester, start: '/settings/workspace/leave', members: FakeMembersScenario.empty);
      expect(find.byKey(const Key('leave-go-delete')), findsOneWidget);
      expect(find.byKey(const Key('leave-go-transfer')), findsNothing);
      await tapKey(tester, 'leave-go-delete');
      expect(location, '/settings/workspace/delete');
    });
    testWidgets('ngoại tuyến: nói cần mạng, vẫn là thành viên', (tester) async {
      final (c, _) = await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3', offline: true);
      expect(find.byKey(const Key('danger-offline')), findsOneWidget);
      await tapKey(tester, 'leave-understand-switch');
      await tapKey(tester, 'leave-confirm');
      expect(c.read(workspacesProvider).requireValue.any((w) => w.id == 'w1'), isTrue);
    });
    testWidgets('máy chủ lỗi: báo lỗi, vẫn là thành viên', (tester) async {
      final (c, repo) = await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3');
      repo.failDanger = true;
      await tapKey(tester, 'leave-understand-switch');
      await tapKey(tester, 'leave-confirm');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('danger-error')), findsOneWidget);
      expect(c.read(workspacesProvider).requireValue.any((w) => w.id == 'w1'), isTrue);
    });
    testWidgets('Ở lại quay về Cài đặt không gian', (tester) async {
      await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3');
      await tapKey(tester, 'leave-stay');
      expect(location, '/settings/workspace');
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      await pump(tester, start: '/settings/workspace/leave', role: WorkspaceRole.editor, me: 'u3', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });
}

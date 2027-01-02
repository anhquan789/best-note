import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/features/workspace_admin/ws_member_detail_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_confirm_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// u3 chưa đặt tên hiển thị.
class _Repo extends FakeMembersRepository {
  _Repo() : super(FakeMembersScenario.normal);
  @override
  Future<List<Member>> load() async => [for (final m in await super.load()) m.id == 'u3' ? m.copyWith(name: '', initial: '?') : m];
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _pump(WidgetTester tester, String start, String lang, {bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(_Role.new),
    releaseModeProvider.overrideWithValue(false),
    meIdProvider.overrideWithValue(FakeMembersRepository.meId),
    membersRepositoryProvider.overrideWithValue(_Repo()),
    workspaceAdminRepositoryProvider.overrideWithValue(FakeWorkspaceAdminRepository(now: () => DateTime.utc(2026, 12, 5))),
  ]);
  addTearDown(c.dispose);
  c.listen(workspacesProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  final router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/settings/members', builder: (_, _) => const Scaffold()),
    GoRoute(path: '/settings/members/:id', builder: (_, st) => Scaffold(body: WsMemberDetailPage(memberId: st.pathParameters['id']!))),
    GoRoute(path: '/settings/workspace', builder: (_, _) => const Scaffold()),
    GoRoute(path: '/settings/workspace/transfer/confirm', builder: (_, st) => WsTransferConfirmPage(toId: st.uri.queryParameters['to'] ?? '')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
    ),
  ));
  await _settle(tester);
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

typedef _Texts = ({String title, String text, String removed, String roleOf, String viewerWarn, String owner, String transferred, String conflict});

const _expected = <String, _Texts>{
  'vi': (
    title: 'Xóa thành viên này khỏi không gian?',
    text: 'Thành viên này sẽ không còn xem được không gian này. Ghi chú họ đã tạo vẫn ở lại cho team.',
    removed: 'Đã xóa thành viên này',
    roleOf: 'Vai trò của thành viên này',
    viewerWarn: 'Nếu đang mở ghi chú, thành viên này sẽ chuyển sang chỉ đọc nhưng không mất chữ đã gõ.',
    owner: 'Thành viên này trở thành Chủ sở hữu',
    transferred: 'Đã chuyển quyền cho thành viên này',
    conflict: 'Vai trò của thành viên này vừa được đổi thành Người xem',
  ),
  'en': (
    title: 'Remove this member from the workspace?',
    text: 'This member will no longer be able to view this workspace. The notes they created stay with the team.',
    removed: 'This member removed',
    roleOf: 'This member\'s role',
    viewerWarn: 'If they have a note open, this member will switch to read-only but won\'t lose what they typed.',
    owner: 'This member becomes the Owner',
    transferred: 'Ownership transferred to this member',
    conflict: 'This member\'s role was just changed to Viewer',
  ),
  'ja': (
    title: 'このメンバーをワークスペースから削除しますか？',
    text: 'このメンバーはこのワークスペースを閲覧できなくなります。作成したノートはチームに残ります。',
    removed: 'このメンバーを削除しました',
    roleOf: 'このメンバーのロール',
    viewerWarn: 'ノートを開いている場合、このメンバーは閲覧のみに切り替わりますが、入力済みの文字は失われません。',
    owner: 'このメンバーが新しいオーナーになります',
    transferred: 'このメンバーにオーナー権限を移譲しました',
    conflict: 'このメンバーのロールが閲覧者に変更されました',
  ),
};

void main() {
  setUpAll(loadTestFonts);

  for (final MapEntry(key: lang, value: x) in _expected.entries) {
    testWidgets('gỡ thành viên chưa có tên: câu đầy đủ, không lộ email ($lang)', (tester) async {
      await _pump(tester, '/settings/members/u3', lang);
      await _tap(tester, find.byKey(const Key('remove-member')));
      expect(find.text(x.title), findsOneWidget);
      expect(find.text(x.text), findsOneWidget);
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.textContaining('@')), findsNothing);
      await _tap(tester, find.byKey(const Key('remove-confirm')));
      expect(find.text(x.removed), findsOneWidget);
    });

    testWidgets('bảng đổi vai của thành viên chưa có tên ($lang)', (tester) async {
      await _pump(tester, '/settings/members/u3', lang);
      await _tap(tester, find.byKey(const Key('change-role')));
      expect(find.text(x.roleOf), findsOneWidget);
      await _tap(tester, find.byKey(const Key('role-viewer')));
      expect(find.text(x.viewerWarn), findsOneWidget);
    });

    testWidgets('chuyển quyền cho thành viên chưa có tên ($lang)', (tester) async {
      await _pump(tester, '/settings/workspace/transfer/confirm?to=u3', lang);
      expect(find.text(x.owner), findsOneWidget);
      final f = find.byKey(const Key('transfer-hold'));
      final g = await tester.startGesture(tester.getCenter(f));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2100));
      await g.up();
      await _settle(tester);
      expect(find.text(x.transferred), findsOneWidget);
    });

    testWidgets('báo vai trò bị đổi nơi khác khi chưa có tên ($lang)', (tester) async {
      const m = Member(id: 'u3', name: '', initial: '?', colorIndex: 1, role: WorkspaceRole.viewer);
      expect(lookupAppLocalizations(Locale(lang)).errMsg(MemberException.conflict(m).message), x.conflict);
    });
  }
}

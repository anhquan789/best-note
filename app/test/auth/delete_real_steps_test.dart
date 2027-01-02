import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/features/auth/delete/delete_info_page.dart';
import 'package:best_note/features/auth/delete/delete_owner_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_confirm_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

WorkspaceSummary _ws(String id, String name, WorkspaceRole role, {bool pending = false}) =>
    WorkspaceSummary(id: id, name: name, initial: name[0], colorIndex: 1, role: role, deletionUndoUntilUtc: pending ? DateTime.utc(2027) : null);

class _Repo extends FakeWorkspaceAdminRepository {
  _Repo(this.items) : super(now: () => DateTime.utc(2026, 12, 5));
  List<WorkspaceSummary> items;
  bool fail = false;
  @override
  Future<List<WorkspaceSummary>> loadAll() async {
    if (fail) throw Exception('mất mạng');
    return List.of(items);
  }
}

late GoRouter _router;
String get _location => _router.routerDelegate.currentConfiguration.last.matchedLocation;

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<ProviderContainer> _pump(WidgetTester tester, _Repo repo, {String start = '/delete/owner', String lang = 'vi', bool dark = false, AuthUser? user = const AuthUser(id: 'u1', name: 'Lan', email: 'lan@cong.ty', provider: AuthProviderKind.password), double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    releaseModeProvider.overrideWithValue(false),
    authRepositoryProvider.overrideWithValue(FakeAuthRepository(initial: user)),
    cloudAdminUidProvider.overrideWithValue('u1'),
    meIdProvider.overrideWithValue(FakeMembersRepository.meId),
    membersRepositoryProvider.overrideWithValue(FakeMembersRepository(FakeMembersScenario.normal)),
    workspaceAdminRepositoryProvider.overrideWithValue(repo),
  ]);
  addTearDown(c.dispose);
  Widget stub(String s) => Scaffold(body: Builder(builder: (context) => TextButton(onPressed: () => context.pop(), child: Text(s))));
  _router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/delete/info', builder: (_, _) => const DeleteInfoPage()),
    GoRoute(path: '/delete/owner', builder: (_, _) => const DeleteOwnerPage()),
    GoRoute(path: '/delete/confirm', builder: (_, _) => stub('XAC-NHAN')),
    GoRoute(path: '/settings/profile', builder: (_, _) => stub('HO-SO')),
    GoRoute(path: '/settings/workspace/transfer', builder: (_, st) => stub('CHUYEN then=${st.uri.queryParameters['then']}')),
    GoRoute(path: '/settings/workspace/delete', builder: (_, _) => stub('XOA-KG')),
    GoRoute(path: '/settings/export', builder: (_, _) => stub('XUAT')),
  ]);
  addTearDown(_router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await _settle(tester);
  await _settle(tester);
  return c;
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

_Repo _two() => _Repo([
      _ws('a', 'Xưởng Gỗ Nam', WorkspaceRole.owner),
      _ws('b', 'Lớp 12A', WorkspaceRole.owner),
      _ws('c', 'Nhóm của người khác', WorkspaceRole.editor),
      _ws('d', 'Đã hẹn xóa', WorkspaceRole.owner, pending: true),
    ]);

const _samples = ['Studio Hoa Mai', 'Góc riêng của Quân', 'Kuma', 'quan@example.com'];
void _noSamples() {
  for (final s in _samples) {
    expect(find.textContaining(s), findsNothing, reason: s);
  }
}

void main() {
  setUpAll(loadTestFonts);

  for (final lang in ['vi', 'en', 'ja']) {
    testWidgets('liệt kê đúng không gian chung mình làm chủ, không có tên mẫu ($lang)', (tester) async {
      await _pump(tester, _two(), lang: lang);
      expect(find.byKey(const Key('del-own-a')), findsOneWidget);
      expect(find.byKey(const Key('del-own-b')), findsOneWidget);
      expect(find.byKey(const Key('del-own-c')), findsNothing);
      expect(find.byKey(const Key('del-own-d')), findsNothing);
      expect(find.textContaining('Đã hẹn xóa'), findsOneWidget, reason: 'vẫn báo không gian đang chờ xóa');
      _noSamples();
    });
  }

  testWidgets('nút Chuyển quyền mở màn thật của đúng không gian; quay lại thì danh sách cập nhật', (tester) async {
    final repo = _two();
    final c = await _pump(tester, repo);
    await _tap(tester, find.byKey(const Key('del-transfer-b')));
    expect(_location, '/settings/workspace/transfer');
    expect(find.text('CHUYEN then=/delete/owner'), findsOneWidget);
    expect(c.read(currentWorkspaceIdProvider), 'b');
    repo.items = [for (final w in repo.items) w.id == 'b' ? _ws('b', 'Lớp 12A', WorkspaceRole.admin) : w];
    await _tap(tester, find.textContaining('CHUYEN'));
    expect(find.byKey(const Key('del-own-b')), findsNothing);
    expect(find.byKey(const Key('del-own-a')), findsOneWidget);
  });

  testWidgets('nút Xóa không gian mở màn xóa thật; xử lý hết thì tiếp tục được', (tester) async {
    final repo = _Repo([_ws('a', 'Xưởng Gỗ Nam', WorkspaceRole.owner)]);
    final c = await _pump(tester, repo);
    await _tap(tester, find.byKey(const Key('del-owner-continue')));
    expect(_location, '/delete/owner', reason: 'còn việc thì chưa tiếp tục được');
    await _tap(tester, find.byKey(const Key('del-delete-a')));
    expect(_location, '/settings/workspace/delete');
    expect(c.read(currentWorkspaceIdProvider), 'a');
    repo.items = [_ws('a', 'Xưởng Gỗ Nam', WorkspaceRole.owner, pending: true)];
    await _tap(tester, find.text('XOA-KG'));
    expect(find.byKey(const Key('del-own-a')), findsNothing);
    await _tap(tester, find.byKey(const Key('del-owner-continue')));
    expect(_location, '/delete/confirm');
  });

  testWidgets('không tải được: báo và cho thử lại, không coi là "không có"', (tester) async {
    final repo = _two()..fail = true;
    await _pump(tester, repo);
    expect(find.byKey(const Key('del-owner-load-error')), findsOneWidget);
    await _tap(tester, find.byKey(const Key('del-owner-continue')));
    expect(_location, '/delete/owner');
    repo.fail = false;
    await _tap(tester, find.byKey(const Key('del-owner-retry')));
    expect(find.byKey(const Key('del-own-a')), findsOneWidget);
  });

  testWidgets('bước thông tin: không có gì cần xử lý thì bỏ qua thẳng tới xác nhận', (tester) async {
    await _pump(tester, _Repo([_ws('c', 'Nhóm', WorkspaceRole.editor)]), start: '/delete/info');
    await _tap(tester, find.byKey(const Key('del-info-continue')));
    expect(_location, '/delete/confirm');
  });

  testWidgets('bước thông tin: còn không gian làm chủ hoặc không tải được thì sang bước xử lý', (tester) async {
    for (final repo in [_two(), _two()..fail = true]) {
      await _pump(tester, repo, start: '/delete/info');
      await _tap(tester, find.byKey(const Key('del-info-continue')));
      expect(_location, '/delete/owner');
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final (lang, line) in [('vi', 'Bạn đang xóa tài khoản lan@cong.ty.'), ('en', 'You are deleting the account lan@cong.ty.'), ('ja', 'アカウント lan@cong.ty を削除しようとしています。')]) {
    testWidgets('thông tin tài khoản là của người đang đăng nhập ($lang)', (tester) async {
      await _pump(tester, _two(), start: '/delete/info', lang: lang);
      await tester.scrollUntilVisible(find.text(line), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(line), findsOneWidget);
      _noSamples();
    });
  }

  testWidgets('"Xuất dữ liệu trước" mở màn xuất dữ liệu, vùng chạm đủ 44 (#633)', (tester) async {
    await _pump(tester, _two(), start: '/delete/info');
    final link = find.byKey(const Key('del-info-export'));
    await tester.scrollUntilVisible(link, 200, scrollable: find.byType(Scrollable).first);
    expect(tester.getSize(link).height, greaterThanOrEqualTo(44));
    await _tap(tester, link);
    expect(_location, '/settings/export');
  });

  test('câu giải thích không lọt ghi chú nội bộ và gọi đúng tên hiện sau khi xóa', () {
    for (final lang in ['vi', 'en', 'ja']) {
      final l = lookupAppLocalizations(Locale(lang));
      for (final s in [l.authDelInfo3Text, l.authDelInfo5Text, l.authLegalP4Text]) {
        expect(s, isNot(matches(RegExp('giả định|chờ chốt|pháp lý|assumption|pending|legal|仮の|法務'))), reason: lang);
      }
      expect(l.authDelInfo3Text, contains(l.edVerUnknownAuthor), reason: lang);
    }
  });

  testWidgets('không có email thì ẩn dòng tài khoản', (tester) async {
    await _pump(tester, _two(), start: '/delete/info', user: null);
    expect(find.byKey(const Key('del-info-account')), findsNothing);
    _noSamples();
  });

  testWidgets('chuyển quyền mở từ luồng xóa tài khoản: xong thì quay về bước xử lý không gian', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(false),
      meIdProvider.overrideWithValue(FakeMembersRepository.meId),
      membersRepositoryProvider.overrideWithValue(FakeMembersRepository(FakeMembersScenario.normal)),
      workspaceAdminRepositoryProvider.overrideWithValue(FakeWorkspaceAdminRepository(now: () => DateTime.utc(2026, 12, 5))),
    ]);
    addTearDown(c.dispose);
    c.read(currentRoleProvider.notifier).set(WorkspaceRole.owner);
    c.listen(workspacesProvider, (_, _) {});
    c.listen(membersProvider, (_, _) {});
    _router = GoRouter(initialLocation: '/settings/workspace/transfer?then=%2Fdelete%2Fowner', routes: [
      GoRoute(path: '/settings/workspace', builder: (_, _) => const Scaffold()),
      GoRoute(path: '/delete/owner', builder: (_, _) => const Scaffold(body: Text('XU-LY'))),
      GoRoute(path: '/settings/workspace/transfer', builder: (_, st) => WsTransferPage(then: st.uri.queryParameters['then'])),
      GoRoute(path: '/settings/workspace/transfer/confirm', builder: (_, st) => WsTransferConfirmPage(toId: st.uri.queryParameters['to'] ?? '', then: st.uri.queryParameters['then'])),
    ]);
    addTearDown(_router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(routerConfig: _router, locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, theme: buildTheme(Brightness.light)),
    ));
    await _settle(tester);
    await _settle(tester);
    await _tap(tester, find.byKey(const Key('transfer-cand-u3')));
    final g = await tester.startGesture(tester.getCenter(find.byKey(const Key('transfer-hold'))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2100));
    await g.up();
    await _settle(tester);
    expect(_location, '/delete/owner');
  });

  testWidgets('chữ 200% tối không tràn', (tester) async {
    await _pump(tester, _two(), scale: 2, dark: true, lang: 'ja');
    expect(tester.takeException(), isNull);
  });
}

import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider, syncNowActionProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/features/members/invite_link_page.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';
import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
const token = 'a.Abc_def-ghiJKLmnopQRStuvwxyz0123456789ABCDE';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  late FakeFunctionsGateway fn;
  late ProviderContainer c;
  var synced = 0;

  Future<void> boot(WidgetTester tester, String location, {bool dark = false, bool signedIn = true}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
    final sp = await SharedPreferences.getInstance();
    final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    final uid = auth.currentUser!.id;
    final store = InMemoryDocStore();
    fn = FakeFunctionsGateway();
    synced = 0;
    await store.commit([
      DocWrite.set('users/$uid/memberships/a', {'role': 'owner'}),
      DocWrite.set('workspaces/a', {'name': 'Studio Hoa Mai'}),
      DocWrite.set('workspaces/a/members/$uid', {'role': 'owner', 'displayName': 'Lan'}),
    ]);
    c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
      syncNowActionProvider.overrideWithValue(() async => synced++),
    ]);
    addTearDown(c.dispose);
    if (signedIn) c.read(sessionProvider.notifier).signIn();
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('a');
    final router = GoRouter(initialLocation: location, routes: [
      GoRoute(path: '/switch', builder: (_, _) => const Scaffold(body: WorkspaceSwitcherBody())),
      GoRoute(path: '/invite', builder: (_, _) => const InviteLinkPage()),
      GoRoute(path: '/join/:token', builder: (_, s) => JoinPage(token: s.pathParameters['token']!)),
      GoRoute(path: '/login', builder: (_, _) => const Scaffold(body: Text('DANG NHAP'))),
      GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('GHI CHU'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('tạo mã mời: hiện đúng mã (không có tên miền nào), gọi createInvite ($mode)', (tester) async {
      await boot(tester, '/invite', dark: dark);
      fn.replies['createInvite'] = {'inviteId': 'i1', 'token': token, 'expiresAt': 0};
      await tester.ensureVisible(find.byKey(const Key('invite-create')));
      await tester.tap(find.byKey(const Key('invite-create')));
      await tester.pumpAndSettle();
      expect(fn.calls.single.$1, 'createInvite');
      expect(fn.calls.single.$2['workspaceId'], 'a');
      expect(tester.widget<Text>(find.byKey(const Key('invite-url'))).data, token);
      expect(find.textContaining('https://'), findsNothing);
      expect(find.text(vi.inviteCodeShownOnce), findsOneWidget);
      expect(find.byKey(const Key('invite-send')), findsOneWidget); // Q261: bản phát hành đã có cổng chia sẻ
      expect(find.byKey(const Key('invite-send-link')), findsOneWidget);
      expect(find.text(vi.inviteCodeTitle), findsOneWidget);
      await tester.scrollUntilVisible(find.text(vi.inviteCodeManage.toUpperCase()), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(vi.inviteCodeManage.toUpperCase()), findsOneWidget);
      expect(find.text(vi.linkShareInviteTitle), findsNothing);
      expect(find.text(vi.linkShareRoleNoAdminCode), findsOneWidget);
      expect(find.text(vi.linkShareMessageNoNameCode), findsOneWidget);
      expect(find.text(vi.linkShareRoleNoAdmin), findsNothing);
      expect(find.text(vi.linkShareMessageNoName), findsNothing);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/invite_code_$mode.png'));
    });

    testWidgets('xem lời mời rồi tham gia: không bịa người mời; kéo không gian về ($mode)', (tester) async {
      await boot(tester, '/switch', dark: dark);
      fn.replies['previewInvite'] = {'workspaceName': 'Nhóm thiết kế', 'role': 'editor'};
      await tester.tap(find.byKey(const Key('switcher-invite')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('paste-code')), '  $token ');
      await tester.pump();
      await tester.tap(find.byKey(const Key('paste-open')));
      await tester.pumpAndSettle();
      expect(find.text('Nhóm thiết kế'), findsOneWidget);
      expect(find.textContaining('Linh Trần'), findsNothing);
      expect(find.text(vi.wsfMemberCount(0)), findsNothing);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/join_code_$mode.png'));
      await tester.ensureVisible(find.byType(SlideToJoin));
      await tester.tap(find.bySemanticsLabel(vi.wsfSlideOrTap));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(fn.calls.map((x) => x.$1), containsAllInOrder(['previewInvite', 'acceptInvite']));
      expect(synced, 1);
      expect(find.text(vi.wsfJoinedPlain(vi.roleNameEditor)), findsOneWidget);
    });
  }

  testWidgets('mã sai/hết hạn/thu hồi: cùng một thông báo, không hiện mã', (tester) async {
    await boot(tester, '/switch');
    fn.failure = const FunctionsFailure('not-found', 'x');
    await tester.tap(find.byKey(const Key('switcher-invite')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('paste-code')), token);
    await tester.pump();
    await tester.tap(find.byKey(const Key('paste-open')));
    await tester.pumpAndSettle();
    expect(find.text(vi.errInviteInvalid), findsOneWidget);
    expect(find.textContaining('Abc_def'), findsNothing);
  });

  testWidgets('chưa đăng nhập: chỉ mời đăng nhập, không hiện thẻ trống', (tester) async {
    await boot(tester, '/join/$token', signedIn: false);
    expect(find.text(vi.wsfLoginToSee), findsOneWidget);
    expect(fn.calls, isEmpty);
    await tester.tap(find.text(vi.wsfLogin));
    await tester.pumpAndSettle();
    expect(find.text('DANG NHAP'), findsOneWidget);
    expect(c.read(sessionProvider.notifier).pendingLocation, '/join/${Uri.encodeComponent(token)}');
  });
}

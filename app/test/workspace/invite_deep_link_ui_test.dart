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
import 'package:best_note/features/members/invite_link_page.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/env/app_link.dart';
import 'package:best_note/data/fake/fake_share_link_gateway.dart';
import 'package:best_note/data/providers/share_link_providers.dart';
import 'package:flutter/services.dart';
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
  final port = FakeSharePort();
  late ProviderContainer c;
  var synced = 0;

  Future<void> boot(WidgetTester tester, String location, {bool dark = false, bool signedIn = true, String lang = 'vi', double scale = 1}) async {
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
      sharePortProvider.overrideWithValue(port),
      appEnvProvider.overrideWithValue(AppEnv.prod),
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
        locale: Locale(lang),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('trang mời: có cả mã (nhập tay) lẫn liên kết, sao chép và gửi liên kết ($mode)', (tester) async {
      await boot(tester, '/invite', dark: dark);
      port.sent.clear();
      fn.replies['createInvite'] = {'inviteId': 'i1', 'token': token, 'expiresAt': 0};
      await tester.ensureVisible(find.byKey(const Key('invite-create')));
      await tester.tap(find.byKey(const Key('invite-create')));
      await tester.pumpAndSettle();
      final link = inviteLink(AppEnv.prod, token);
      expect(tester.widget<Text>(find.byKey(const Key('invite-url'))).data, token, reason: 'vẫn giữ mã để nhập tay');
      expect(tester.widget<Text>(find.byKey(const Key('invite-link-url'))).data, link);
      expect(find.text(vi.inviteLinkHint), findsOneWidget);

      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.ensureVisible(find.byKey(const Key('invite-copy-link')));
      await tester.tap(find.byKey(const Key('invite-copy-link')));
      await tester.pumpAndSettle();
      expect(copied, link);
      expect(find.text(vi.inviteLinkCopied), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('invite-send-link')));
      await tester.tap(find.byKey(const Key('invite-send-link')));
      await tester.pumpAndSettle();
      expect(port.sent.single, contains(link));
      expect(port.sent.single, isNot(contains('Studio Hoa Mai')), reason: 'lời nhắn không nêu tên không gian');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/invite_link_$mode.png'));
    });
  }

  for (final (lang, scale) in [('vi', 1.0), ('en', 1.0), ('ja', 1.0), ('vi', 2.0), ('en', 2.0), ('ja', 2.0)]) {
    testWidgets('hai nút liên kết cao bằng nhau, chữ một dòng ($lang, chữ ${scale}x)', (tester) async {
      await boot(tester, '/invite', lang: lang, scale: scale);
      fn.replies['createInvite'] = {'inviteId': 'i1', 'token': token, 'expiresAt': 0};
      final list = find.byType(Scrollable).first;
      // Chữ 200%: danh sách dựng lười nên phải cuộn tới.
      await tester.scrollUntilVisible(find.byKey(const Key('invite-create')), 200, scrollable: list);
      await tester.tap(find.byKey(const Key('invite-create')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const Key('invite-send-link')), 200, scrollable: list);
      await tester.pumpAndSettle();
      final copy = tester.getSize(find.byKey(const Key('invite-copy-link')));
      final send = tester.getSize(find.byKey(const Key('invite-send-link')));
      expect(copy.height, send.height);
      if (scale == 1) {
        for (final key in ['invite-copy-link', 'invite-send-link']) {
          final text = find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text));
          expect(tester.getSize(text).height, lessThan(30), reason: '$key xuống dòng');
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

}

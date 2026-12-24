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
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/features/members/members_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';
import '../support/test_fonts.dart';

void main() {
  setUpAll(loadTestFonts);

  late InMemoryDocStore store;
  late FakeFunctionsGateway fn;
  late ProviderContainer c;
  late String uid;

  Future<void> boot(WidgetTester tester, Widget home, {String lang = 'vi', bool dark = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
    final sp = await SharedPreferences.getInstance();
    final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    uid = auth.currentUser!.id;
    store = InMemoryDocStore();
    fn = FakeFunctionsGateway();
    await store.commit([
      DocWrite.set('users/$uid/memberships/a', {'wid': 'a', 'role': 'owner'}),
      DocWrite.set('users/$uid/memberships/b', {'wid': 'b', 'role': 'editor'}),
      DocWrite.set('workspaces/a', {'name': 'Studio Hoa Mai'}),
      DocWrite.set('workspaces/b', {'name': 'Gia đình'}),
      DocWrite.set('workspaces/a/members/$uid', {'role': 'owner', 'displayName': 'Lan Anh'}),
      DocWrite.set('workspaces/a/members/u2', {'role': 'editor'}),
    ]);
    c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [...AppLocalizations.localizationsDelegates],
        home: Scaffold(body: home),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openCreate(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('switcher-create')));
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets('bảng chuyển liệt kê không gian trên máy chủ (${dark ? 'tối' : 'sáng'})', (tester) async {
      await boot(tester, const WorkspaceSwitcherBody(), dark: dark);
      expect(find.text('Nhà'), findsOneWidget);
      expect(find.text('Studio Hoa Mai'), findsOneWidget);
      expect(find.text('Gia đình'), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cloud_switcher_${dark ? 'dark' : 'light'}.png'));
    });
  }

  testWidgets('tạo không gian chung: gọi createWorkspace rồi mở nó', (tester) async {
    await boot(tester, const WorkspaceSwitcherBody());
    fn.replies['createWorkspace'] = {'workspaceId': 'n'};
    await store.commit([DocWrite.set('users/$uid/memberships/n', {'wid': 'n', 'role': 'owner'}), DocWrite.set('workspaces/n', {'name': 'Đội mới'})]);
    await openCreate(tester);
    await tester.enterText(find.byKey(const Key('create-name')), 'Đội mới');
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cloud_create_light.png'));
    await tester.tap(find.byKey(const Key('create-submit')));
    await tester.pumpAndSettle();
    expect(fn.calls.single.$2, {'name': 'Đội mới'});
    expect(c.read(currentWorkspaceIdProvider), 'n');
    expect(find.byKey(const Key('create-name')), findsNothing);
  });

  for (final lang in ['vi', 'en', 'ja']) {
    testWidgets('mất mạng ($lang): báo cần mạng, không đóng hộp, không đổi không gian', (tester) async {
      await boot(tester, const WorkspaceSwitcherBody(), lang: lang);
      fn.failure = const FunctionsFailure('unavailable');
      await openCreate(tester);
      await tester.enterText(find.byKey(const Key('create-name')), 'x');
      await tester.tap(find.byKey(const Key('create-submit')));
      await tester.pumpAndSettle();
      expect(find.text(lookupAppLocalizations(Locale(lang)).wsAdminNeedNet), findsOneWidget);
      expect(find.byKey(const Key('create-name')), findsOneWidget);
      expect(c.read(currentWorkspaceIdProvider), 'local-ws');
    });
  }

  testWidgets('thành viên chưa có tên hiện "Chưa đặt tên"', (tester) async {
    await boot(tester, Consumer(builder: (context, ref, _) => const MembersPage()));
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('a');
    await tester.pumpAndSettle();
    expect(find.text('Lan Anh'), findsOneWidget);
    expect(find.text('Chưa đặt tên'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cloud_members_light.png'));
  });
}

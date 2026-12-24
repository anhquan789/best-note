import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/features/auth/delete/delete_confirm_page.dart';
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
const pw = 'mat-khau-bi-mat';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  late FakeFunctionsGateway fn;
  late InMemoryDocStore store;
  late FirebaseAuthRepository auth;
  late String uid;

  Future<void> boot(WidgetTester tester, {bool owned = false, bool pending = false, bool dark = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
    await auth.signUpWithEmail('lan@example.com', pw);
    uid = auth.currentUser!.id;
    store = InMemoryDocStore();
    fn = FakeFunctionsGateway();
    await store.commit([
      DocWrite.set('users/$uid', {'name': 'Lan'}),
      DocWrite.set('users/$uid/memberships/m', {'role': 'editor'}),
      DocWrite.set('workspaces/m', {'name': 'Của người khác'}),
      if (owned) ...[DocWrite.set('users/$uid/memberships/o', {'role': 'owner'}), DocWrite.set('workspaces/o', {'name': 'Studio Hoa Mai'})],
      if (pending) ...[
        DocWrite.set('users/$uid/memberships/d', {'role': 'owner'}),
        DocWrite.set('workspaces/d', {'name': 'Nhóm cũ', 'deleteAt': DateTime.utc(2027, 1, 5)}),
      ],
    ]);
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
    ]);
    addTearDown(c.dispose);
    final router = GoRouter(initialLocation: '/delete/confirm', routes: [
      GoRoute(path: '/delete/confirm', builder: (_, _) => const DeleteConfirmPage()),
      GoRoute(path: '/delete/done', builder: (_, _) => const Scaffold(body: Text('XONG'))),
      GoRoute(path: '/settings/profile', builder: (_, _) => const Scaffold(body: Text('HO SO'))),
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
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.enterText(find.descendant(of: find.byKey(const Key('del-password')), matching: find.byType(TextField)), pw);
    await tester.tap(find.text(vi.authDelConfirmVerifyBtn));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text(vi.authDelConfirmTypeInstead));
    await tester.tap(find.text(vi.authDelConfirmTypeInstead));
    await tester.pump();
    await tester.enterText(find.byType(TextField), vi.authDelConfirmWord);
    await tester.pump();
    await tester.ensureVisible(find.text(vi.authDelConfirmFinal));
    await tester.tap(find.text(vi.authDelConfirmFinal));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  for (final dark in [false, true]) {
    testWidgets('báo trước: còn làm chủ và không gian đang chờ xóa (${dark ? 'tối' : 'sáng'})', (tester) async {
      await boot(tester, owned: true, pending: true, dark: dark);
      expect(find.text(vi.authDelSharedBlocked('Studio Hoa Mai')), findsOneWidget);
      expect(find.text(vi.authDelSharedPending('Nhóm cũ')), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/delete_shared_${dark ? 'dark' : 'light'}.png'));
    });
  }

  testWidgets('không làm chủ gì: không có cảnh báo; xóa gọi leaveAllWorkspaces rồi mới xong', (tester) async {
    await boot(tester);
    expect(find.byKey(const Key('del-shared-blocked')), findsNothing);
    expect(find.byKey(const Key('del-shared-pending')), findsNothing);
    await confirm(tester);
    expect(fn.calls.single.$1, 'leaveAllWorkspaces');
    expect(find.text('XONG'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('máy chủ từ chối vì còn làm chủ: nói rõ lý do, không xóa gì', (tester) async {
    await boot(tester, owned: true);
    fn.failure = const FunctionsFailure('failed-precondition', 'ownerMustTransfer');
    await confirm(tester);
    expect(find.text(vi.wsAdminErrOwnerMustTransfer), findsOneWidget);
    expect(auth.currentUser, isNotNull);
    expect(await store.get('users/$uid'), isNotNull);
  });

  testWidgets('đăng nhập đã cũ: yêu cầu xác minh lại', (tester) async {
    await boot(tester);
    fn.failure = const FunctionsFailure('failed-precondition', 'recentLoginRequired');
    await confirm(tester);
    expect(find.byKey(const Key('del-password')), findsOneWidget);
    expect(find.text(vi.wsAdminErrRecentLogin), findsOneWidget);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('mất mạng khi rời: báo lỗi mạng có nút thử lại', (tester) async {
    await boot(tester);
    fn.failure = const FunctionsFailure('unavailable');
    await confirm(tester);
    expect(find.text(vi.authDelErrCloudNetwork), findsOneWidget);
    expect(auth.currentUser, isNotNull);
  });
}

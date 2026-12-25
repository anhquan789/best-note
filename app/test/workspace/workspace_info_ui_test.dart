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
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:best_note/features/workspace_admin/ws_settings_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';
import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  late FakeFunctionsGateway fn;
  late FakeFirebaseAuthGateway gw;
  late ProviderContainer c;
  var ops = 0;

  Future<void> boot(WidgetTester tester, Widget home, {bool dark = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
    final sp = await SharedPreferences.getInstance();
    gw = FakeFirebaseAuthGateway();
    final auth = FirebaseAuthRepository(gw);
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    final uid = auth.currentUser!.id;
    final store = InMemoryDocStore();
    fn = FakeFunctionsGateway();
    await store.commit([
      DocWrite.set('users/$uid/memberships/a', {'role': 'owner'}),
      DocWrite.set('workspaces/a', {'name': 'Studio Hoa Mai', 'colorIndex': 1}),
      DocWrite.set('workspaces/a/members/$uid', {'role': 'owner', 'displayName': 'Lan'}),
    ]);
    c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
      // Ghi outbox mặc định gọi bộ điều phối đồng bộ ở Zone gốc (đồng hồ thật), giữ khóa DB trong đồng hồ giả của widget test.
      outboxRecorderProvider.overrideWith((ref) => OutboxRecorder(ref.watch(appDatabaseProvider), now: () => DateTime.utc(2026), newOpId: () => 'op${ops++}')),
      // Hồ sơ nay ghi vào DB gốc qua recorder gốc (review Q189): cũng không được kích bộ điều phối ở Zone gốc.
      baseOutboxRecorderProvider.overrideWith((ref) => OutboxRecorder(ref.watch(baseDatabaseProvider), now: () => DateTime.utc(2026), newOpId: () => 'op${ops++}')),
    ]);
    addTearDown(c.dispose);
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('a');
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets('đổi tên không gian chung ở Cài đặt: gọi hàm, báo đã lưu (${dark ? 'tối' : 'sáng'})', (tester) async {
      await boot(tester, const WsSettingsPage(), dark: dark);
      await tester.enterText(find.byType(TextField).first, 'Studio Mai');
      await tester.pump();
      await tester.ensureVisible(find.text(vi.wsAdminSave));
      await tester.tap(find.text(vi.wsAdminSave));
      await tester.pumpAndSettle();
      expect(fn.calls.single.$2, {'workspaceId': 'a', 'name': 'Studio Mai', 'colorIndex': 1});
      expect(find.text(vi.wsAdminSaved), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ws_info_${dark ? 'dark' : 'light'}.png'));
    });
  }

  Future<void> saveName(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField).first, name);
    await tester.pump();
    await tester.tap(find.text(vi.authProfileSave));
    await tester.pumpAndSettle();
  }

  testWidgets('đổi tên hồ sơ: ghi lên tài khoản rồi đồng bộ không gian chung', (tester) async {
    await boot(tester, const ProfilePage());
    await saveName(tester, 'Lan Anh');
    expect(gw.currentUser!.displayName, 'Lan Anh');
    expect(fn.calls.single.$1, 'syncMemberProfile');
    expect(find.text(vi.authProfileSaved), findsOneWidget);
  });

  testWidgets('đồng bộ lỗi: nói rõ, giữ nút Lưu để thử lại', (tester) async {
    await boot(tester, const ProfilePage());
    fn.failure = const FunctionsFailure('unavailable');
    await saveName(tester, 'Lan Anh');
    expect(find.text(vi.authProfileNotShared), findsOneWidget);
    expect(find.text(vi.authProfileSaved), findsNothing);
    fn.failure = null;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(); // thông báo trượt ra hẳn, không che nút
    await tester.tap(find.text(vi.authProfileSave));
    await tester.pumpAndSettle();
    expect(fn.calls.length, 2);
    expect(find.text(vi.authProfileSaved), findsOneWidget);
  });
}

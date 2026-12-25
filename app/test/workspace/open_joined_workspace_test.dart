import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart' show noteDocumentsRepositoryProvider;
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider, syncNowActionProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
const token = 'b.Abc_def-ghiJKLmnopQRStuvwxyz0123456789ABCDE';

class _Store extends InMemoryDocStore {
  bool offline = false;
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => offline ? Future.error(const DocUnavailable()) : super.list(collectionPath, limit: limit);
}

/// Review #551 góp ý 3: tham gia bằng mã xong thì "Mở ghi chú" mở đúng không gian vừa tham gia.
void main() {
  setUpAll(loadTestFonts);

  late FakeFunctionsGateway fn;
  late _Store store;
  late ProviderContainer c;
  late String uid;
  var ops = 0;

  Future<void> boot(WidgetTester tester, {String role = 'viewer'}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
    final sp = await SharedPreferences.getInstance();
    final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    uid = auth.currentUser!.id;
    store = _Store();
    fn = FakeFunctionsGateway();
    fn.replies['previewInvite'] = {'workspaceName': 'Nhóm thiết kế', 'role': role};
    fn.replies['acceptInvite'] = {'workspaceId': 'b', 'role': role};
    c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
      // Không đánh thức bộ đồng bộ thật khi ghi (nó giữ khóa DB dưới đồng hồ giả).
      outboxRecorderProvider.overrideWith((ref) => OutboxRecorder(ref.watch(appDatabaseProvider), now: () => DateTime.utc(2026), newOpId: () => 'op${ops++}')),
      // Máy chủ thêm chỉ mục khi nhận lời mời; lượt đồng bộ sau đó là lúc danh sách có không gian mới.
      syncNowActionProvider.overrideWithValue(() async {
        await store.commit([
          DocWrite.set('users/$uid/memberships/b', {'role': role}),
          DocWrite.set('workspaces/b', {'name': 'Nhóm thiết kế'}),
        ]);
      }),
    ]);
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).signIn();
    await c.read(workspacesProvider.future);
    final router = GoRouter(initialLocation: '/join/$token', routes: [
      GoRoute(path: '/join/:token', builder: (_, s) => JoinPage(token: s.pathParameters['token']!)),
      GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('GHI CHU'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildTheme(Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> join(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(SlideToJoin));
    await tester.tap(find.bySemanticsLabel(vi.wsfSlideOrTap));
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  Future<void> openNotes(WidgetTester tester) async {
    await tester.tap(find.text(vi.wsfOpenNotes));
    await tester.pumpAndSettle();
    expect(find.text('GHI CHU'), findsOneWidget);
  }

  testWidgets('tham gia xong: "Mở ghi chú" mở không gian vừa tham gia, vai và kho ghi chú đi theo', (tester) async {
    await boot(tester);
    await join(tester);
    expect(c.read(currentWorkspaceIdProvider), 'local-ws', reason: 'chưa bấm thì chưa chuyển');
    await openNotes(tester);
    expect(c.read(currentWorkspaceIdProvider), 'b');
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    expect(c.read(appDatabaseProvider).workspaceId, 'b');
  });

  testWidgets('ghi chú tạo sau khi mở nằm ở không gian vừa tham gia, không nằm ở không gian cá nhân', (tester) async {
    await boot(tester, role: 'editor');
    await join(tester);
    await openNotes(tester);
    final repo = c.read(noteDocumentsRepositoryProvider);
    final note = await repo.create(const NoteDocument(id: 'n1', title: 'Ghi chú nhóm', blocks: [], revision: 0));
    expect((await repo.load(note.id)).title, 'Ghi chú nhóm');
    expect(c.read(appDatabaseProvider).workspaceId, 'b');
    await c.read(workspacesProvider.notifier).switchTo('local-ws');
    await expectLater(c.read(noteDocumentsRepositoryProvider).load(note.id), throwsA(isA<DocumentException>()));
  });

  testWidgets('tham gia thất bại (hết mạng): báo lỗi, vẫn ở không gian đang mở', (tester) async {
    await boot(tester);
    fn.failure = const FunctionsFailure('unavailable');
    await join(tester);
    expect(find.text(vi.wsfOpenNotes), findsNothing);
    expect(c.read(currentWorkspaceIdProvider), 'local-ws');
  });

  testWidgets('tham gia được nhưng mất mạng trước khi tải danh sách: vẫn mở ghi chú ở không gian đang mở', (tester) async {
    await boot(tester);
    await join(tester);
    store.offline = true;
    c.invalidate(workspacesProvider);
    await openNotes(tester);
    expect(c.read(currentWorkspaceIdProvider), 'local-ws');
  });
}

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/account_deletion_providers.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_peers.dart';
import 'package:best_note/features/auth/delete/delete_confirm_page.dart';
import 'package:best_note/features/auth/delete/delete_done_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
const email = 'lan.anh@example.com', pw = 'mat-khau-bi-mat';

class _FlakyStore extends InMemoryDocStore {
  Object? failWith;
  @override
  Future<void> commit(List<DocWrite> writes) {
    final f = failWith;
    if (f != null) return Future.error(f);
    return super.commit(writes);
  }
}

/// Q163: màn xác nhận xóa tài khoản đã nối thật: xác minh bằng mật khẩu, xóa đám mây, xóa tài khoản, màn kết quả; lỗi mạng/quyền hiện rõ.
void main() {
  setUpAll(loadTestFonts);

  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository auth;
  late _FlakyStore store;
  late ProviderContainer c;
  late String uid;

  Future<void> boot(WidgetTester tester, {bool real = true, String lang = 'vi', bool dark = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    gw = FakeFirebaseAuthGateway();
    auth = FirebaseAuthRepository(gw);
    await auth.signUpWithEmail(email, pw);
    uid = auth.currentUser!.id;
    store = _FlakyStore();
    await store.commit([
      DocWrite.set('users/$uid', {'name': 'Lan'}),
      DocWrite.set('workspaces/p_$uid', {'name': 'Nhà'}),
      DocWrite.set('workspaces/p_$uid/members/$uid', {'role': 'owner'}),
      DocWrite.set('workspaces/p_$uid/notes/n1', {'title': 'x'}),
    ]);
    c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      if (real) authRepositoryProvider.overrideWithValue(auth),
      if (real) docStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(c.dispose);
    final router = GoRouter(initialLocation: '/delete/confirm', routes: [
      GoRoute(path: '/delete/confirm', builder: (_, _) => const DeleteConfirmPage()),
      GoRoute(path: '/delete/done', builder: (_, state) => DeleteDonePage(cloud: state.uri.queryParameters['cloud'] == '1')),
      GoRoute(path: '/settings/profile', builder: (_, _) => const Scaffold(body: Text('HO SO'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> verify(WidgetTester tester, String password) async {
    await tester.enterText(find.descendant(of: find.byKey(const Key('del-password')), matching: find.byType(TextField)), password);
    await tester.tap(find.text(vi.authDelConfirmVerifyBtn));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> typeAndConfirm(WidgetTester tester) async {
    await tester.tap(find.text(vi.authDelConfirmTypeInstead));
    await tester.pump();
    await tester.enterText(find.byType(TextField), vi.authDelConfirmWord);
    await tester.pump();
    await tester.tap(find.text(vi.authDelConfirmFinal));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('tài khoản thật: hiện email thật và ô mật khẩu; chưa xác minh thì chưa xóa được', (tester) async {
    await boot(tester);
    expect(find.text(email), findsOneWidget);
    expect(find.byKey(const Key('del-password')), findsOneWidget);
    expect(find.text(vi.authDelConfirmReauth), findsNothing, reason: 'không còn nút Google giả');
    expect(find.text('quan@example.com'), findsNothing);
    expect(await store.get('workspaces/p_$uid'), isNotNull);
  });

  testWidgets('sai mật khẩu: báo lỗi, vẫn chưa xác minh', (tester) async {
    await boot(tester);
    await verify(tester, 'sai-roi');
    expect(find.byKey(const Key('del-auth-error')), findsOneWidget);
    expect(find.text(vi.authDelConfirmVerified), findsNothing);
  });

  testWidgets('xác minh đúng rồi xác nhận: xóa đám mây, xóa tài khoản, sang màn kết quả; không còn dấu; dữ liệu máy không đụng', (tester) async {
    await boot(tester);
    await verify(tester, pw);
    expect(find.text(vi.authDelConfirmVerified), findsOneWidget);
    // Tên người khác ở các không gian chung mà máy này đã nhớ (Q385) cũng phải mất; của tài khoản khác thì giữ.
    const other = Member(id: 'b', name: 'Bình', initial: 'B', colorIndex: 0, role: WorkspaceRole.editor);
    for (final (u, w) in [(uid, 'ws1'), (uid, 'ws2'), ('$uid-khac', 'ws1')]) {
      await c.read(peersCacheProvider).save(u, w, const [other]);
    }
    await typeAndConfirm(tester);
    expect(c.read(sharedPreferencesProvider)!.getKeys().where((k) => k.startsWith('peers.')), hasLength(1));
    expect(c.read(peersCacheProvider).load('$uid-khac', 'ws1'), isNotEmpty);
    expect(await store.get('workspaces/p_$uid'), isNull);
    expect(await store.get('users/$uid'), isNull);
    expect(auth.currentUser, isNull);
    expect(find.text(vi.authDelDoneTitle), findsOneWidget);
    expect(find.text(vi.authDelDoneCloud1), findsOneWidget);
    expect(find.text(vi.authDelDoneCloud3), findsOneWidget);
    expect(c.read(sharedPreferencesProvider)!.getKeys().where((k) => k.startsWith('pref.deletePending')), isEmpty);
  });

  testWidgets('mất mạng giữa chừng: báo rõ và có nút Thử lại; tài khoản đăng nhập còn nguyên; thử lại xong thì sang màn kết quả', (tester) async {
    await boot(tester);
    await verify(tester, pw);
    store.failWith = const DocUnavailable();
    await typeAndConfirm(tester);
    expect(find.byKey(const Key('del-cloud-error')), findsOneWidget);
    expect(find.text(vi.authDelErrCloudNetwork), findsOneWidget);
    expect(auth.currentUser, isNotNull);
    expect(c.read(sharedPreferencesProvider)!.getKeys().where((k) => k.startsWith('pref.deletePending')), isNotEmpty, reason: 'dấu còn để lần mở sau tiếp tục');
    store.failWith = null;
    await tester.tap(find.text(vi.authDelRetry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(vi.authDelDoneCloud1), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('máy chủ từ chối (Rules chưa cập nhật): báo đúng nguyên nhân, không có nút Thử lại vô ích, không xóa tài khoản', (tester) async {
    await boot(tester);
    await verify(tester, pw);
    store.failWith = const DocPermissionDenied();
    await typeAndConfirm(tester);
    expect(find.text(vi.authDelErrCloudPermission), findsOneWidget);
    expect(find.text(vi.authDelRetry), findsNothing);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('cần đăng nhập lại gần đây: yêu cầu xác minh lại mật khẩu (đám mây đã xóa)', (tester) async {
    await boot(tester);
    await verify(tester, pw);
    gw.failNext('requires-recent-login');
    await typeAndConfirm(tester);
    expect(find.byKey(const Key('del-password')), findsOneWidget, reason: 'quay lại bước xác minh');
    expect(find.byKey(const Key('del-auth-error')), findsOneWidget);
    expect(await store.get('workspaces/p_$uid'), isNull);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('phiên cục bộ (không có đám mây): giữ luồng cũ, không có ô mật khẩu', (tester) async {
    await boot(tester, real: false);
    expect(find.byKey(const Key('del-password')), findsNothing);
    expect(find.text(vi.authDelConfirmReauth), findsOneWidget);
    expect(c.read(accountDeleterProvider), isNull);
  });

  testWidgets('guard: màn kết quả vẫn mở được khi phiên đã mất; màn xác nhận thì không', (tester) async {
    const out = SessionState();
    expect(guardRedirect(out, Uri.parse('/delete/done?cloud=1')), isNull);
    expect(guardRedirect(out, Uri.parse('/delete/confirm')), '/welcome');
  });
}

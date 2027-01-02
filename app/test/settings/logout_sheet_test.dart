import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/logout_sheet.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart' show SyncScheduler, SyncTimer;
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

class _NoTimer implements SyncTimer {
  @override
  void cancel() {}
}

class _NoTimers implements SyncScheduler {
  @override
  SyncTimer schedule(Duration delay, void Function() callback) => _NoTimer();
}

class _Store extends InMemoryDocStore {
  bool offline = false, deny = false;
  void _net() {
    if (offline) throw const DocUnavailable();
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    _net();
    return super.get(path);
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    _net();
    return super.list(collectionPath, limit: limit);
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    _net();
    if (deny) throw const DocPermissionDenied();
    return super.commit(writes);
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    _net();
    if (deny) throw const DocPermissionDenied();
    return super.runTransaction(body);
  }
}

// ignore: library_private_types_in_public_api
late _Store store;
late AppDatabase db;
late ProviderContainer c;
late FirebaseAuthRepository auth;

Future<void> boot(WidgetTester tester, {SyncBlock block = SyncBlock.none, bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final sp = await SharedPreferences.getInstance();
  auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
  await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
  final uid = auth.currentUser!.id;
  store = _Store();
  await store.commit([
    DocWrite.set('users/$uid/memberships/w1', {'role': 'editor'}),
    DocWrite.set('workspaces/w1', {'name': 'Nhóm'}),
  ]);
  db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
  addTearDown(db.close);
  c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    authRepositoryProvider.overrideWithValue(auth),
    baseDatabaseProvider.overrideWithValue(db),
    appDatabaseProvider.overrideWithValue(db),
    docStoreProvider.overrideWithValue(store),
    syncBlockProvider.overrideWithValue(block),
    syncSchedulerProvider.overrideWithValue(_NoTimers()), // không để hẹn giờ thử lại treo trong đồng hồ giả
  ]);
  addTearDown(c.dispose);
  c.read(sessionProvider.notifier).signIn();
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (context, _) => Scaffold(body: Center(child: TextButton(onPressed: () => showLogoutSheet(context), child: const Text('MO'))))),
    GoRoute(path: '/login', builder: (_, _) => const Scaffold(body: Text('DANG NHAP'))),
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
}

var _seq = 0;
Future<String> queue(String title, {String? workspace}) async {
  final view = workspace == null ? db : AppDatabase.view(db, workspace);
  final id = 'f${++_seq}';
  await view.outbox.enqueue(OutboxOp(opId: 'op-$id', entity: 'folder', entityId: id, kind: OutboxKind.create, payload: '{"name":"$title","colorIndex":1}', baseRevision: -1, createdAt: DateTime.utc(2026)));
  return 'op-$id';
}

Future<void> open(WidgetTester tester) async {
  await tester.tap(find.text('MO'));
  await tester.pumpAndSettle();
}

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

bool get signedIn => c.read(sessionProvider).signedIn;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() async {
    useTolerantGoldenComparator();
    await loadTestFonts();
  });

  testWidgets('không còn thay đổi: nói đã gửi hết, đăng xuất thì đăng xuất THẬT và giữ dữ liệu máy', (tester) async {
    await boot(tester);
    await open(tester);
    expect(find.text(vi.logoutCleanText), findsOneWidget);
    expect(find.text(vi.logoutSyncAndOut), findsNothing);
    await tester.tap(find.text(vi.logoutSignOut));
    await settle(tester);
    expect(find.text('DANG NHAP'), findsOneWidget);
    expect((signedIn, auth.currentUser), (false, null));
  });

  testWidgets('đóng hộp thoại khi đang báo "Đã đăng xuất" thì vẫn đăng xuất thật', (tester) async {
    await boot(tester);
    await open(tester);
    await tester.tap(find.text(vi.logoutSignOut));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(vi.logoutDoneTitle), findsOneWidget);
    await tester.tapAt(const Offset(200, 20)); // chạm ra ngoài
    await settle(tester);
    expect(find.text('DANG NHAP'), findsOneWidget);
    expect((signedIn, auth.currentUser), (false, null));
  });

  testWidgets('một thay đổi: hiện đúng số và đúng tên, không có mục mẫu', (tester) async {
    await boot(tester);
    await queue('Thư mục của tôi');
    await open(tester);
    expect(find.text(vi.logoutUnsynced(1)), findsOneWidget);
    expect(find.text('Thư mục của tôi'), findsOneWidget);
  });

  testWidgets('nhiều thay đổi gồm không gian chung: đồng bộ thật rồi mới đăng xuất', (tester) async {
    await boot(tester);
    await queue('Riêng A');
    await queue('Riêng B');
    await queue('Của nhóm', workspace: 'w1');
    await open(tester);
    expect(find.text(vi.logoutUnsynced(3)), findsOneWidget);
    await tester.tap(find.text(vi.logoutSyncAndOut));
    await settle(tester);
    expect(find.text('DANG NHAP'), findsOneWidget);
    final uid = db.workspaceId.substring(2);
    expect((await store.list('workspaces/p_$uid/folders', limit: 10)).length, 2);
    expect((await store.list('workspaces/w1/folders', limit: 10)).length, 1);
    expect(signedIn, isFalse);
  });

  testWidgets('mất mạng: không báo thành công, không tự đăng xuất, thay đổi còn nguyên', (tester) async {
    await boot(tester);
    await queue('Chưa gửi được');
    store.offline = true;
    await open(tester);
    await tester.tap(find.text(vi.logoutSyncAndOut));
    await settle(tester);
    expect(find.text(vi.logoutSyncFailed), findsOneWidget);
    expect(find.text(vi.logoutDoneTitle), findsNothing);
    expect(find.text(vi.logoutUnsynced(1)), findsOneWidget);
    expect((signedIn, auth.currentUser != null), (true, true));
  });

  testWidgets('máy chủ từ chối khi đồng bộ: nói rõ còn thay đổi bị từ chối, không tự đăng xuất', (tester) async {
    await boot(tester);
    await queue('Bị chặn');
    store.deny = true;
    await open(tester);
    await tester.tap(find.text(vi.logoutSyncAndOut));
    await settle(tester);
    expect(find.text(vi.logoutDoneTitle), findsNothing);
    expect(signedIn, isTrue);
    expect(find.textContaining(vi.logoutSyncFailed.split('.').first), findsOneWidget);
  });

  testWidgets('đã có thay đổi bị từ chối (ở không gian chung): nói rõ, muốn thoát phải xác nhận', (tester) async {
    await boot(tester);
    final op = await queue('Bị từ chối', workspace: 'w1');
    await AppDatabase.view(db, 'w1').outbox.markRejected(op, reason: 'permission_denied');
    await open(tester);
    expect(find.text(vi.logoutNeedsReview(1)), findsOneWidget);
    expect(find.text(vi.logoutCleanText), findsNothing);
    await tester.tap(find.text(vi.logoutKeepOut(1)));
    await settle(tester);
    expect(signedIn, isTrue, reason: 'chưa tích xác nhận');
    await tester.tap(find.text(vi.logoutAck));
    await tester.pumpAndSettle();
    await tester.tap(find.text(vi.logoutKeepOut(1)));
    await settle(tester);
    expect(signedIn, isFalse);
    expect(await AppDatabase.view(db, 'w1').outbox.byStatus(OutboxStatus.rejected), hasLength(1), reason: 'không xóa gì khi đăng xuất');
  });

  testWidgets('đồng bộ đang tắt: nói thay đổi chỉ nằm trên máy, không có nút đồng bộ, giữ nguyên khi đăng xuất', (tester) async {
    await boot(tester, block: SyncBlock.disabled);
    await queue('Chỉ ở máy');
    await open(tester);
    expect(find.text(vi.logoutOffText), findsOneWidget);
    expect(find.text(vi.logoutSyncAndOut), findsNothing);
    await tester.tap(find.text(vi.logoutAck));
    await tester.pumpAndSettle();
    await tester.tap(find.text(vi.logoutKeepOut(1)));
    await settle(tester);
    expect(signedIn, isFalse);
    expect(await db.outbox.byStatus(OutboxStatus.pending), hasLength(1));
  });

  testWidgets('phiên chỉ trên máy: chữ riêng, không đếm, đăng xuất được', (tester) async {
    await boot(tester, block: SyncBlock.notRealAccount);
    await open(tester);
    expect(find.text(vi.logoutLocalText), findsOneWidget);
    expect(find.text(vi.logoutSyncAndOut), findsNothing);
    await tester.tap(find.text(vi.logoutSignOut));
    await settle(tester);
    expect(signedIn, isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets('ảnh: còn thay đổi chưa gửi (${dark ? 'tối' : 'sáng'})', (tester) async {
      await boot(tester, dark: dark);
      await queue('Kế hoạch ra mắt');
      await queue('Ghi chú khách hàng');
      await queue('Của nhóm thiết kế', workspace: 'w1');
      await open(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/logout_unsent_${dark ? 'dark' : 'light'}.png'));
    });
  }
}

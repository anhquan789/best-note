import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/profile/account_identity.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart' show SyncScheduler, SyncTimer;
import 'package:best_note/features/settings/settings_profile_card.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

/// Kho không nối được: không lượt đồng bộ nào thành công, nên giờ "vừa xong" không che mất chữ cần kiểm.
class _Down extends InMemoryDocStore {
  @override
  Future<Map<String, Object?>?> get(String path) => Future.error(const DocUnavailable());
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

class _NoTimer implements SyncTimer {
  @override
  void cancel() {}
}

class _NoTimers implements SyncScheduler {
  @override
  SyncTimer schedule(Duration delay, void Function() callback) => _NoTimer();
}

Future<ProviderContainer> pump(WidgetTester tester, {SyncBlock block = SyncBlock.none, Map<String, Object> prefs = const {}, bool down = false, bool offline = false, int queued = 0}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
  await auth.signUpWithEmail('lan.nguyen@example.com', 'mat-khau-dai');
  final uid = auth.currentUser!.id;
  SharedPreferences.setMockInitialValues({for (final e in prefs.entries) e.key.replaceAll('<uid>', lastSyncedUidKey(uid)): e.value});
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
  addTearDown(db.close);
  for (var i = 0; i < queued; i++) {
    await db.outbox.enqueue(OutboxOp(opId: 'q$i', entity: 'folder', entityId: 'f$i', kind: OutboxKind.create, payload: '{"name":"x"}', baseRevision: -1, createdAt: DateTime.utc(2026)));
  }
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
    useLocalDataProvider.overrideWithValue(true),
    authRepositoryProvider.overrideWithValue(auth),
    baseDatabaseProvider.overrideWithValue(db),
    docStoreProvider.overrideWithValue(down ? _Down() : InMemoryDocStore()),
    syncBlockProvider.overrideWithValue(block),
    if (offline) offlineProvider.overrideWith(_Offline.new),
    syncSchedulerProvider.overrideWithValue(_NoTimers()),
  ]);
  addTearDown(c.dispose);
  c.read(sessionProvider.notifier).signIn();
  await tester.pumpWidget(UncontrolledProviderScope(
    key: UniqueKey(),
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: SettingsProfileCard()),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1)); // kho không gian giả trả lời sau 200 ms
  await tester.pumpAndSettle();
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  test('tên: hồ sơ trước, rồi tên tài khoản, rồi phần trước @; chữ cái đầu không cắt đôi emoji/chữ Nhật', () {
    expect(accountDisplayName(profile: 'Lan', account: 'L. N.', email: 'a@b.c'), 'Lan');
    expect(accountDisplayName(profile: '  ', account: '田中 優子', email: 'a@b.c'), '田中 優子');
    expect(accountDisplayName(profile: '', account: '', email: 'lan.nguyen@example.com'), 'lan.nguyen');
    expect(accountDisplayName(profile: '', account: '', email: ''), '');
    expect(initialOf('👩‍🚀 Lan'), '👩‍🚀');
    expect(initialOf('田中'), '田');
    expect(initialOf('ấn độ'), 'Ấ');
    expect(initialOf(''), '?');
  });

  testWidgets('đăng nhập thật chưa đặt tên: thẻ hiện phần trước @ và email, không còn "?"', (tester) async {
    await pump(tester);
    expect(find.text('lan.nguyen'), findsOneWidget);
    expect(find.text('lan.nguyen@example.com'), findsOneWidget);
    expect(find.text('?'), findsNothing);
    expect(find.text('L'), findsOneWidget);
  });

  testWidgets('chưa từng đồng bộ có chữ riêng, không còn giờ ghi cứng', (tester) async {
    await pump(tester, down: true);
    expect(find.text(vi.syncLastNever), findsOneWidget);
    expect(find.textContaining('14:32'), findsNothing);
  });

  testWidgets('giờ đồng bộ gần nhất được nhớ qua lần mở app sau', (tester) async {
    final at = DateTime.now().toUtc().subtract(const Duration(days: 3));
    await pump(tester, down: true, prefs: {'<uid>': at.toIso8601String()});
    expect(find.text(vi.syncLastNever), findsNothing);
    expect(find.text(vi.syncLastJustNow), findsNothing);
    expect(find.textContaining('Đồng bộ lần cuối'), findsOneWidget);
  });

  testWidgets('đồng bộ xong thì giờ thật hiện lên và được lưu', (tester) async {
    final c = await pump(tester);
    await c.read(syncCoordinatorProvider).syncNow();
    await tester.pumpAndSettle();
    expect(find.text(vi.syncLastJustNow), findsOneWidget);
    final uid = c.read(authRepositoryProvider).currentUser!.id;
    expect(c.read(sharedPreferencesProvider)!.getString(lastSyncedUidKey(uid)), isNotNull);
  });

  testWidgets('ngoại tuyến: đếm thay đổi chờ gửi thật, không còn "3 chờ" ghi cứng', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến'), findsOneWidget);
    await pump(tester, offline: true, queued: 2);
    expect(find.text('Ngoại tuyến · 2 chờ'), findsOneWidget);
  });

  testWidgets('đồng bộ tắt và phiên chỉ trên máy có chữ riêng', (tester) async {
    await pump(tester, block: SyncBlock.disabled);
    expect(find.text(vi.settingsSyncDisabled), findsOneWidget);
    await pump(tester, block: SyncBlock.notRealAccount);
    expect(find.text(vi.settingsSyncLocalOnly), findsOneWidget);
  });
}

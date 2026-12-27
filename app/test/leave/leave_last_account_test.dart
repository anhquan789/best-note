import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/features/auth/delete/delete_confirm_page.dart';
import 'package:best_note/features/auth/delete/delete_owner_page.dart';
import 'package:best_note/features/settings/local_data_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q349: xóa tài khoản (hai màn) và hoàn tác chuyển dữ liệu trên máy: rời màn giữa lúc ghi.
/// [gate] chỉ giữ lần ghi đầu tiên SAU khi test bật [armed] (phần dựng dữ liệu chạy ngay).
class _Store extends InMemoryDocStore {
  _Store(this.gate);
  final Gate gate;
  var armed = false;
  @override
  Future<void> commit(List<DocWrite> writes) async {
    if (armed) await gate.pass(() => const DocPermissionDenied());
    return super.commit(writes);
  }
}

class _Admin extends FakeWorkspaceAdminRepository {
  _Admin(this.gate);
  final Gate gate;
  var armed = false;
  @override
  Future<List<WorkspaceSummary>> loadAll() async {
    if (armed) await gate.pass(() => const WorkspaceAdminException(WorkspaceAdminError.needsNetwork));
    return super.loadAll();
  }
}

class _Ledger extends InMemoryLocalMigrationStore {
  _Ledger(this.gate);
  final Gate gate;
  var armed = false;
  @override
  Future<List<String>> readLedger() async {
    if (armed) await gate.pass();
    return super.readLedger();
  }
}

const _pw = 'mat-khau-bi-mat';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  group('xóa tài khoản: xác nhận', () {
    Future<(Gate, GoRouter)> start(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
      await auth.signUpWithEmail('lan@example.com', _pw);
      final uid = auth.currentUser!.id;
      final gate = Gate();
      final store = _Store(gate);
      await store.commit([DocWrite.set('users/$uid', {'name': 'Lan'}), DocWrite.set('workspaces/p_$uid', {'name': 'Nhà'}), DocWrite.set('workspaces/p_$uid/members/$uid', {'role': 'owner'}), DocWrite.set('workspaces/p_$uid/notes/n1', {'title': 'x'})]);
      final router = GoRouter(initialLocation: '/home', routes: [
        GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
        GoRoute(path: '/delete/confirm', builder: (_, _) => const DeleteConfirmPage()),
        GoRoute(path: '/delete/done', builder: (_, _) => const Scaffold(body: Text('XONG'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp), authRepositoryProvider.overrideWithValue(auth), docStoreProvider.overrideWithValue(store)],
        child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
      ));
      router.push('/delete/confirm');
      await wait(tester);
      await tester.enterText(find.descendant(of: find.byKey(const Key('del-password')), matching: find.byType(TextField)), _pw);
      await press(tester, find.text(vi.authDelConfirmVerifyBtn));
      await press(tester, find.text(vi.authDelConfirmTypeInstead));
      await tester.enterText(find.byType(TextField).last, vi.authDelConfirmWord);
      await tester.pump();
      store.armed = true;
      await press(tester, find.text(vi.authDelConfirmFinal));
      await leave(tester, router);
      return (gate, router);
    }

    testWidgets('rời trang rồi mới xóa xong: vẫn đưa tới màn kết quả vì tài khoản đã mất', (tester) async {
      final (gate, _) = await start(tester);
      await release(tester, gate);
      expect(find.text('XONG'), findsOneWidget);
    });

    testWidgets('rời trang rồi mới hỏng: báo ở trang đang mở', (tester) async {
      final (gate, _) = await start(tester);
      await release(tester, gate, fail: true);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('mở lại trang xác nhận, lần xóa cũ mới hỏng thì không lỗi', (tester) async {
      final (gate, router) = await start(tester);
      router.push('/delete/confirm');
      await wait(tester);
      await release(tester, gate, fail: true);
      expect(find.byType(DeleteConfirmPage), findsOneWidget);
    });
  });

  group('xóa tài khoản: chủ không gian chuyển quyền', () {
    Future<(Gate, GoRouter)> start(WidgetTester tester) async {
      final gate = Gate();
      final repo = _Admin(gate);
      final router = await openPage(tester, (_) => const DeleteOwnerPage(), [cloudAdminUidProvider.overrideWithValue('u1'), workspaceAdminRepositoryProvider.overrideWithValue(repo)]);
      await wait(tester);
      repo.armed = true;
      await press(tester, find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('del-transfer-')).first);
      await leave(tester, router);
      return (gate, router);
    }

    for (final fail in [false, true]) {
      testWidgets('rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong: không bị kéo sang màn chuyển quyền'}', (tester) async {
        final (gate, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('HOME'), findsOneWidget);
      });
    }

    testWidgets('mở lại, lần chuyển cũ mới xong thì ở yên', (tester) async {
      final (gate, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      expect(find.byType(DeleteOwnerPage), findsOneWidget);
    });
  });

  group('dữ liệu trên máy: hoàn tác', () {
    final t0 = DateTime.utc(2026, 5, 1, 9);

    Future<void> drift(WidgetTester tester) async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<(Gate, AppDatabase, GoRouter)> start(WidgetTester tester) async {
      final source = AppDatabase(NativeDatabase.memory());
      final target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
      addTearDown(source.close);
      addTearDown(target.close);
      final gate = Gate();
      final ledger = _Ledger(gate);
      var op = 0;
      final migrator = LocalDataMigrator(source: source, target: target, uid: 'u1', outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'op${++op}'), isLocked: (_) => false, store: ledger, batchSize: 10, pauseWhen: () async => false, now: () => t0);
      await tester.runAsync(() async {
        await source.notes.insert(NoteRecord(doc: const NoteDocument(id: 'n1', title: 'T', folderId: '', revision: 3, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'x')]), updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: 'local', tagIds: const []));
        await migrator.run();
      });
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final router = await openPage(tester, (_) => const LocalDataPage(), [sharedPreferencesProvider.overrideWithValue(sp), localMigratorProvider.overrideWith((ref) async => migrator)]);
      await drift(tester);
      await press(tester, find.byKey(const Key('local-data-undo')));
      ledger.armed = true;
      await press(tester, find.byKey(const Key('local-data-undo-confirm')));
      await leave(tester, router);
      return (gate, target, router);
    }

    testWidgets('rời trang giữa lúc hoàn tác: vẫn gỡ xong', (tester) async {
      final (gate, target, _) = await start(tester);
      await release(tester, gate);
      await drift(tester);
      expect(tester.takeException(), isNull);
      expect(await tester.runAsync(() => target.notes.byId('n1')), isNull);
    });

    testWidgets('mở lại, lần hoàn tác cũ mới xong thì không lỗi', (tester) async {
      final (gate, _, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      await drift(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(LocalDataPage), findsOneWidget);
    });
  });
}

import 'dart:async';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart' show SyncScheduler, SyncTimer;
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/app_localizations_en.dart';
import 'package:best_note/l10n/app_localizations_ja.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';
import '../support/test_fonts.dart';

/// Q379: người dùng thử có dữ liệu rồi mới đăng nhập, phát hành, DB trên đĩa, máy chủ `InMemoryDocStore`, cổng đăng nhập giả:
/// dùng thử (không Firebase) → mở bản có tài khoản → đăng ký → chuyển dữ liệu → bật đồng bộ → đủ trên máy chủ → đăng xuất → đăng nhập lại,
/// máy thứ hai cùng tài khoản, tài khoản khác, và tắt app giữa chừng khi chuyển dữ liệu / lúc đăng xuất.
class _NoTimer implements SyncTimer {
  @override
  void cancel() {}
}

class _NoTimers implements SyncScheduler {
  @override
  SyncTimer schedule(Duration delay, void Function() callback) => _NoTimer();
}

/// Một máy: thư mục dữ liệu riêng (DB tệp) và prefs riêng.
class _Device {
  _Device(this.dir, this.prefs);
  final Directory dir;
  final SharedPreferences prefs;
}

class _Hook {
  int batch = 50;
  Future<void> Function(LocalMigrationProgress)? onBatch;
}

const _pw = 'mat-khau-dai-123';
const _emailA = 'lan@example.com';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('trial_to_account'));
  tearDown(() => tmp.deleteSync(recursive: true));

  for (final spec in <(String, LanguageChoice, AppLocalizations)>[
    ('vi', LanguageChoice.vi, AppLocalizationsVi()),
    ('en', LanguageChoice.en, AppLocalizationsEn()),
    ('ja', LanguageChoice.ja, AppLocalizationsJa()),
  ]) {
    final (code, choice, l) = spec;
    testWidgets('dùng thử rồi đăng nhập, $code', (tester) async {
      Future<_Device> newDevice(String name) async {
        SharedPreferences.setMockInitialValues({'pref.language': choice.name});
        final d = Directory(p.join(tmp.path, name))..createSync();
        return _Device(d, await SharedPreferences.getInstance());
      }

      final store = InMemoryDocStore();
      final fn = FakeFunctionsGateway();
      final hook = _Hook();

      List<Override> overrides(_Device d, {FakeFirebaseAuthGateway? gw}) => [
            releaseModeProvider.overrideWithValue(true),
            useLocalDataProvider.overrideWithValue(true),
            dbOnDiskProvider.overrideWithValue(true),
            appDatabaseOpenerProvider.overrideWithValue((uid) => NativeDatabase(File(p.join(d.dir.path, 'db_$uid.sqlite')))),
            localSourceOpenerProvider.overrideWithValue(() async {
              final f = File(p.join(d.dir.path, 'db_local.sqlite'));
              return f.existsSync() ? NativeDatabase(f) : null;
            }),
            sharedPreferencesProvider.overrideWithValue(d.prefs),
            bootRoleOverride(debug: false),
            notificationsGatewayProvider.overrideWithValue(FakeNotificationsGateway()),
            fileShareGatewayProvider.overrideWithValue(FakeFileShareGateway()),
            exportTempDirProvider.overrideWithValue(() async => Directory(p.join(d.dir.path, 'export'))..createSync()),
            syncSchedulerProvider.overrideWithValue(_NoTimers()),
            if (gw != null) ...[
              firebaseReadyProvider.overrideWithValue(true),
              firebaseAuthGatewayProvider.overrideWithValue(gw),
              docStoreProvider.overrideWithValue(store),
              functionsGatewayProvider.overrideWithValue(fn),
              localMigratorBuilderProvider.overrideWith((ref) => ({required source, required uid, required store}) => LocalDataMigrator(
                    source: source,
                    target: ref.read(baseDatabaseProvider),
                    uid: uid,
                    outbox: ref.read(baseOutboxRecorderProvider),
                    isLocked: (_) => false,
                    store: store,
                    batchSize: hook.batch,
                    onBatch: (pr) async => await hook.onBatch?.call(pr),
                  )),
            ],
          ];

      Future<void> settle([int n = 6]) async {
        for (var i = 0; i < n; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      Future<ProviderContainer> open(_Device d, {FakeFirebaseAuthGateway? gw}) async {
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(ProviderScope(key: UniqueKey(), overrides: overrides(d, gw: gw), child: const BestNoteApp()));
        await settle();
        return ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
      }

      Future<void> close() async {
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      }

      Future<R?> T<R>(Future<R> f) async {
        var done = false;
        R? value;
        Object? error;
        unawaited(f.then<void>((v) => value = v, onError: (Object e) => error = e).whenComplete(() => done = true));
        for (var i = 0; !done && i < 600; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (error != null) throw error!;
        expect(done, isTrue, reason: 'một việc ghi/đọc không xong sau 6 giây');
        return value;
      }

      String loc(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

      void clean(String step) {
        expect(tester.takeException(), isNull, reason: '[$code] $step: ngoại lệ chưa bắt');
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final s = (t.data ?? '').toLowerCase();
          for (final bad in ['giả lập', 'simulated', 'シミュレーション', l.commentsUnknownAuthor.toLowerCase(), l.errFeatureUnavailable.toLowerCase()]) {
            expect(s.contains(bad), isFalse, reason: '[$code] $step: có chữ "$s"');
          }
        }
      }

      /// Ghi chú phải còn cả chữ, thư mục và thẻ đã gắn, không chỉ còn tên.
      Future<void> intact(ProviderContainer c) async {
        for (final n in (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes) {
          final doc = (await T(c.read(noteDocumentsRepositoryProvider).load(n.id)))!;
          final folders = {for (final f in (await T(c.read(foldersRepositoryProvider).load()))!) f.id: f.name};
          final tags = {for (final t in (await T(c.read(tagsRepositoryProvider).load()))!) t.id: t.name};
          expect([doc.blocks.map((b) => b.text).join(), folders[doc.folderId], [for (final t in n.tagIds) tags[t]]], ['banana-split', 'Work', ['plan']], reason: '[$code] nội dung, thư mục, thẻ của ghi chú');
        }
      }

      /// Những gì người dùng thấy ở không gian đang mở (đọc qua kho).
      Future<Map<String, List<String>>> snapshot(ProviderContainer c) async {
        await intact(c);
        return {
            'notes': ((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((n) => n.title).toList()..sort()),
            'folders': ((await T(c.read(foldersRepositoryProvider).load()))!.map((f) => f.name).toList()..sort()),
            'tags': ((await T(c.read(tagsRepositoryProvider).load()))!.map((x) => x.name).toList()..sort()),
            'events': ((await T(c.read(calendarProvider.future)))!.events.map((e) => e.title).toList()..sort()),
            'tasks': (((await T(c.read(tasksRepositoryProvider).load(today: DateTime.now(), from: DateTime.now().subtract(const Duration(days: 7)), to: DateTime.now().add(const Duration(days: 7)))))!.tasks.map((x) => x.title).toList())..sort()),
          };
      }
      const mine = {
        'notes': ['Weekly plan'],
        'folders': ['Work'],
        'tags': ['plan'],
        'events': ['Dentist'],
        'tasks': ['Buy milk'],
      };

      Future<void> tapKey(String k) async {
        await tester.tap(find.byKey(Key(k)));
        await settle(10);
      }

      /// Màn đăng nhập → đồng ý → giới thiệu → chọn không gian ("Để sau"), như người dùng bấm. Dừng khi tới danh sách ghi chú.
      Future<void> signInUi(ProviderContainer c, String email, {bool signUp = false, bool createWorkspace = false}) async {
        if (find.byKey(const Key('login-email')).evaluate().isEmpty) {
          await tester.tap(find.text(l.authIntroStart));
          await settle();
        }
        if (signUp) {
          await tester.tap(find.byKey(const Key('login-toggle-mode')));
          await settle(2);
        }
        await tester.enterText(find.descendant(of: find.byKey(const Key('login-email')), matching: find.byType(EditableText)), email);
        await tester.enterText(find.descendant(of: find.byKey(const Key('login-password')), matching: find.byType(EditableText)), _pw);
        await tester.tap(find.byKey(const Key('login-submit')));
        await settle(12);
        for (var i = 0; i < 6 && loc(c) != '/notes'; i++) {
          switch (loc(c)) {
            case '/consent':
              await tester.tap(find.text(l.authConsentDecline));
            case '/intro':
              await tester.tap(find.text(l.authIntroSkip));
            case '/choose':
              if (createWorkspace) {
                await tester.tap(find.text(l.authChooseCreate));
                await settle();
                await tester.enterText(find.byType(TextField), 'Home');
                await settle(2);
                await tester.tap(find.text(l.wsfCreateTitle).last);
                await settle(10);
                await tester.tap(find.text(l.wsfOpenNotes));
              } else {
                await tester.tap(find.text(l.authChooseLater));
              }
            default:
              fail('[$code] kẹt ở ${loc(c)} khi đăng nhập');
          }
          await settle(10);
        }
      }

      /// Các bảng hiện sau đăng nhập: hỏi bật đồng bộ và hỏi đưa dữ liệu trên máy vào tài khoản. Trả về những gì đã làm.
      Future<List<String>> answerSheets({bool sync = true, bool migrate = true, bool expectMigrate = false}) async {
        final did = <String>[];
        for (var i = 0; i < (expectMigrate ? 40 : 8); i++) {
          if (find.byKey(const Key('sync-optin-enable')).evaluate().isNotEmpty) {
            await tapKey(sync ? 'sync-optin-enable' : 'sync-optin-later');
            did.add(sync ? 'sync' : 'sync-later');
          } else if (find.byKey(const Key('local-mig-do')).evaluate().isNotEmpty) {
            await tapKey(migrate ? 'local-mig-do' : 'local-mig-later');
            did.add(migrate ? 'migrate' : 'migrate-later');
            if (migrate && find.byKey(const Key('local-mig-close')).evaluate().isNotEmpty) await tapKey('local-mig-close');
          } else if (find.byKey(const Key('setup-offer')).evaluate().isNotEmpty) {
            // Bảng "Tùy chỉnh nhanh" hiện một lần ở máy mới (chữ "Để sau" của nó trùng nút của hộp đưa dữ liệu, nên tìm trong bảng của nó).
            await tester.tap(find.descendant(of: find.byKey(const Key('setup-offer')), matching: find.text(l.setupOfferLater)));
            await settle(10);
          } else if (i > 2 && !(expectMigrate && !did.contains('migrate'))) {
            break;
          } else {
            // Chờ thật nhiều hơn giờ giả: hộp hỏi đọc DB tệp để biết có dữ liệu cần đưa, việc đó chạy theo giờ thật.
            for (var k = 0; k < 6; k++) {
              await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
        }
        return did;
      }

      /// Bản dùng thử cài mới trên một máy: đủ năm loại dữ liệu ở DB `local`.
      Future<void> seedTrial(_Device d) async {
        var c = await open(d);
        await tester.tap(find.text(l.authIntroStart));
        await settle();
        await tester.tap(find.byKey(const Key('login-local')));
        await settle();
        await tester.tap(find.text(l.authConsentDecline));
        await settle(8);
        await tester.tap(find.text(l.authIntroSkip));
        await settle();
        await tester.tap(find.text(l.authChooseCreate));
        await settle();
        await tester.enterText(find.byType(TextField), 'Home');
        await settle(2);
        await tester.tap(find.text(l.wsfCreateTitle).last);
        await settle(10);
        await tester.tap(find.text(l.wsfOpenNotes));
        await settle();
        expect(loc(c), '/notes');
        final folder = (await T(c.read(foldersRepositoryProvider).create('Work', 1)))!;
        final tag = (await T(c.read(tagsRepositoryProvider).create('plan', 2)))!;
        final doc = (await T(c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'n-week', title: 'Weekly plan', folderId: folder.id, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'banana-split')]))))!;
        await T(c.read(noteActionsRepositoryProvider).setTags(doc.id, [tag.id]));
        final n0 = DateTime.now().toUtc();
        final start = DateTime.utc(n0.year, n0.month, n0.day + 2, 5);
        await T(c.read(calendarProvider.future));
        await T(c.read(calendarProvider.notifier).createTimed(title: 'Dentist', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh'));
        await T(c.read(tasksProvider.future));
        await T(c.read(tasksProvider.notifier).create('Buy milk', DateTime.now()));
        expect(await snapshot(c), mine, reason: 'dữ liệu của bản dùng thử');
        clean('bản dùng thử');
        await close();
        expect(File(p.join(d.dir.path, 'db_local.sqlite')).existsSync(), isTrue);
      }

      Future<Map<String, List<String>>> server(String uid) async {
        Future<List<String>> names(String coll) async => [
              for (final d in (await T(store.list('workspaces/p_$uid/$coll', limit: 200)))!)
                if (d.data['deletedAt'] == null && d.data['purged'] != true) (d.data['title'] ?? d.data['name'] ?? '').toString()
            ]..sort();
        return {'notes': await names('notes'), 'folders': await names('folders'), 'tags': await names('tags'), 'events': await names('events'), 'tasks': await names('tasks')};
      }

      const empty = {'notes': <String>[], 'folders': <String>[], 'tags': <String>[], 'events': <String>[], 'tasks': <String>[]};

      // ── 1. Bản dùng thử (chưa có Firebase).
      final dev1 = await newDevice('may1');
      await seedTrial(dev1);

      // ── 2. Cập nhật lên bản có tài khoản, cùng máy: đăng ký, bật đồng bộ, đưa dữ liệu vào tài khoản.
      final gwA = FakeFirebaseAuthGateway();
      var c = await open(dev1, gw: gwA);
      await signInUi(c, _emailA, signUp: true, createWorkspace: true);
      // Lần đầu tạo không gian cá nhân (tên "Home") như người dùng mới.
      expect(loc(c), '/notes');
      expect(await answerSheets(expectMigrate: true), ['sync', 'migrate']);
      final uidA = c.read(currentUserIdProvider);
      expect(uidA, isNot('local'));
      expect(await snapshot(c), mine, reason: 'sau khi chuyển dữ liệu: đủ, không nhân đôi');
      clean('sau chuyển dữ liệu');

      // ── 3. Đồng bộ: đủ trên máy chủ, một bản mỗi thứ, và lần hai không nhân đôi.
      await T(c.read(syncCoordinatorProvider).syncNow());
      await settle(4);
      expect(await server(uidA), mine, reason: 'máy chủ phải có đủ, đúng một bản mỗi thứ');
      await T(c.read(syncCoordinatorProvider).syncNow());
      expect(await server(uidA), mine, reason: 'đồng bộ lần hai không được nhân đôi');
      clean('sau đồng bộ');

      // ── 4. Tắt mở lại vẫn đăng nhập; đăng xuất; đăng nhập lại.
      await close();
      c = await open(dev1, gw: gwA);
      expect(loc(c), '/notes', reason: 'mở lại vẫn đăng nhập');
      expect(await snapshot(c), mine);
      await c.read(authControllerProvider.notifier).signOut();
      await settle(6);
      expect(loc(c), '/welcome', reason: 'đăng xuất về màn chào');
      clean('đăng xuất');
      await signInUi(c, _emailA);
      expect(loc(c), '/notes');
      expect(await answerSheets(), isNot(contains('migrate')), reason: 'đã đưa rồi thì không hỏi lại');
      expect(await snapshot(c), mine, reason: 'đăng nhập lại: đủ, không nhân đôi');
      await T(c.read(syncCoordinatorProvider).syncNow());
      expect(await server(uidA), mine, reason: 'đăng nhập lại và đồng bộ: máy chủ vẫn một bản');
      clean('đăng nhập lại');

      // ── 5. Tài khoản khác trên cùng máy: không thấy dữ liệu của tài khoản trước.
      await c.read(authControllerProvider.notifier).signOut();
      await settle(6);
      await signInUi(c, 'binh@example.com', signUp: true);
      final sheetsB = await answerSheets();
      expect(sheetsB, isNot(contains('migrate')), reason: 'dữ liệu dùng thử đã thuộc tài khoản trước, không mời đưa vào tài khoản khác');
      final uidB = c.read(currentUserIdProvider);
      expect(uidB, isNot(uidA));
      expect(await snapshot(c), empty, reason: 'tài khoản khác không được thấy dữ liệu của tài khoản trước');
      await T(c.read(syncCoordinatorProvider).syncNow());
      expect(await server(uidB), empty);
      expect(await server(uidA), mine, reason: 'dữ liệu tài khoản trước còn nguyên trên máy chủ');
      clean('tài khoản khác');
      await close();

      // ── 6. Máy thứ hai, cùng tài khoản A: đủ dữ liệu, không nhân đôi.
      final dev2 = await newDevice('may2');
      final gwA2 = FakeFirebaseAuthGateway()..addAccount(_emailA, _pw);
      c = await open(dev2, gw: gwA2);
      await signInUi(c, _emailA);
      expect(c.read(currentUserIdProvider), uidA, reason: 'cùng tài khoản cùng mã người dùng');
      expect(await answerSheets(), ['sync'], reason: 'máy mới không có dữ liệu dùng thử nên không hỏi đưa dữ liệu');
      await T(c.read(syncCoordinatorProvider).syncNow());
      await settle(6);
      expect(await snapshot(c), mine, reason: 'máy thứ hai kéo về đủ dữ liệu');
      await T(c.read(syncCoordinatorProvider).syncNow());
      expect(await snapshot(c), mine, reason: 'đồng bộ lại không nhân đôi');
      expect(await server(uidA), mine);
      clean('máy thứ hai');
      await close();

      // ── 7. Tắt app giữa chừng khi chuyển dữ liệu: mở lại hỏi tiếp, xong đủ và không nhân đôi.
      final dev3 = await newDevice('may3');
      await seedTrial(dev3);
      final gwC = FakeFirebaseAuthGateway();
      hook.batch = 1;
      var batches = 0;
      hook.onBatch = (_) async {
        if (++batches == 2) throw StateError('tắt app giữa chừng');
      };
      c = await open(dev3, gw: gwC);
      await signInUi(c, 'chi@example.com', signUp: true);
      await tester.tap(find.byKey(const Key('sync-optin-later')));
      await settle(10);
      await tester.tap(find.byKey(const Key('local-mig-do')));
      await settle(10);
      tester.takeException(); // lượt chuyển bị ngắt đúng lúc "app bị tắt"
      await close();
      hook.onBatch = null;
      c = await open(dev3, gw: gwC);
      expect(loc(c), '/notes', reason: 'mở lại vẫn đăng nhập');
      expect(find.byKey(const Key('local-mig-do')).evaluate().isNotEmpty || find.byKey(const Key('local-mig-resume')).evaluate().isNotEmpty, isTrue, reason: 'lượt dở phải được hỏi tiếp');
      await tester.tap(find.byKey(find.byKey(const Key('local-mig-resume')).evaluate().isNotEmpty ? const Key('local-mig-resume') : const Key('local-mig-do')));
      await settle(12);
      if (find.byKey(const Key('local-mig-close')).evaluate().isNotEmpty) await tapKey('local-mig-close');
      expect(await snapshot(c), mine, reason: 'chuyển tiếp sau khi bị ngắt: đủ và không nhân đôi');
      clean('chuyển dữ liệu bị ngắt');

      // ── 8. Tắt app giữa chừng lúc đăng xuất: mở lại không kẹt, dữ liệu còn, đăng nhập lại đủ.
      final uidC = c.read(currentUserIdProvider);
      unawaited(c.read(authControllerProvider.notifier).signOut());
      await close();
      c = await open(dev3, gw: gwC);
      clean('mở lại sau khi tắt lúc đăng xuất');
      expect(['/notes', '/welcome'], contains(loc(c)), reason: 'không kẹt ở màn nào khác');
      if (loc(c) == '/welcome') {
        await signInUi(c, 'chi@example.com');
        await answerSheets(sync: false);
      }
      expect(c.read(currentUserIdProvider), uidC);
      expect(await snapshot(c), mine, reason: 'dữ liệu còn sau khi tắt lúc đăng xuất');
      await close();
    });
  }
}

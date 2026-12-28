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
import 'package:best_note/features/workspace/join_page.dart' show SlideToJoin;
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart' show currentRoleProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider, workspacesProvider;
import 'package:best_note/data/repositories/workspace_admin_repository.dart' show WorkspaceAdminException;
import 'package:best_note/data/local/local_workspace_store.dart' show localWorkspaceId;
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

import '../support/fake_cloud_functions.dart';
import '../support/test_fonts.dart';

/// Q382: không gian chung đi liền hai người, phát hành, DB trên đĩa, máy chủ giả `FakeCloud` trên `InMemoryDocStore`, hai tài khoản, hai máy.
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
const _emailB = 'binh@example.com';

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
    testWidgets('không gian chung hai người, $code', (tester) async {
      Future<_Device> newDevice(String name) async {
        SharedPreferences.setMockInitialValues({'pref.language': choice.name});
        final d = Directory(p.join(tmp.path, name))..createSync();
        return _Device(d, await SharedPreferences.getInstance());
      }

      final store = InMemoryDocStore();
      final cloud = FakeCloud(store);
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
              docStoreProvider.overrideWithValue(cloud.storeFor(() => gw.currentUser?.id)),
              functionsGatewayProvider.overrideWithValue(cloud.as(() => gw.currentUser?.id)),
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


      Future<ProviderContainer> launch(_Device d, FakeFirebaseAuthGateway gw) => open(d, gw: gw);

      /// Những gì người dùng thấy ở không gian đang mở.
      Future<Map<String, List<String>>> snapshot(ProviderContainer c) async => {
            'notes': ((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((n) => n.title).toList()..sort()),
            'folders': ((await T(c.read(foldersRepositoryProvider).load()))!.map((f) => f.name).toList()..sort()),
            'tags': ((await T(c.read(tagsRepositoryProvider).load()))!.map((x) => x.name).toList()..sort()),
            'events': ((await T(c.read(calendarProvider.future)))!.events.map((e) => e.title).toList()..sort()),
            'tasks': (((await T(c.read(tasksRepositoryProvider).load(today: DateTime.now(), from: DateTime.now().subtract(const Duration(days: 7)), to: DateTime.now().add(const Duration(days: 7)))))!.tasks.map((x) => x.title).toList())..sort()),
          };

      /// Mỗi người tạo đủ năm loại dữ liệu mang tên của mình trong không gian đang mở.
      Future<void> addData(ProviderContainer c, String who) async {
        final folder = (await T(c.read(foldersRepositoryProvider).create('Folder $who', 1)))!;
        final tag = (await T(c.read(tagsRepositoryProvider).create('tag-$who', 2)))!;
        final doc = (await T(c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'n-$who', title: 'Note $who', folderId: folder.id, blocks: [DocBlock(id: 'b-$who', kind: DocBlockKind.paragraph, text: 'text-$who')]))))!;
        await T(c.read(noteActionsRepositoryProvider).setTags(doc.id, [tag.id]));
        final n0 = DateTime.now().toUtc();
        final start = DateTime.utc(n0.year, n0.month, n0.day + 2, 5);
        await T(c.read(calendarProvider.future));
        await T(c.read(calendarProvider.notifier).createTimed(title: 'Event $who', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh'));
        await T(c.read(tasksProvider.future));
        await T(c.read(tasksProvider.notifier).create('Task $who', DateTime.now()));
      }

      Map<String, List<String>> of(List<String> whos) => {
            'notes': [for (final w in whos) 'Note $w'],
            'folders': [for (final w in whos) 'Folder $w'],
            'tags': [for (final w in whos) 'tag-$w'],
            'events': [for (final w in whos) 'Event $w'],
            'tasks': [for (final w in whos) 'Task $w'],
          };


      void clean(String step) {
        expect(tester.takeException(), isNull, reason: '[$code] $step: ngoại lệ chưa bắt');
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final s = (t.data ?? '').toLowerCase();
          for (final bad in ['giả lập', 'simulated', 'シミュレーション', l.commentsUnknownAuthor.toLowerCase(), l.errFeatureUnavailable.toLowerCase()]) {
            expect(s.contains(bad), isFalse, reason: '[$code] $step: có chữ "$s"');
          }
        }
      }

      Future<void> sync(ProviderContainer c) async {
        await T(c.read(syncCoordinatorProvider).syncNow());
        await T(c.read(syncCoordinatorProvider).syncNow());
      }

      /// Mở app, vào không gian chung [wid] (đăng nhập lại nếu cần) rồi đồng bộ.
      Future<ProviderContainer> openShared(_Device d, FakeFirebaseAuthGateway gw, String wid) async {
        final c = await launch(d, gw);
        await answerSheets();
        if (c.read(currentWorkspaceIdProvider) != wid) await T(c.read(workspacesProvider.notifier).switchTo(wid));
        await settle(6);
        await sync(c);
        return c;
      }


      Future<List<(String, String)>> members(String wid) async =>
          [for (final m in (await T(store.list('workspaces/$wid/members', limit: 50)))!) (m.id, '${m.data['role']}')]..sort((a, b) => a.$1.compareTo(b.$1));

      final gwA = FakeFirebaseAuthGateway(), gwB = FakeFirebaseAuthGateway();
      final devA = await newDevice('mayA'), devB = await newDevice('mayB');

      // ── 1. A đăng ký, vào không gian cá nhân, tạo không gian chung "Team" ở bộ chuyển không gian.
      var c = await launch(devA, gwA);
      await signInUi(c, _emailA, signUp: true);
      await answerSheets();
      expect(loc(c), '/notes');
      c.read(routerProvider).go('/settings');
      await settle(4);
      await tapKey('prof-switch');
      await tapKey('switcher-create');
      await tester.enterText(find.descendant(of: find.byKey(const Key('create-name')), matching: find.byType(EditableText)), 'Team');
      await settle(2);
      await tapKey('create-submit');
      await settle(10);
      final shared = (await T(store.list('workspaces', limit: 50)))!.where((d) => d.data['kind'] == 'shared').toList();
      expect(shared.map((d) => d.data['name']), ['Team'], reason: '[$code] không gian chung phải có trên máy chủ');
      final wid = shared.single.id;
      expect(await members(wid), [('uid-1', 'owner')]);

      // ── 2. A mời bằng liên kết (vai "người sửa") qua màn mời.
      c.read(routerProvider).go('/settings/members/invite');
      await settle(6);
      await tapKey('role-editor');
      await tapKey('invite-create');
      expect(cloud.tokens, hasLength(1), reason: '[$code] một lời mời được tạo');
      final token = cloud.tokens.single;
      expect((await T(store.list('workspaces/$wid/invites', limit: 10)))!.single.data['role'], 'editor');
      await close();

      // ── 3. B đăng ký trên máy khác, mở liên kết, trượt để tham gia.
      gwB.addAccount('dummy@example.com', 'x'); // để B không trùng mã "uid-1" của A (mỗi cổng giả đánh số riêng)
      c = await launch(devB, gwB);
      await signInUi(c, _emailB, signUp: true);
      await answerSheets();
      c.read(routerProvider).go('/join/$token');
      await settle(8);
      await tester.ensureVisible(find.byType(SlideToJoin));
      await tester.tap(find.bySemanticsLabel(l.wsfSlideOrTap));
      await settle(12);
      expect(await members(wid), [('uid-1', 'owner'), ('uid-2', 'editor')], reason: '[$code] B vào với vai người sửa');
      await tester.tap(find.text(l.wsfOpenNotes));
      await settle(10);
      expect(loc(c), '/notes');
      expect(c.read(currentWorkspaceIdProvider), wid, reason: '[$code] B đang ở không gian vừa tham gia');
      await sync(c);
      expect(await snapshot(c), of([]), reason: '[$code] không gian mới chưa có gì, và không lẫn dữ liệu cá nhân');

      // ── 4. B tạo dữ liệu, rồi A mở lên thấy đủ; A tạo thêm, B thấy đủ.
      await addData(c, 'B');
      await sync(c);
      await close();
      c = await openShared(devA, gwA, wid);
      expect(await snapshot(c), of(['B']), reason: '[$code] A thấy dữ liệu của B');
      c.read(routerProvider).go('/notes');
      await settle(8);
      expect(find.text('Note B'), findsOneWidget, reason: '[$code] danh sách của A hiện ghi chú của B');
      expect(find.text(l.membersPageNoName), findsWidgets, reason: '[$code] hàng của người kia hiện tác giả là thành viên (chưa đặt tên), không để trống');
      clean('A xem danh sách có ghi chú của B');
      await addData(c, 'A');
      await sync(c);
      expect(await snapshot(c), of(['A', 'B']));
      await close();
      c = await openShared(devB, gwB, wid);
      expect(await snapshot(c), of(['A', 'B']), reason: '[$code] B thấy dữ liệu của A');
      c.read(routerProvider).go('/notes');
      await settle(8);
      expect(find.text('Note A'), findsOneWidget, reason: '[$code] danh sách của B hiện ghi chú của A');
      expect(find.text(l.membersPageNoName), findsWidgets, reason: '[$code] hàng của người kia hiện tác giả là thành viên (chưa đặt tên), không để trống');
      clean('B xem danh sách có ghi chú của A');

      // Dữ liệu chung nằm ở không gian chung trên máy chủ, không lẫn vào không gian cá nhân của ai.
      Future<List<String>> serverTitles(String path, String field) async =>
          [for (final d in (await T(store.list(path, limit: 100)))!) if (d.data['purged'] != true && d.data['deletedAt'] == null) '${d.data[field]}']..sort();
      expect(await serverTitles('workspaces/$wid/notes', 'title'), ['Note A', 'Note B']);
      for (final u in ['uid-1', 'uid-2']) {
        expect(await serverTitles('workspaces/p_$u/notes', 'title'), isEmpty, reason: '[$code] dữ liệu chung không được lẫn vào không gian cá nhân của $u');
      }
      await close();

      // ── 5. B gõ thêm chữ vào ghi chú của mình nhưng CHƯA đồng bộ; A đổi B sang chỉ xem (qua màn); B mở lại.
      c = await openShared(devB, gwB, wid);
      cloud.offline.add('uid-2'); // B mất mạng khi gõ: chữ chỉ có trên máy
      final bDoc = (await T(c.read(noteDocumentsRepositoryProvider).load('n-B')))!;
      await T(c.read(noteDocumentsRepositoryProvider).save(bDoc.copyWith(blocks: [DocBlock(id: 'b-B', kind: DocBlockKind.paragraph, text: 'text-B chua-gui')])));
      await settle(4);
      await close();
      c = await openShared(devA, gwA, wid);
      c.read(routerProvider).go('/settings/members/uid-2');
      await settle(8);
      await tapKey('change-role');
      await tapKey('role-viewer');
      await tester.tap(find.text(l.membersPageSaveRole));
      await settle(12);
      expect(await members(wid), [('uid-1', 'owner'), ('uid-2', 'viewer')], reason: '[$code] B thành người chỉ xem');
      await close();

      // ── 6. B có mạng lại, mở app khi đã là người chỉ xem: chữ chưa gửi bị máy chủ từ chối nhưng KHÔNG mất; B không sửa được nữa.
      cloud.offline.remove('uid-2');
      c = await openShared(devB, gwB, wid);
      await settle(6);
      expect(c.read(currentRoleProvider), WorkspaceRole.viewer, reason: '[$code] B thấy mình là người chỉ xem');
      final stillMine = (await T(c.read(noteDocumentsRepositoryProvider).load('n-B')))!;
      expect(stillMine.blocks.map((b) => b.text).join(), 'text-B chua-gui', reason: '[$code] chữ chưa gửi của B vẫn còn trên máy');
      final serverNote = (await T(store.get('workspaces/$wid/notes/n-B')))!;
      expect('$serverNote', isNot(contains('chua-gui')), reason: '[$code] máy chủ không nhận thay đổi của người chỉ xem');
      expect((await T(c.read(rejectedOpIdsProvider.future)))!, isNotEmpty, reason: '[$code] thay đổi bị từ chối được giữ lại để B sao chép');
      c.read(routerProvider).go('/notes/edit/n-B');
      await settle(10);
      expect(find.text(l.edEdBannerViewer), findsOneWidget, reason: '[$code] màn sửa báo "chỉ xem"');
      expect(find.text(l.edEdRejectedTitle), findsOneWidget, reason: '[$code] hiện thẻ "thay đổi bị từ chối" kèm chữ để sao chép');
      for (final e in tester.widgetList<EditableText>(find.byType(EditableText))) {
        expect(e.readOnly, isTrue, reason: '[$code] ô nhập phải khóa');
      }
      await close();

      // ── 7. A gỡ B khỏi không gian (qua màn); B mở lại: không còn thấy dữ liệu chung, dữ liệu cá nhân còn nguyên.
      c = await openShared(devA, gwA, wid);
      c.read(routerProvider).go('/settings/members/uid-2');
      await settle(8);
      await tapKey('remove-member');
      await tapKey('remove-confirm');
      await settle(10);
      expect(await members(wid), [('uid-1', 'owner')], reason: '[$code] B đã bị gỡ');
      expect((await T(store.get('users/uid-2/memberships/$wid'))), isNull, reason: '[$code] chỉ mục "không gian của tôi" của B cũng bị gỡ');
      final adminAfter = (await T(store.get('workspaces/$wid')))!;
      expect(adminAfter['memberCount'], 1);
      await close();
      c = await launch(devB, gwB);
      await answerSheets();
      await settle(10);
      expect((await T(c.read(workspacesProvider.future)))!.map((w) => w.id), isNot(contains(wid)), reason: '[$code] B không còn thấy không gian chung trong danh sách');
      await expectLater(T(c.read(workspacesProvider.notifier).switchTo(wid)), throwsA(isA<WorkspaceAdminException>()), reason: '[$code] B không vào lại được bằng cách chuyển');
      final personalB = await snapshot(c);
      expect(personalB['notes'], isNot(contains('Note A')), reason: '[$code] không còn dữ liệu chung trong không gian cá nhân của B');
      expect(personalB['notes'], isNot(contains('Note B')));
      await close();

      // ── 8. A mời lại (người sửa); B mở liên kết mới và trượt tham gia: thấy lại dữ liệu chung.
      c = await openShared(devA, gwA, wid);
      c.read(routerProvider).go('/settings/members/invite');
      await settle(6);
      await tapKey('role-editor');
      await tapKey('invite-create');
      expect(cloud.tokens, hasLength(2));
      final token2 = cloud.tokens.last;
      await close();
      c = await launch(devB, gwB);
      await answerSheets();
      c.read(routerProvider).go('/join/$token2');
      await settle(8);
      await tester.ensureVisible(find.byType(SlideToJoin));
      await tester.tap(find.bySemanticsLabel(l.wsfSlideOrTap));
      await settle(12);
      await tester.tap(find.text(l.wsfOpenNotes));
      await settle(10);
      expect(await members(wid), [('uid-1', 'owner'), ('uid-2', 'editor')], reason: '[$code] B vào lại với vai người sửa');
      expect(c.read(currentWorkspaceIdProvider), wid);
      await sync(c);
      expect((await snapshot(c))['notes'], containsAll(['Note A', 'Note B']), reason: '[$code] B thấy lại dữ liệu chung');
      await close();

      // ── 9. B rời không gian (qua màn, xóa bản trên máy); A vẫn đủ dữ liệu, và chủ không rời được khi chưa chuyển quyền.
      c = await openShared(devB, gwB, wid);
      c.read(routerProvider).go('/settings/workspace/leave');
      await settle(8);
      await tapKey('leave-understand-switch');
      await tapKey('leave-confirm');
      await settle(12);
      expect(await members(wid), [('uid-1', 'owner')], reason: '[$code] B đã rời');
      expect(await T(store.get('users/uid-2/memberships/$wid')), isNull);
      expect(loc(c), '/notes', reason: '[$code] rời xong B về danh sách ghi chú');
      expect((await T(c.read(workspacesProvider.future)))!.map((w) => w.id), isNot(contains(wid)), reason: '[$code] B không còn thấy không gian chung');
      expect(c.read(currentWorkspaceIdProvider), isNot(wid));
      await close();
      c = await openShared(devA, gwA, wid);
      expect((await snapshot(c))['notes'], ['Note A', 'Note B'], reason: '[$code] B rời đi, dữ liệu chung vẫn còn cho A');
      c.read(routerProvider).go('/settings/workspace/leave');
      await settle(8);
      expect(find.byKey(const Key('leave-blocked')), findsOneWidget, reason: '[$code] chủ duy nhất không rời được, phải chuyển quyền hoặc xóa');
      expect(await members(wid), [('uid-1', 'owner')]);
      // Cuối hành trình: không gian cá nhân của A không lẫn dữ liệu chung.
      c.read(currentWorkspaceIdProvider.notifier).set(localWorkspaceId);
      await settle(6);
      expect((await snapshot(c))['notes'], isEmpty, reason: '[$code] không gian cá nhân của A không có ghi chú của không gian chung');
      await close();
    });
  }
}

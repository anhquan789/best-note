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

/// Q386: hai app cùng mở ở không gian chung (một bên là app, bên kia là lệnh thẳng lên máy chủ giả như máy của người kia), phát hành, DB trên đĩa, máy chủ giả `FakeCloud` trên `InMemoryDocStore`, hai tài khoản, hai máy.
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
    testWidgets('hai app cùng mở, $code', (tester) async {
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


      Future<void> sync(ProviderContainer c) async {
        await T(c.read(syncCoordinatorProvider).syncNow());
        await T(c.read(syncCoordinatorProvider).syncNow());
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


      // B đang mở app ở không gian chung, trên màn sửa một ghi chú của mình; Lan (máy kia, đang mở cùng lúc) là lệnh thẳng lên máy chủ giả.
      await addData(c, 'B');
      await sync(c);
      final a = cloud.as(() => 'uid-1'), b = cloud.as(() => 'uid-2');
      Future<void> pump(int n) async {
        for (var k = 0; k < n; k++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      List<String> allText() => [for (final t in tester.widgetList<Text>(find.byType(Text))) t.data ?? ''];
      // Thông báo mất quyền: bản thường hoặc bản kèm số thay đổi chưa gửi (chữ đang gõ có thể được tính là chưa gửi).
      bool lostNotice() => allText().any((t) => t == l.wsLostNotice('Team') || t.startsWith(l.wsLostNoticeUnsent('Team', 0).split('0').first));
      c.read(routerProvider).go('/notes/edit/n-B');
      await settle(10);
      expect(c.read(currentRoleProvider), WorkspaceRole.editor);
      expect(find.text(l.edEdBannerViewer), findsNothing);

      // ── S1. B đang gõ; Lan hạ B xuống chỉ xem: vai ở máy theo, màn sửa khóa, chữ đang gõ không mất và được báo.
      await tester.enterText(find.byType(EditableText).last, 'dang go do');
      await a.call('setMemberRole', {'workspaceId': wid, 'targetUid': 'uid-2', 'role': 'viewer'});
      await pump(6); // lưu tự động xong
      await sync(c);
      await sync(c);
      await pump(6);
      expect(c.read(currentRoleProvider), WorkspaceRole.viewer, reason: '[$code] B thấy mình bị hạ vai khi đang mở app');
      expect(find.text(l.edEdBannerViewer), findsOneWidget, reason: '[$code] màn sửa báo chỉ xem');
      for (final e in tester.widgetList<EditableText>(find.byType(EditableText))) {
        expect(e.readOnly, isTrue, reason: '[$code] ô nhập khóa sau khi bị hạ vai');
      }
      final kept = (await T(c.read(noteDocumentsRepositoryProvider).load('n-B')))!;
      expect(kept.blocks.map((x) => x.text).join(), contains('dang go do'), reason: '[$code] chữ đang gõ còn trên máy');
      expect('${await T(store.get('workspaces/$wid/notes/n-B'))}', isNot(contains('dang go do')), reason: '[$code] máy chủ không nhận chữ của người chỉ xem');
      expect((await T(c.read(rejectedOpIdsProvider.future)))!, isNotEmpty, reason: '[$code] thay đổi bị từ chối được giữ để sao chép');
      expect(find.text(l.edEdRejectedTitle), findsOneWidget, reason: '[$code] người dùng được báo thay đổi bị từ chối');
      expect(tester.takeException(), isNull);

      // ── S2. Lan nâng B lại làm người sửa rồi chuyển quyền chủ cho B: B thành chủ ngay ở lượt đồng bộ kế tiếp.
      await a.call('setMemberRole', {'workspaceId': wid, 'targetUid': 'uid-2', 'role': 'editor'});
      await sync(c);
      await pump(4);
      expect(c.read(currentRoleProvider), WorkspaceRole.editor, reason: '[$code] được nâng vai thì sửa được lại');
      await a.call('transferOwnership', {'workspaceId': wid, 'targetUid': 'uid-2'});
      await sync(c);
      await pump(4);
      expect(c.read(currentRoleProvider), WorkspaceRole.owner, reason: '[$code] B thành chủ sở hữu khi đang mở app');
      expect((await T(store.get('workspaces/$wid')))!['ownerUid'], 'uid-2');
      expect(tester.takeException(), isNull);
      // B chuyển lại cho Lan; vai của B hạ xuống quản trị viên.
      await b.call('transferOwnership', {'workspaceId': wid, 'targetUid': 'uid-1'});
      await sync(c);
      await pump(4);
      expect(c.read(currentRoleProvider), WorkspaceRole.admin, reason: '[$code] chuyển quyền đi thì B là quản trị viên');
      await a.call('setMemberRole', {'workspaceId': wid, 'targetUid': 'uid-2', 'role': 'editor'});
      await sync(c);

      // ── S3. B đang gõ dở ở màn sửa; Lan gỡ B: B được báo, về không gian cá nhân, màn sửa không kẹt, chữ giữ lại được thành ghi chú mới.
      await tester.enterText(find.byType(EditableText).last, 'chu truoc khi bi go');
      await a.call('removeMember', {'workspaceId': wid, 'targetUid': 'uid-2'});
      var told = false;
      for (var k = 0; k < 3 && !told; k++) {
        await sync(c);
        for (var q = 0; q < 6; q++) {
          await pump(1);
          told |= lostNotice();
        }
      }
      expect(told, isTrue, reason: '[$code] B được báo đã không còn ở không gian');
      expect(c.read(currentWorkspaceIdProvider), localWorkspaceId, reason: '[$code] B về không gian cá nhân');
      expect(tester.takeException(), isNull);
      expect(find.text(l.edGoneKeep), findsOneWidget, reason: '[$code] màn sửa cho giữ chữ thành ghi chú mới');
      await tester.tap(find.text(l.edGoneKeep));
      await settle(10);
      await settle(10);
      final mine = (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes;
      expect(mine.any((n) => n.preview.contains('chu truoc khi bi go') || n.title.contains('chu truoc khi bi go')), isTrue, reason: '[$code] chữ chưa gửi thành ghi chú mới ở không gian cá nhân: ${mine.map((n) => n.title)}');
      expect(tester.takeException(), isNull);

      // ── S4. Lan mời B lại, B vào; Lan xóa không gian khi B đang mở nó: B được báo đang chờ xóa, rồi khi máy chủ dọn xong B về cá nhân có báo, không kẹt.
      final inv = await a.call('createInvite', {'workspaceId': wid, 'role': 'editor'});
      await b.call('acceptInvite', {'token': inv['token']});
      c.invalidate(workspacesProvider); // B mở bộ chuyển không gian: danh sách đọc lại
      await T(c.read(workspacesProvider.future));
      await T(c.read(workspacesProvider.notifier).switchTo(wid));
      await sync(c);
      await pump(4);
      expect(c.read(currentWorkspaceIdProvider), wid);
      c.read(routerProvider).go('/notes');
      await pump(6);
      await a.call('scheduleDeleteWorkspace', {'workspaceId': wid, 'confirmName': 'Team'});
      await sync(c);
      await pump(6);
      expect(tester.takeException(), isNull, reason: '[$code] chờ xóa không gây ngoại lệ');
      expect(c.read(currentWorkspaceIdProvider), wid, reason: '[$code] đang chờ xóa vẫn còn ở đó (còn hoàn tác được)');
      await cloud.purge(wid);
      var told2 = false;
      for (var k = 0; k < 3 && !told2; k++) {
        await sync(c);
        for (var q = 0; q < 6; q++) {
          await pump(1);
          told2 |= lostNotice();
        }
      }
      expect(told2, isTrue, reason: '[$code] không gian bị xóa hẳn: B được báo');
      expect(c.read(currentWorkspaceIdProvider), localWorkspaceId, reason: '[$code] về không gian cá nhân');
      expect(tester.takeException(), isNull);
      expect(loc(c), '/notes');
      await close();
    });
  }
}

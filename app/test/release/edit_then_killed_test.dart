import 'dart:async';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/db/outbox_op.dart' show OutboxStatus;
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/core/utils/note_table.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/app_localizations_en.dart';
import 'package:best_note/l10n/app_localizations_ja.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q387: sửa ghi chú cũ rồi vuốt tắt app ở vài mốc (ngay sau khi gõ, đang lưu); mở lại phải còn đủ thay đổi. Nền: Q375, đi liền bản phát hành qua nhiều lần mở app, DB là tệp SQLite thật trên đĩa (không phải bộ nhớ),
/// prefs giữ qua các lần mở. Sau mỗi bước: dữ liệu còn đủ, không dữ liệu mẫu, không chữ "giả lập", không ngoại lệ chưa bắt,
/// không màn nào quay mãi. Bổ sung cho `release_boot_smoke_test.dart` (một lần mở, DB bộ nhớ) chứ không lặp lại.
void main() {
  setUpAll(loadTestFonts);
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('first_week'));
  tearDown(() => tmp.deleteSync(recursive: true));

  for (final spec in <(String, LanguageChoice, AppLocalizations)>[
    ('vi', LanguageChoice.vi, AppLocalizationsVi()),
    ('en', LanguageChoice.en, AppLocalizationsEn()),
    ('ja', LanguageChoice.ja, AppLocalizationsJa()),
  ]) {
    final (code, choice, l) = spec;
    testWidgets('sửa ghi chú cũ rồi tắt app ngay, $code', (tester) async {
      SharedPreferences.setMockInitialValues({'pref.language': choice.name});
      final prefs = await SharedPreferences.getInstance();
      final notif = FakeNotificationsGateway();
      final share = FakeFileShareGateway();

      List<Override> overrides() => [
            releaseModeProvider.overrideWithValue(true),
            useLocalDataProvider.overrideWithValue(true),
            dbOnDiskProvider.overrideWithValue(true),
            // DB thật trên đĩa (cùng tệp qua các lần mở); chỉ thay chỗ lấy thư mục vì plugin đường dẫn không chạy trong test.
            appDatabaseOpenerProvider.overrideWithValue((uid) => NativeDatabase(File(p.join(tmp.path, 'db_$uid.sqlite')))),
            sharedPreferencesProvider.overrideWithValue(prefs),
            bootRoleOverride(debug: false),
            notificationsGatewayProvider.overrideWithValue(notif),
            fileShareGatewayProvider.overrideWithValue(share),
            exportTempDirProvider.overrideWithValue(() async => Directory(p.join(tmp.path, 'export'))..createSync()),
          ];

      Future<void> settle([int n = 6]) async {
        for (var i = 0; i < n; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      Future<ProviderContainer> open() async {
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(ProviderScope(key: UniqueKey(), overrides: overrides(), child: const BestNoteApp()));
        await settle();
        return ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
      }

      /// Tắt app: gỡ cây widget (đóng DB), như người dùng vuốt tắt.
      Future<void> close() async {
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      }

      Future<R?> T<R>(Future<R> f) async {
        // Chạy việc thật ngoài đồng hồ giả nhưng vẫn bơm khung: truy vấn theo dõi của Drift hẹn giờ trong vùng giả.
        var done = false;
        R? value;
        Object? error;
        unawaited(f.then<void>((v) => value = v, onError: (Object e) => error = e).whenComplete(() => done = true));
        for (var i = 0; !done && i < 600; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (error != null) throw error!;
        expect(done, isTrue, reason: 'một việc ghi/đọc DB không xong sau 6 giây');
        return value;
      }
      String loc(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

      /// Kiểm sau mỗi bước: ngoại lệ chưa bắt, chữ giả lập/chưa khả dụng, màn quay mãi.
      void clean(String step) {
        final e = tester.takeException();
        expect(e, isNull, reason: '[$code] $step: ngoại lệ chưa bắt');
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final s = (t.data ?? '').toLowerCase();
          for (final bad in ['giả lập', 'simulated', 'シミュレーション', 'lorem', l.commentsUnknownAuthor.toLowerCase(), l.errFeatureUnavailable.toLowerCase()]) {
            expect(s.contains(bad), isFalse, reason: '[$code] $step: có chữ "$s"');
          }
        }
        expect(find.byWidgetPredicate((w) => w is CircularProgressIndicator && w.value == null), findsNothing, reason: '[$code] $step: còn quay mãi');
      }

      // ── Lần mở 1: cài mới → giới thiệu → dùng thử → không gian cá nhân.
      var c = await open();
      expect(loc(c), '/welcome');
      clean('chào mừng');
      await tester.tap(find.text(l.authIntroStart));
      await settle();
      expect(loc(c), '/login');
      clean('đăng nhập');
      await tester.tap(find.byKey(const Key('login-local')));
      await settle();
      expect(loc(c), '/consent');
      await tester.tap(find.text(l.authConsentDecline));
      await settle(8);
      expect(loc(c), '/intro');
      clean('giới thiệu');
      await tester.tap(find.text(l.authIntroSkip));
      await settle();
      expect(loc(c), '/choose');
      await tester.tap(find.text(l.authChooseCreate));
      await settle();
      await tester.enterText(find.byType(TextField), 'Home');
      await settle(2);
      await tester.tap(find.text(l.wsfCreateTitle).last);
      await settle(10);
      clean('tạo không gian');
      await tester.tap(find.text(l.wsfOpenNotes));
      await settle();
      expect(loc(c), '/notes');

      // ── Một ghi chú cũ: đoạn chữ, việc, bảng; thư mục A, thẻ; rồi tắt mở lại để nó là ghi chú "cũ" trên đĩa.
      final fa = (await T(c.read(foldersRepositoryProvider).create('A', 1)))!;
      final fb = (await T(c.read(foldersRepositoryProvider).create('B', 2)))!;
      final tg = (await T(c.read(tagsRepositoryProvider).create('Plan', 3)))!;
      await T(c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'n1', title: 'Old', folderId: fa.id, blocks: [
        const DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'goc'),
        const DocBlock(id: 't', kind: DocBlockKind.task, text: 'viec'),
        DocBlock(id: 'tb', kind: DocBlockKind.table, cells: newTable()),
      ])));
      await close();

      /// Mở app, vào màn sửa ghi chú cũ.
      Future<ProviderContainer> editor() async {
        final cc = await open();
        cc.read(routerProvider).go('/notes/edit/n1');
        await settle(8);
        return cc;
      }

      /// Mở lại sau khi tắt: đọc ghi chú trên đĩa rồi tắt tiếp. Còn đúng một ghi chú (không nhân đôi), không ngoại lệ.
      Future<NoteDocument> onDisk(String step) async {
        final cc = await open();
        final all = (await T(cc.read(notesRepositoryProvider).loadNotes()))!.notes;
        expect(all.map((x) => x.id), ['n1'], reason: '[$code] $step: không nhân đôi, không mất ghi chú');
        final d = (await T(cc.read(noteDocumentsRepositoryProvider).load('n1')))!;
        expect((await T(cc.read(appDatabaseProvider).outbox.byStatus(OutboxStatus.rejected)))!, isEmpty, reason: '[$code] $step: thay đổi bị từ chối');
        expect(tester.takeException(), isNull, reason: '[$code] $step: ngoại lệ khi mở lại');
        await close();
        return d;
      }

      String txt(NoteDocument d, String id) => d.blocks.firstWhere((b) => b.id == id).text;

      /// Xuống nền theo từng bước như hệ điều hành rồi (tùy mốc) tắt ngay.
      Future<void> toBackground() async {
        for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
      }

      // Thư mục và thẻ (đổi từ danh sách, không qua màn sửa) rồi tắt ngay: ghi xong là còn.
      for (final (i, stage) in ['danh-sách-1', 'danh-sách-2'].indexed) {
        final cc = await open();
        await T(cc.read(noteActionsRepositoryProvider).moveToFolder('n1', i.isEven ? fb.id : fa.id));
        await T(cc.read(noteActionsRepositoryProvider).setTags('n1', i.isEven ? [tg.id] : []));
        await close();
        final cc2 = await open();
        final note = (await T(cc2.read(notesRepositoryProvider).loadNotes()))!.notes.single;
        expect(note.tagIds, i.isEven ? [tg.id] : isEmpty, reason: '[$code] $stage: thẻ');
        expect((await T(cc2.read(noteDocumentsRepositoryProvider).load('n1')))!.folderId, i.isEven ? fb.id : fa.id, reason: '[$code] $stage: thư mục');
        await close();
      }

      final ed = EditorArgs(noteId: 'n1');
      var round = 0;
      for (final stage in ['ngay-sau-khi-gõ', 'một-khung-sau', 'đang-lưu', 'hẹn-giờ-vừa-chạy', 'sau-khi-lưu']) {
        round++;
        final cc = await editor();
        await T(cc.read(editorProvider(ed).future));
        await settle(6);
        final n = cc.read(editorProvider(ed).notifier);
        n.setText('p', 'moi-$round');
        n.toggleDone('t');
        n.tableSetCell('tb', 1, 1, 'o-$round');
        switch (stage) {
          case 'ngay-sau-khi-gõ':
            await toBackground();
          case 'một-khung-sau':
            await toBackground();
            await tester.pump();
          case 'đang-lưu':
            await toBackground();
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
          case 'hẹn-giờ-vừa-chạy':
            await tester.pump(autosaveDelay + const Duration(milliseconds: 50)); // tự lưu vừa bắt đầu, chưa kịp xong
          case _:
            await toBackground();
            await settle(6);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        expect(tester.takeException(), isNull, reason: '[$code] $stage: ngoại lệ lúc tắt app');
        for (final st in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(st); // app mới mở lại là app đang chạy
        }
        final d = await onDisk(stage);
        expect(txt(d, 'p'), 'moi-$round', reason: '[$code] $stage: chữ đã gõ');
        expect(d.blocks.firstWhere((b) => b.id == 't').done, round.isOdd, reason: '[$code] $stage: tick việc');
        expect(d.blocks.firstWhere((b) => b.id == 'tb').cells[1][1], 'o-$round', reason: '[$code] $stage: ô bảng');
      }
    });
  }
}

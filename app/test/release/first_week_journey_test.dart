import 'dart:async';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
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
import 'package:best_note/data/providers/trash_providers.dart';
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

/// Q375: MỘT người dùng mới đi liền bản phát hành qua nhiều lần mở app, DB là tệp SQLite thật trên đĩa (không phải bộ nhớ),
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
    testWidgets('tuần đầu của người dùng mới ở release, $code', (tester) async {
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

      // Người mới: không có dữ liệu mẫu nào.
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes, isEmpty, reason: 'ghi chú mẫu');
      expect(await T(c.read(foldersRepositoryProvider).load()), isEmpty, reason: 'thư mục mẫu');
      expect(await T(c.read(tagsRepositoryProvider).load()), isEmpty, reason: 'thẻ mẫu');
      expect(await T(c.read(trashRepositoryProvider).load()), isEmpty, reason: 'thùng rác mẫu');

      // ── Tạo ghi chú, thư mục, thẻ, việc, sự kiện.
      final folder = (await T(c.read(foldersRepositoryProvider).create('Work', 1)))!;
      final tag = (await T(c.read(tagsRepositoryProvider).create('Plan', 2)))!;
      final doc = (await T(c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'n-week', title: 'Weekly plan', folderId: folder.id, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'banana-split')]))))!;
      await T(c.read(noteActionsRepositoryProvider).setTags(doc.id, [tag.id]));
      final n = DateTime.now().toUtc();
      final start = DateTime.utc(n.year, n.month, n.day + 2, 5);
      await T(c.read(calendarProvider.future));
      await T(c.read(calendarProvider.notifier).createTimed(title: 'Dentist', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh'));
      await T(c.read(tasksProvider.future));
      await T(c.read(tasksProvider.notifier).create('Buy milk', DateTime.now()));
      c.read(routerProvider).go('/notes');
      await settle(8);
      clean('sau khi tạo');

      // ── Tắt mở lại: dữ liệu còn nguyên từ tệp trên đĩa, vẫn ở trong app (không bắt đăng nhập lại).
      await close();
      expect(File(p.join(tmp.path, 'db_local.sqlite')).existsSync() || tmp.listSync().any((f) => f.path.endsWith('.sqlite')), isTrue, reason: 'DB phải nằm trên đĩa');
      c = await open();
      expect(loc(c), '/notes', reason: 'mở lại phải vào thẳng danh sách');
      clean('mở lại lần 1');
      final notes1 = (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes;
      expect(notes1.map((x) => x.title), ['Weekly plan']);
      expect(notes1.single.tagIds, [tag.id]);
      expect((await T(c.read(foldersRepositoryProvider).load()))!.map((f) => f.name), ['Work']);
      expect((await T(c.read(tagsRepositoryProvider).load()))!.map((t) => t.name), ['Plan']);
      expect(find.text('Weekly plan'), findsWidgets);

      // ── Tìm, xóa, khôi phục.
      c.read(routerProvider).go('/notes/search');
      await settle(4);
      await tester.enterText(find.byType(TextField).first, 'banana');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(8);
      expect(find.text('Weekly plan'), findsWidgets, reason: 'tìm theo nội dung');
      clean('tìm kiếm');
      await T(c.read(noteActionsRepositoryProvider).trash(doc.id));
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes, isEmpty);
      expect((await T(c.read(trashRepositoryProvider).load()))!.map((t) => t.id), [doc.id]);
      c.read(routerProvider).go('/notes/trash');
      await settle(8);
      expect(find.text('Weekly plan'), findsWidgets);
      clean('thùng rác');
      await T(c.read(trashRepositoryProvider).restore(doc.id));
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((x) => x.id), [doc.id]);

      // ── Xuất: bản xuất của cả không gian có đủ dữ liệu.
      final out = (await T(exportWorkspace(c.read(appDatabaseProvider), workspaceName: 'Home', now: DateTime.now())))!;
      expect(out.notes.map((x) => x.doc.title), ['Weekly plan']);
      expect(out.folders.map((f) => f.name), ['Work']);
      expect(out.tags.map((t) => t.name), ['Plan']);
      expect(out.events.map((e) => e.title), ['Dentist']);
      expect(out.tasks.map((t) => t.title), ['Buy milk']);
      c.read(routerProvider).go('/notes/edit/${doc.id}/export');
      await settle(8);
      clean('xuất');

      // ── Đổi ngôn ngữ và giao diện, rồi tắt mở lại.
      final other = choice == LanguageChoice.en ? LanguageChoice.ja : LanguageChoice.en;
      c.read(languageChoiceProvider.notifier).set(other);
      c.read(themeModeProvider.notifier).set(ThemeMode.dark);
      c.read(routerProvider).go('/settings');
      await settle(8);
      clean('cài đặt sau khi đổi ngôn ngữ');
      await close();
      c = await open();
      expect(c.read(languageChoiceProvider), other, reason: 'ngôn ngữ phải giữ sau khi mở lại');
      expect(c.read(themeModeProvider), ThemeMode.dark, reason: 'giao diện phải giữ sau khi mở lại');
      expect(loc(c), isNot(anyOf('/welcome', '/login', '/consent', '/intro', '/choose')), reason: 'không bị đưa về màn đầu');
      clean('mở lại lần 2');
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((x) => x.title), ['Weekly plan']);
      expect((await T(c.read(trashRepositoryProvider).load())), isEmpty);
      await close();
    });
  }
}

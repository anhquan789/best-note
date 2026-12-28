import 'dart:async';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/core/utils/calendar_dates.dart' show dateKey;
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

import '../support/test_fonts.dart';

/// Q378: như `first_week_journey_test.dart` nhưng chỉ BẤM và GÕ; repository chỉ để đọc kết quả.
/// (Q375) MỘT người dùng mới đi liền bản phát hành qua nhiều lần mở app, DB là tệp SQLite thật trên đĩa (không phải bộ nhớ),
/// prefs giữ qua các lần mở. Sau mỗi bước: dữ liệu còn đủ, không dữ liệu mẫu, không chữ "giả lập", không ngoại lệ chưa bắt,
/// không màn nào quay mãi. Bổ sung cho `release_boot_smoke_test.dart` (một lần mở, DB bộ nhớ) chứ không lặp lại.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // mỗi lần "mở app" dựng lại lớp DB trên cùng một tệp, sau khi lần trước đã đóng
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
    testWidgets('tuần đầu bằng cảm ứng ở release, $code', (tester) async {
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
        for (final st in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(st); // quay lại từ nền: trạng thái đi qua từng bậc
        }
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

      // ── Lần mở 1: cài mới → dùng thử → không gian cá nhân (chỉ bấm).
      var c = await open();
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
      clean('vào danh sách');

      // ── Ghi chú: nút tạo → Trống → gõ tiêu đề và nội dung → TẮT NGAY khi vừa gõ xong.
      await tester.tap(find.text(l.setupOfferLater)); // bảng hỏi "Tùy chỉnh nhanh" hiện một lần sau khi vào app
      await settle(3);
      await tester.tap(find.text(l.notesCreate)); // danh sách trống: nút nằm giữa màn, chưa có nút nổi
      await settle();
      await tester.tap(find.text(l.newNoteBlank));
      await settle(8);
      expect(loc(c), '/notes/editor');
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'Weekly plan');
      await tester.pump();
      await tester.enterText(fields.at(1), 'banana-split');
      await tester.pump(); // KHÔNG chờ hẹn giờ tự lưu: người dùng vuốt tắt app ngay
      for (final st in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(st); // xuống nền theo từng bậc như hệ điều hành
      }
      // Còn dưới thời gian hẹn tự lưu (600 ms): chỉ việc ghi lúc xuống nền mới giải thích được dữ liệu trong DB.
      final early = (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes;
      expect(early.map((x) => x.title), ['Weekly plan'], reason: 'xuống nền phải ghi ngay, không chờ hẹn giờ tự lưu');
      await close();
      c = await open();
      var notes = (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes;
      expect(notes.map((x) => x.title), ['Weekly plan'], reason: 'tiêu đề vừa gõ phải còn sau khi tắt ngay');
      final doc = (await T(c.read(noteDocumentsRepositoryProvider).load(notes.single.id)))!;
      expect(doc.blocks.map((b) => b.text).join(' '), contains('banana-split'), reason: 'nội dung vừa gõ phải còn');
      clean('mở lại sau khi gõ');
      expect(loc(c), '/notes', reason: 'mở lại phải vào thẳng danh sách');
      expect(find.text('Weekly plan'), findsWidgets);

      // ── Thư mục: màn Thư mục → nút tạo đầu tiên → gõ tên → Lưu.
      c.read(routerProvider).go('/notes/folders');
      await settle(6);
      await tester.tap(find.text(l.foldersCreateFirst));
      await settle(4);
      await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'Work');
      await settle(2);
      await tester.tap(find.text(l.foldersSave));
      await settle(8);
      expect((await T(c.read(foldersRepositoryProvider).load()))!.map((x) => x.name), ['Work'], reason: 'thư mục tạo bằng bảng nhập');
      expect(find.text('Work'), findsWidgets);
      clean('tạo thư mục');

      // ── Thẻ: màn Thẻ → gõ vào ô tìm → nút "Tạo thẻ".
      c.read(routerProvider).go('/notes/tags');
      await settle(6);
      await tester.enterText(find.byType(TextField).first, 'plan');
      await settle(3);
      await tester.tap(find.text(l.tagsCreateTag('plan')));
      await settle(8);
      expect((await T(c.read(tagsRepositoryProvider).load()))!.map((x) => x.name), ['plan'], reason: 'thẻ tạo bằng nút');
      clean('tạo thẻ');

      // ── Sự kiện: Lịch → nút tạo → gõ → Lưu.
      c.read(routerProvider).go('/calendar');
      await settle(8);
      await tester.tap(find.bySemanticsLabel(l.calCreateEvent));
      await settle(4);
      await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'Dentist');
      await settle(2);
      await tester.tap(find.text(l.calQuickSave));
      await settle(8);
      expect((await T(c.read(calendarProvider.future)))!.events.map((e) => e.title), ['Dentist'], reason: 'sự kiện tạo bằng bảng nhập');
      clean('tạo sự kiện');

      // ── Việc: trang ngày → nút thêm → "Việc mới" → gõ → Thêm.
      c.read(routerProvider).go('/calendar/date/${dateKey(DateTime.now())}');
      await settle(8);
      await tester.pump(const Duration(seconds: 6)); // thông báo "đã tạo sự kiện" tự tắt
      await tester.tap(find.bySemanticsLabel(l.dayAddToDay));
      await settle(4);
      await tester.tap(find.text(l.dayNewTask));
      await settle(4);
      await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'Buy milk');
      await settle(2);
      await tester.tap(find.text(l.dayAdd));
      await settle(8);
      final now = DateTime.now();
      final tasks = (await T(c.read(tasksRepositoryProvider).load(today: now, from: DateTime(now.year, now.month, now.day - 1), to: DateTime(now.year, now.month, now.day + 1))))!;
      expect(tasks.tasks.map((x) => x.title), ['Buy milk'], reason: 'việc tạo bằng bảng nhập');
      clean('tạo việc');

      // ── Tắt mở lại: mọi thứ vừa tạo còn nguyên.
      await close();
      c = await open();
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((x) => x.title), ['Weekly plan']);
      expect((await T(c.read(foldersRepositoryProvider).load()))!.map((x) => x.name), ['Work']);
      expect((await T(c.read(tagsRepositoryProvider).load()))!.map((x) => x.name), ['plan']);
      clean('mở lại lần 2');

      // ── Xóa rồi khôi phục bằng nút: giữ lâu → Xóa → thùng rác → Khôi phục.
      c.read(routerProvider).go('/notes');
      await settle(8);
      await tester.longPress(find.text('Weekly plan').first);
      await settle(4);
      await tester.tap(find.byKey(const Key('act-del')));
      await settle(8);
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes, isEmpty, reason: 'xóa bằng nút');
      c.read(routerProvider).go('/notes/trash');
      await settle(8);
      expect(find.text('Weekly plan'), findsWidgets);
      await tester.tap(find.text(l.trashRestore).first);
      await settle(8);
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((x) => x.title), ['Weekly plan'], reason: 'khôi phục bằng nút');
      clean('xóa và khôi phục');

      // ── Đổi ngôn ngữ và giao diện bằng nút, rồi tắt mở lại.
      final (otherChoice, otherName) = choice == LanguageChoice.en ? (LanguageChoice.ja, '日本語') : (LanguageChoice.en, 'English');
      c.read(routerProvider).go('/settings/language');
      await settle(6);
      await tester.tap(find.text(otherName).first);
      await settle(6);
      expect(c.read(languageChoiceProvider), otherChoice, reason: 'đổi ngôn ngữ bằng nút');
      final l2 = otherChoice == LanguageChoice.en ? AppLocalizationsEn() : AppLocalizationsJa();
      c.read(routerProvider).go('/settings/appearance');
      await settle(6);
      await tester.tap(find.text(l2.settingsThemeDark).first);
      await settle(6);
      expect(c.read(themeModeProvider), ThemeMode.dark, reason: 'đổi giao diện bằng nút');
      clean('đổi ngôn ngữ, giao diện');
      await close();
      c = await open();
      expect(c.read(languageChoiceProvider), otherChoice);
      expect(c.read(themeModeProvider), ThemeMode.dark);
      expect(loc(c), isNot(anyOf('/welcome', '/login', '/consent', '/intro', '/choose')));
      clean('mở lại lần 3');
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.map((x) => x.title), ['Weekly plan']);
      await close();
    });
  }
}

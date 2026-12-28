import 'dart:async';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/widgets/app_widgets.dart' show PillButton;
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/models/note_document.dart';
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
import 'package:drift/drift.dart' hide Column, isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q392: máy chậm thì người dùng bấm hai lần; nền Q375, đi liền bản phát hành qua nhiều lần mở app, DB là tệp SQLite thật trên đĩa (không phải bộ nhớ),
/// prefs giữ qua các lần mở. Sau mỗi bước: dữ liệu còn đủ, không dữ liệu mẫu, không chữ "giả lập", không ngoại lệ chưa bắt,
/// không màn nào quay mãi. Bổ sung cho `release_boot_smoke_test.dart` (một lần mở, DB bộ nhớ) chứ không lặp lại.
/// Kho trả lời chậm: mọi lệnh ghi chờ thêm một lúc (hẹn giờ thật; bài bơm khung để chúng chạy).
class _Slow extends QueryInterceptor {
  Future<void> _wait() => Future<void>.delayed(const Duration(milliseconds: 120));
  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) async {
    await _wait();
    return e.runInsert(s, a);
  }

  @override
  Future<int> runUpdate(QueryExecutor e, String s, List<Object?> a) async {
    await _wait();
    return e.runUpdate(s, a);
  }

  @override
  Future<int> runDelete(QueryExecutor e, String s, List<Object?> a) async {
    await _wait();
    return e.runDelete(s, a);
  }

  @override
  Future<void> runCustom(QueryExecutor e, String s, List<Object?> a) async {
    await _wait();
    return e.runCustom(s, a);
  }

  @override
  Future<void> runBatched(QueryExecutor e, BatchedStatements s) async {
    await _wait();
    return e.runBatched(s);
  }
}

void main() {
  final slow = _Slow();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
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
    testWidgets('bấm hai lần khi kho chậm, $code', (tester) async {
      SharedPreferences.setMockInitialValues({'pref.language': choice.name});
      final prefs = await SharedPreferences.getInstance();
      final notif = FakeNotificationsGateway();
      final share = FakeFileShareGateway();

      List<Override> overrides() => [
            releaseModeProvider.overrideWithValue(true),
            useLocalDataProvider.overrideWithValue(true),
            dbOnDiskProvider.overrideWithValue(true),
            // DB thật trên đĩa (cùng tệp qua các lần mở); chỉ thay chỗ lấy thư mục vì plugin đường dẫn không chạy trong test.
            appDatabaseOpenerProvider.overrideWithValue((uid) => NativeDatabase(File(p.join(tmp.path, 'db_$uid.sqlite'))).interceptWith(slow)),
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

      if (find.byKey(const Key('setup-offer-later')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('setup-offer-later')));
        await settle(6);
      }
      final router = c.read(routerProvider);

      /// Bấm hai lần liền (cách nhau một khung), khi kho còn đang xử lý lần đầu; rồi chờ xong.
      Future<void> twice(Finder f) async {
        final at = tester.getCenter(f.first); // lần hai bấm đúng chỗ đó, dù nút đã biến mất (người dùng không thấy kịp)
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.tapAt(at);
        await settle(12);
      }

      // ── S1. Tạo thư mục: bấm "Lưu" hai lần → một thư mục.
      router.go('/notes/folders');
      await settle(8);
      await tester.tap(find.bySemanticsLabel(l.foldersCreateLabel).first);
      await settle(6);
      await tester.enterText(find.byType(TextField).last, 'Dup');
      await settle(2);
      await twice(find.text(l.foldersSave));
      expect((await T(c.read(foldersRepositoryProvider).load()))!.map((f) => f.name), ['Dup'], reason: '[$code] hai lần bấm Lưu: một thư mục');
      expect(tester.takeException(), isNull);

      // ── S2. Tạo thẻ: bấm "Tạo thẻ" hai lần → một thẻ.
      router.go('/notes/tags');
      await settle(8);
      await tester.enterText(find.byType(TextField).first, 'Plan');
      await settle(3);
      await twice(find.byWidgetPredicate((w) => w is PillButton && w.label.toLowerCase().contains('plan')));
      expect((await T(c.read(tagsRepositoryProvider).load()))!.map((t) => t.name), ['plan'], reason: '[$code] hai lần bấm Tạo thẻ: một thẻ');
      expect(tester.takeException(), isNull);

      String where() => router.routerDelegate.currentConfiguration.last.matchedLocation;
      Future<void> backOnce() async {
        await tester.binding.handlePopRoute(); // lùi đúng một lần (nút quay lại của hệ điều hành)
        await settle(8);
      }

      // ── S3. Tạo ghi chú: bấm hai lần "Tạo ghi chú" rồi "Ghi chú trống": mỗi bước mở MỘT màn (lùi một lần là về màn trước,
      // không phải màn trùng); gõ, bấm "Quay lại" hai lần: không văng ra ngoài danh sách; một ghi chú.
      router.go('/notes');
      await settle(8);
      await twice(find.bySemanticsLabel(l.notesCreate));
      expect(where(), '/notes/new', reason: '[$code] hai lần bấm Tạo ghi chú: một màn tạo');
      await backOnce();
      expect(where(), '/notes', reason: '[$code] lùi một lần phải về danh sách, không phải màn tạo thứ hai');
      await twice(find.bySemanticsLabel(l.notesCreate));
      await twice(find.text(l.newNoteBlank));
      expect(where(), startsWith('/notes/edit'), reason: '[$code] hai lần bấm Ghi chú trống: mở trình soạn');
      await tester.enterText(find.byType(EditableText).last, 'dup-note');
      await settle(10);
      await twice(find.bySemanticsLabel(l.edPageBackToList));
      expect(where(), startsWith('/notes'), reason: '[$code] hai lần bấm Quay lại không văng ra khỏi vùng Ghi chú (đang ở ${where()})');
      expect(where(), isNot(startsWith('/notes/edit')), reason: '[$code] đã rời trình soạn');
      final all = (await T(c.read(notesRepositoryProvider).loadNotes()))!.notes;
      expect(all.where((n) => n.preview.contains('dup-note') || n.title.contains('dup-note')).length, 1, reason: '[$code] đúng một ghi chú: ${all.map((n) => n.title)}');
      expect(tester.takeException(), isNull);

      // ── S4. Thùng rác: bấm "Khôi phục" hai lần → khôi phục một lần; "Xóa vĩnh viễn" hai lần → một hộp xác nhận; xác nhận hai lần → xóa một lần.
      final doc = (await T(c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'n-trash', title: 'Trash me', blocks: [const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'x')]))))!;
      await T(c.read(noteActionsRepositoryProvider).trash(doc.id));
      router.go('/notes/trash');
      await settle(8);
      await twice(find.widgetWithText(PillButton, l.trashRestore));
      expect((await T(c.read(trashRepositoryProvider).load()))!, isEmpty, reason: '[$code] khôi phục hai lần: hết ở thùng rác');
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.where((n) => n.id == 'n-trash').length, 1, reason: '[$code] đúng một bản ghi khôi phục');
      expect(tester.takeException(), isNull);
      await T(c.read(noteActionsRepositoryProvider).trash(doc.id));
      router.go('/notes');
      await settle(4);
      router.go('/notes/trash');
      await settle(8);
      await tester.tap(find.widgetWithText(PillButton, l.trashPurge).first); // (hai lần bấm nút mở hộp: lần hai rơi vào nền mờ và đóng hộp, đúng ý người dùng)
      await settle(6);
      expect(find.widgetWithText(PillButton, l.trashPurge).evaluate().length, 2, reason: '[$code] hộp xác nhận mở (nút ở danh sách + nút ở hộp)');
      await twice(find.widgetWithText(PillButton, l.trashPurge).last);
      expect((await T(c.read(trashRepositoryProvider).load()))!, isEmpty, reason: '[$code] đã xóa vĩnh viễn');
      expect((await T(c.read(notesRepositoryProvider).loadNotes()))!.notes.where((n) => n.id == 'n-trash'), isEmpty);
      expect(tester.takeException(), isNull);

      // ── S5. Xuất: bấm "Tạo tệp xuất" hai lần → một lần xuất; "Chia sẻ" hai lần → chia sẻ một lần.
      router.go('/settings/export');
      await settle(8);
      await twice(find.byKey(const Key('export-create')));
      await settle(20);
      await twice(find.byKey(const Key('export-share')));
      expect(share.shares.length, 1, reason: '[$code] hai lần bấm Chia sẻ: chia sẻ một lần');
      expect(tester.takeException(), isNull);

      // ── S6. Sự kiện: bấm "Lưu" hai lần → một sự kiện.
      router.go('/calendar/new');
      await settle(10);
      await tester.enterText(find.byType(TextField).first, 'Dup event');
      await settle(3);
      await twice(find.text(l.calQuickSave));
      await settle(12);
      final evs = (await T(c.read(calendarProvider.future)))!;
      expect(evs.events.where((e) => e.title == 'Dup event').length, 1, reason: '[$code] hai lần bấm Lưu sự kiện: một sự kiện');
      expect(tester.takeException(), isNull);
    });
  }
}

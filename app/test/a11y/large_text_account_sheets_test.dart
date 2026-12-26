import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/core/widgets/member_widgets.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/core/widgets/discard_dialog.dart';
import 'package:best_note/core/widgets/link_preview.dart';
import 'package:best_note/core/widgets/local_migration_offer.dart';
import 'package:best_note/core/widgets/logout_sheet.dart';
import 'package:best_note/core/widgets/need_network_sheet.dart';
import 'package:best_note/core/widgets/role_sheet.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/features/settings/app_lock_page.dart';
import 'package:best_note/features/settings/import_page.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:best_note/data/fake/fake_file_picker.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/gcal_providers.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/privacy_center_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart' show SyncScheduler, SyncTimer;
import 'package:best_note/features/attachments/note_images_page.dart';
import 'package:best_note/features/gcal/gcal_disconnect_page.dart';
import 'package:best_note/features/gcal/gcal_overlay_page.dart';
import 'package:best_note/features/notifications/notifications_page.dart';
import 'package:best_note/features/privacy/privacy_crash_page.dart';
import 'package:best_note/features/settings/devices_page.dart';
import 'package:best_note/features/settings/layout_page.dart';
import 'package:best_note/features/settings/local_data_page.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:best_note/features/workspace_admin/ws_delete_page.dart';
import 'package:best_note/features/workspace_admin/ws_member_detail_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q307: các bảng và hộp thoại tài khoản, không gian, thành viên, đồng bộ, dữ liệu trên máy ở 320 px, chữ 200%, tiếng Việt và Nhật:
/// không tràn và không chữ nào bị cắt (nút, câu cảnh báo xóa).
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _NoTimer implements SyncTimer {
  @override
  void cancel() {}
}

class _NoTimers implements SyncScheduler {
  @override
  SyncTimer schedule(Duration delay, void Function() callback) => _NoTimer();
}

/// Bộ chuyển dữ liệu giả: chỉ đủ cho hộp hỏi và trang "Dữ liệu trên máy này".
class _Migrator implements LocalDataMigrator {
  _Migrator({this.fail = false, this.pause = false});
  final bool fail, pause;

  @override
  Future<LocalMigrationReport> run({LocalMigrationHook? onProgress}) async {
    if (fail) throw StateError('đứt mạng');
    return LocalMigrationReport()
      ..notes = 1234
      ..tasks = 567
      ..events = 89
      ..paused = pause
      ..lockedNoteIds.add('n1');
  }

  @override
  Future<LocalDataStatus> status() async => const LocalDataStatus(preview: LocalMigrationPreview(1234, 567, 89), state: null, canUndo: true, undoDaysLeft: 7);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

final _now = DateTime(2026, 12, 26, 9);
const _preview = LocalMigrationPreview(1234, 567, 89);
const _member = Member(id: 'u2', name: 'Nguyễn Hoàng Phương Linh', initial: 'L', colorIndex: 1, email: 'phuonglinh@example.com', role: WorkspaceRole.editor);

typedef _Open = Future<void> Function(WidgetTester tester, BuildContext context, WidgetRef ref, AppLocalizations l);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    // Danh sách dựng lười: cuộn tới khi mục xuất hiện.
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pump();
    }
    expect(finder, findsWidgets);
    await tester.ensureVisible(finder.first);
    await settle(tester);
    await tester.tap(finder.first);
    await settle(tester);
  }

  Future<void> tapKey(WidgetTester tester, String key) => tapOn(tester, find.byKey(Key(key)));
  Finder keyStarting(String prefix) => find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(prefix));

  /// Mọi đoạn chữ trong [root] hiện đủ (không quá số dòng, không bị ép thấp hơn chữ), trừ tên do người dùng đặt trong [userText].
  List<String> cutTexts(WidgetTester tester, Finder root, List<String> userText) {
    final cut = <String>[];
    void visit(RenderObject o) {
      if (o is RenderParagraph) {
        final text = o.text.toPlainText();
        final short = o.size.height + .5 < o.getMaxIntrinsicHeight(o.size.width);
        if ((o.didExceedMaxLines || short) && !userText.any(text.contains)) cut.add(text);
      }
      o.visitChildren(visit);
    }

    visit(tester.renderObject(root));
    return cut;
  }

  Future<void> run(WidgetTester tester, String lang, {Widget? page, required _Open open, List<Override> overrides = const [], List<String> userText = const [], Future<void> Function(AppDatabase db)? seed, bool wholePage = false}) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    if (seed != null) await tester.runAsync(() => seed(db));
    late BuildContext context;
    late WidgetRef ref;
    final home = Consumer(builder: (c, r, _) {
      context = c;
      ref = r;
      return page ?? const SizedBox.expand();
    });
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: home))]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        baseDatabaseProvider.overrideWithValue(db),
        currentRoleProvider.overrideWith(_Owner.new),
        clockProvider.overrideWithValue(() => _now),
        localeProvider.overrideWithValue(Locale(lang)),
        syncSchedulerProvider.overrideWithValue(_NoTimers()),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await settle(tester);
    expect((MediaQuery.sizeOf(context).width, MediaQuery.textScalerOf(context).scale(10)), (320, 20));
    if (!wholePage) tester.takeException(); // chỉ xét bảng/hộp thoại; màn nền có bộ kiểm riêng
    await open(tester, context, ref, lookupAppLocalizations(Locale(lang)));
    await settle(tester);
    final sheet = find.byType(BottomSheet), dialog = find.byType(Dialog);
    if (!wholePage) expect(sheet.evaluate().length + dialog.evaluate().length, greaterThan(0), reason: 'bảng hoặc hộp thoại phải mở được');
    expect(tester.takeException(), isNull);
    final overlay = wholePage ? find.byType(Scaffold).first : (sheet.evaluate().isNotEmpty ? sheet.last : dialog.last);
    expect(cutTexts(tester, overlay, userText), isEmpty, reason: 'chữ bị cắt');
    // Nút cuối cuộn tới được và bấm được.
    final buttons = find.descendant(of: overlay, matching: find.byWidgetPredicate((w) => w is PillButton || w is TextButton));
    if (buttons.evaluate().isNotEmpty) {
      await tester.ensureVisible(buttons.last);
      await settle(tester);
      expect(buttons.last.hitTestable(), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 30));
  }

  Future<void> migration(WidgetTester t, BuildContext c, _Migrator m) async {
    showLocalMigrationSheet(c, migrator: m, preview: _preview, onChanged: () {}).ignore();
    await settle(t);
  }

  Future<void> unsent(AppDatabase db) async {
    for (var i = 0; i < 4; i++) {
      await db.outbox.enqueue(OutboxOp(opId: 'op$i', entity: 'folder', entityId: 'f$i', kind: OutboxKind.create, payload: '{"name":"Hồ sơ khách hàng rất dài tên số $i","colorIndex":1}', baseRevision: -1, createdAt: DateTime.utc(2026)));
    }
  }

  void sheetCase(String name, {Widget? page, required _Open open, List<Override> Function()? overrides, List<String> userText = const [], Future<void> Function(AppDatabase db)? seed, bool wholePage = false}) {
    for (final lang in ['vi', 'ja']) {
      testWidgets('$lang: $name', (tester) async => run(tester, lang, page: page, open: open, overrides: overrides?.call() ?? const [], userText: userText, seed: seed, wholePage: wholePage));
    }
  }

  testWidgets('khung chờ của màn thành viên không tràn', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Padding(padding: EdgeInsets.all(AppTokens.s4), child: MembersSkeleton())),
    ));
    expect(tester.takeException(), isNull);
  });

  // Tài khoản.
  sheetCase('đăng xuất, sạch', open: (t, c, r, l) async => showLogoutSheet(c).ignore(), overrides: () => [syncBlockProvider.overrideWithValue(SyncBlock.none)]);
  sheetCase('đăng xuất khi còn mục chưa gửi', open: (t, c, r, l) async => showLogoutSheet(c).ignore(), overrides: () => [syncBlockProvider.overrideWithValue(SyncBlock.none)], seed: unsent, userText: ['Hồ sơ khách hàng']);

  // Không gian, thành viên.
  sheetCase('chuyển không gian', open: (t, c, r, l) async => showWorkspaceSwitcher(c).ignore(), userText: ['Studio Hoa Mai', 'Kuma 開発チーム']);
  sheetCase('đổi vai trò, hạ xuống Người xem', open: (t, c, r, l) async {
    showRoleSheet(c, member: _member, actor: WorkspaceRole.owner).ignore();
    await settle(t);
    await tapKey(t, 'role-viewer');
  });
  sheetCase('gỡ thành viên', page: const WsMemberDetailPage(memberId: 'u4'), open: (t, c, r, l) async => tapKey(t, 'remove-member'));
  sheetCase('xóa không gian: hộp xác nhận thay cho giữ nút', page: const WsDeletePage(), open: (t, c, r, l) async {
    await t.enterText(find.byKey(const Key('delete-name-field')), r.read(currentWorkspaceProvider)!.name);
    await settle(t);
    Scrollable.ensureVisible(t.element(find.byKey(const Key('delete-confirm')))).ignore();
    await settle(t);
    final handle = t.ensureSemantics();
    t.semantics.tap(find.semantics.byLabel(l.wsDangerDeleteHold));
    await settle(t);
    handle.dispose();
  });
  sheetCase('xem trước liên kết', open: (t, c, r, l) async => showLinkPreviewSheet(c, host: 'note.example.com').ignore(), userText: ['note.example.com']); // thẻ xem trước cắt địa chỉ như ứng dụng chat

  // Đồng bộ, mạng, dữ liệu.
  sheetCase('cần mạng', open: (t, c, r, l) async => showNeedNetworkSheet(c, verb: l.settingsSignOut, onRetry: () {}).ignore());
  sheetCase('bỏ chữ chưa lưu', open: (t, c, r, l) async => confirmDiscard(c).ignore());
  sheetCase('đưa dữ liệu trên máy: hỏi', open: (t, c, r, l) async => migration(t, c, _Migrator()));
  sheetCase('đưa dữ liệu trên máy: lỗi', open: (t, c, r, l) async {
    await migration(t, c, _Migrator(fail: true));
    await tapKey(t, 'local-mig-do');
  });
  sheetCase('đưa dữ liệu trên máy: tạm dừng', open: (t, c, r, l) async {
    await migration(t, c, _Migrator(pause: true));
    await tapKey(t, 'local-mig-do');
  });
  sheetCase('đưa dữ liệu trên máy: xong', open: (t, c, r, l) async {
    await migration(t, c, _Migrator());
    await tapKey(t, 'local-mig-do');
  });
  sheetCase('hoàn tác việc đưa dữ liệu', page: const LocalDataPage(), overrides: () => [localMigratorProvider.overrideWith((ref) async => _Migrator())], open: (t, c, r, l) async => tapKey(t, 'local-data-undo'));

  sheetCase('bỏ thay đổi bị từ chối', page: const SyncRejectedPage(opId: 'op1'), userText: ['Biên bản'], overrides: () => [
        rejectedChangeProvider.overrideWith((ref, id) async => const RejectedChange(opId: 'op1', title: 'Biên bản', reason: 'permission-denied', lines: ['Dòng đã gõ'], canKeepAsNote: true)),
      ], open: (t, c, r, l) async => tapOn(t, find.bySemanticsLabel(l.syncDiscard)));
  // Khóa app và nhập dữ liệu không có bảng riêng: xét cả màn, gồm trạng thái báo lỗi.
  sheetCase('màn khóa app', page: const AppLockPage(), wholePage: true, open: (t, c, r, l) async {});
  sheetCase('nhập dữ liệu báo tệp hỏng', page: const ImportPage(), wholePage: true, overrides: () => [importPickerProvider.overrideWithValue(() async => throw const ImportException(ImportError.broken))], open: (t, c, r, l) async {
    await tapKey(t, 'import-pick');
    expect(find.byKey(const Key('import-error'), skipOffstage: false), findsOneWidget);
  });

  // Thiết bị, thùng rác, thông báo, quyền riêng tư, ảnh, lịch Google, bố cục.
  sheetCase('đăng xuất một máy', page: const DevicesPage(), open: (t, c, r, l) async => tapOn(t, keyStarting('device-signout-')));
  sheetCase('đăng xuất mọi máy khác', page: const DevicesPage(), open: (t, c, r, l) async => tapKey(t, 'devices-signout-all'));
  sheetCase('dọn sạch thùng rác', page: const TrashPage(), open: (t, c, r, l) async => tapOn(t, find.bySemanticsLabel(RegExp('^${RegExp.escape(l.trashEmptyAll)}'))));
  sheetCase('thông báo đã mất quyền', page: const NotificationsPage(), open: (t, c, r, l) async => tapKey(t, 'inbox-n6'));
  sheetCase('xem mẫu báo lỗi', page: const PrivacyCrashPage(), open: (t, c, r, l) async {
    r.read(crashReportsProvider.notifier).record(StateError('Lỗi mẫu khi lưu'), StackTrace.fromString('#0      NoteRepo.save (package:best_note/a.dart:4:1)'));
    await settle(t);
    await tapKey(t, 'crash-view-sample');
  });
  sheetCase('xin quyền ảnh', page: const NoteImagesPage(noteId: 'n1'), overrides: () => [filePickerProvider.overrideWithValue(FakeFilePicker(denied: true))], open: (t, c, r, l) async => tapKey(t, 'img-cam'));
  sheetCase('chi tiết sự kiện Google', page: const GcalOverlayPage(), open: (t, c, r, l) async {
    await t.runAsync(() => r.read(gcalProvider.notifier).connect());
    await settle(t);
    await tapOn(t, keyStarting('gcal-ev-'));
  });
  sheetCase('ngắt kết nối Google', page: const GcalDisconnectPage(), open: (t, c, r, l) async {
    await t.runAsync(() => r.read(gcalProvider.notifier).connect());
    await settle(t);
    await tapKey(t, 'gcal-disconnect');
  });
  sheetCase('hộp thoại thử bố cục', page: const LayoutPage(), open: (t, c, r, l) async => tapKey(t, 'layout-demo-dialog'));
}

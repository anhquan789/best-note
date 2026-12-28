import 'dart:async';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/attachments_providers.dart' show filePickerProvider;
import 'package:best_note/data/fake/fake_file_picker.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:go_router/go_router.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/app_localizations_en.dart';
import 'package:best_note/l10n/app_localizations_ja.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q389: từ màn đầu chỉ BẤM để tới từng route; nền Q375, đi liền bản phát hành qua nhiều lần mở app, DB là tệp SQLite thật trên đĩa (không phải bộ nhớ),
/// prefs giữ qua các lần mở. Sau mỗi bước: dữ liệu còn đủ, không dữ liệu mẫu, không chữ "giả lập", không ngoại lệ chưa bắt,
/// không màn nào quay mãi. Bổ sung cho `release_boot_smoke_test.dart` (một lần mở, DB bộ nhớ) chứ không lặp lại.

/// Route KHÔNG tới được bằng cách bấm, mỗi cái một lý do (đọc từ mã: cổng `entry_providers.dart`, `guards.dart`, `app_router.dart`).
/// Route nào không có trong bảng mà không tới được là lỗi (không có nút dẫn tới); route có trong bảng mà tới được thì bảng cũ, phải sửa.
const _needsSignedOut = 'Chỉ hiện khi chưa đăng nhập/đồng ý/chọn không gian (cổng ở guards.dart); người đã vào app không có nút dẫn tới';
const _noGateway = 'Tính năng cần máy chủ: cổng Entry.* ẩn ở bản chỉ trên máy (gateway null), nên không có nút';
const _labsOnly = 'Chỉ bản thử (Entry.labs: không bật ở bản phát hành)';
const _deepLink = 'Liên kết sâu hoặc mã gõ tay (app_link.dart); không có nút bấm';
const _needsData = 'Cần dữ liệu mà bộ chạy không có (ghi chú gắn sự kiện, chuỗi họp, thao tác xung đột/bị từ chối, thành viên thứ hai)';
const _viewerNoCreate = 'Người chỉ xem không có nút tạo/sửa (đúng: canEdit=false)';
const _ownerOnly = 'Chỉ chủ sở hữu (mục chỉ hiện với owner)';
const explainedUnreachable = <String, String>{
  '/welcome': _needsSignedOut, '/login': _needsSignedOut, '/consent': _needsSignedOut, '/intro': _needsSignedOut, '/choose': _needsSignedOut,
  '/session-expired': _needsSignedOut, '/workspace/create': 'Chỉ từ màn chọn không gian đầu tiên (/choose); từ app đã vào thì tạo qua bảng chuyển không gian',
  '/join/:token': _deepLink, '/i/:code': _deepLink, '/e/:code': _deepLink,
  '/settings/plan': _noGateway, '/settings/plan/upgrade': _noGateway, '/settings/plan/limit': _noGateway,
  '/notifications': _noGateway, '/settings/members/invite': _noGateway, '/settings/gcal': _noGateway, '/settings/gcal/disconnect': _noGateway,
  '/settings/devices': _noGateway,
  '/notes/edit/:id/versions': _noGateway, '/notes/edit/:id/versions/compare': _noGateway, '/notes/edit/:id/versions/scrub': _noGateway,
  '/notes/edit/:id/versions/:vid': _noGateway, '/notes/edit/:id/versions/:vid/restore': _noGateway,
  '/notes/edit/:id/comments': _noGateway, '/notes/edit/:id/comments/new': _noGateway, '/notes/edit/:id/comments/:tid': _noGateway,
  '/notes/presence/:id': _noGateway,
  '/settings/ime': _labsOnly, '/settings/merge-lab': _labsOnly, '/calendar/day-done': _labsOnly,
  '/settings/privacy/features': 'Chỉ từ thông báo "tính năng đang tắt" (feature_off_notice) khi một tính năng bị tắt',
  '/settings/workspace/transfer/confirm': _needsData, '/delete/owner': _needsData, '/delete/done': 'Sau khi xóa tài khoản xong (bài không bấm nút xóa cuối)',
  '/notes/edit/:id/series': _needsData, '/notes/edit/:id/previous': _needsData, '/notes/edit/:id/access': _needsData, '/notes/edit/:id/meeting': _needsData,
  '/calendar/meetings/series/:eventId': _needsData, '/notes/sync/conflict/:opId': _needsData, '/notes/sync/rejected/:opId': _needsData,
};
const explainedByRole = <WorkspaceRole, Map<String, String>>{
  WorkspaceRole.owner: {},
  WorkspaceRole.editor: {'/settings/workspace/delete': _ownerOnly, '/settings/workspace/transfer': _ownerOnly},
  WorkspaceRole.viewer: {
    '/settings/workspace/delete': _ownerOnly, '/settings/workspace/transfer': _ownerOnly, '/notes/new': _viewerNoCreate, '/notes/editor': _viewerNoCreate,
    '/notes/quick': _viewerNoCreate, '/notes/templates': _viewerNoCreate, '/notes/style/:id': _viewerNoCreate, '/calendar/new': _viewerNoCreate,
    '/calendar/daily/:d': _viewerNoCreate, '/calendar/event/:id/edit': _viewerNoCreate, '/settings/import': _viewerNoCreate,
  },
};

void main() {
  setUpAll(loadTestFonts);
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('first_week'));
  tearDown(() => tmp.deleteSync(recursive: true));

  // Duyệt đầy đủ rất lâu (vài phút mỗi tổ hợp): chỉ chạy khi đặt FULL_CRAWL=1. Mặc định duyệt có ngân sách bấm, đủ để bắt ngoại lệ ở các màn chính.
  final full = Platform.environment['FULL_CRAWL'] == '1';
  final only = Platform.environment['ONLY'];
  for (final spec in <(String, LanguageChoice, AppLocalizations, WorkspaceRole)>[
    ('vi', LanguageChoice.vi, AppLocalizationsVi(), WorkspaceRole.owner),
    ('vi', LanguageChoice.vi, AppLocalizationsVi(), WorkspaceRole.editor),
    ('vi', LanguageChoice.vi, AppLocalizationsVi(), WorkspaceRole.viewer),
    ('en', LanguageChoice.en, AppLocalizationsEn(), WorkspaceRole.owner),
    ('ja', LanguageChoice.ja, AppLocalizationsJa(), WorkspaceRole.owner),
  ]) {
    final (code, choice, l, role) = spec;
    testWidgets('duyệt bằng cách bấm, $code, ${role.name}', timeout: Timeout(full ? const Duration(minutes: 90) : const Duration(minutes: 5)), (tester) async {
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
            filePickerProvider.overrideWithValue(FakeFilePicker()),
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

      // ── Dữ liệu để danh sách có mục để bấm.
      final folder = (await T(c.read(foldersRepositoryProvider).create('Work', 1)))!;
      final tag = (await T(c.read(tagsRepositoryProvider).create('Plan', 2)))!;
      final doc = (await T(c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: 'n-week', title: 'Weekly plan', folderId: folder.id, blocks: [const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'banana-split'), const DocBlock(id: 'b2', kind: DocBlockKind.task, text: 'viec trong ghi chu')]))))!;
      await T(c.read(noteActionsRepositoryProvider).setTags(doc.id, [tag.id]));
      final n = DateTime.now().toUtc();
      final start = DateTime.utc(n.year, n.month, n.day + 2, 5);
      await T(c.read(calendarProvider.future));
      await T(c.read(calendarProvider.notifier).createTimed(title: 'Dentist', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh'));
      await T(c.read(tasksProvider.future));
      await T(c.read(tasksProvider.notifier).create('Buy milk', DateTime.now()));
      c.read(routerProvider).go('/notes');
      await settle(8);

      if (find.byKey(const Key('setup-offer-later')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('setup-offer-later'))); // lời mời thiết lập chỉ hiện một lần; "Để sau"
        await settle(6);
      }

      // ── Bảng route của app (đọc từ cấu hình router).
      final patterns = <String>[];
      void walk(List<RouteBase> rs, String prefix) {
        for (final r in rs) {
          if (r is GoRoute) {
            final full = r.path.startsWith('/') ? r.path : (prefix.endsWith('/') ? '$prefix${r.path}' : '$prefix/${r.path}');
            patterns.add(full);
            walk(r.routes, full);
          } else {
            walk(r.routes, prefix);
          }
        }
      }
      walk(c.read(routerProvider).configuration.routes, '');
      debugPrint('ROUTES ${patterns.length}');
      RegExp rx(String pat) => RegExp('^${pat.replaceAllMapped(RegExp(r':[A-Za-z]+'), (_) => '[^/]+')}\$');
      String? patternOf(String l) {
        final path = Uri.parse(l).path;
        for (final pt in patterns) {
          if (rx(pt).hasMatch(path)) return pt;
        }
        return null;
      }

      // ── Duyệt: mỗi trang, bấm lần lượt từng thứ bấm được; ghi route mới tới được.
      final reached = <String, String>{'/notes': 'màn đầu'};
      final dead = <String>[];
      final errors = <String>[];
      final queue = <String>[only ?? '/notes'];
      final explored = <String>{};
      var taps = 0;
      final semantics = tester.ensureSemantics();
      /// Mọi thứ người dùng bấm được (có hành động chạm trong cây trợ năng, nằm trong màn hình), kèm nhãn.
      List<(Offset, String)> tappables() {
        final out = <(Offset, String)>[];
        final seen = <String>{};
        void visit(SemanticsNode node, Matrix4 parent) {
          final t = parent.multiplied(node.transform ?? Matrix4.identity());
          final data = node.getSemanticsData();
          if (!data.flagsCollection.isHidden && data.hasAction(SemanticsAction.tap) && !data.flagsCollection.isEnabled.name.contains('disabled')) {
            final r = MatrixUtils.transformRect(t, node.rect);
            final ctr = r.center;
            if (ctr.dx > 0 && ctr.dy > 0 && ctr.dx < 402 && ctr.dy < 874 && r.width > 4 && r.height > 4 && seen.add('${ctr.dx.round()},${ctr.dy.round()}')) out.add((ctr, data.label));
          }
          node.visitChildren((ch) {
            visit(ch, t);
            return true;
          });
        }

        // ignore: deprecated_member_use
        final root = tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
        if (root != null) visit(root, Matrix4.identity());
        return out;
      }

      /// Về một trang (nhảy chỉ để tiếp tục duyệt, không tính là "tới được"), bỏ lời mời thiết lập nếu nó hiện lại.
      var scrolled = 0;
      Future<void> resume(String target) async {
        final path = target.split('#q=').first;
        final query = target.contains('#q=') ? target.split('#q=').last : null;
        // Các lần bấm trước có thể đã đổi ngôn ngữ, giao diện, vai: trả về như lúc đầu để mọi lần bấm cùng điều kiện.
        c.read(languageChoiceProvider.notifier).set(choice);
        c.read(themeModeProvider.notifier).set(ThemeMode.system);
        c.read(currentRoleProvider.notifier).set(role);
        for (var k = 0; k < 4 && find.byType(AnimatedModalBarrier).evaluate().isNotEmpty; k++) {
          await tester.binding.handlePopRoute(); // đóng bảng/hộp thoại còn mở từ lần bấm trước
          await settle(3);
        }
        final cl = CupertinoLocalizations.of(tester.element(find.byType(Scaffold).first));
        final ml = MaterialLocalizations.of(tester.element(find.byType(Scaffold).first));
        for (var k = 0; k < 3; k++) {
          final menu = tappables().where((x) => x.$2 == ml.scrimLabel || x.$2 == ml.modalBarrierDismissLabel || x.$2 == cl.menuDismissLabel).toList();
          if (menu.isEmpty) break;
          await tester.tapAt(menu.first.$1); // ngăn kéo (trình đơn) còn mở
          await settle(3);
        }
        // Qua một trang khác rồi về: trang dựng lại từ đầu (không giữ mục đã mở, vị trí cuộn của lần bấm trước).
        c.read(routerProvider).go(path.startsWith('/calendar') ? '/notes' : '/calendar');
        await settle(3);
        c.read(routerProvider).go(path);
        await settle(6);
        for (var q = 0; q < scrolled; q++) {
          await tester.dragFrom(const Offset(201, 200), const Offset(0, 420)); // trang đang mở giữ vị trí cuộn: về đầu trang
          await settle(1);
        }
        scrolled = 0;
        if (query != null && find.byType(TextField).evaluate().isNotEmpty) {
          await tester.enterText(find.byType(TextField).first, query); // ô tìm: kết quả hiện ra là những thứ bấm được
          await settle(4);
        }
        if (find.byKey(const Key('setup-offer-later')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('setup-offer-later')));
          await settle(6);
        }
      }

      String ml(int k) {
        final e = tester.element(find.byType(Scaffold).first);
        return [MaterialLocalizations.of(e).scrimLabel, MaterialLocalizations.of(e).modalBarrierDismissLabel, CupertinoLocalizations.of(e).menuDismissLabel][k];
      }

      void note(String from, String via, String to) {
        final pat = patternOf(to);
        if (pat == null || reached.containsKey(pat)) return;
        reached[pat] = '$from → bấm "$via"';
        queue.add(to);
      }

      // Trang cuối của luồng không thể đảo ngược (xóa tài khoản): chỉ tính là tới được, không bấm nút cuối.
      // Nút kết thúc phiên (đăng xuất) không bấm: sau đó không còn gì để duyệt.
      final neverTap = {l.logoutSignOut, l.logoutSyncAndOut};
      const finalPages = {'/delete/confirm', '/delete/owner', '/delete/done'};

      /// Về trang, cuộn [sc] lần, bấm nút có nhãn [label] (rồi mục [sub] trong trình đơn vừa mở, nếu có).
      /// null = không thấy nút. Ghi lại ngoại lệ chưa bắt.
      Future<({String next, bool changed, bool overlay, Set<String> fresh})?> press(String loc0, int sc, String label, {String? sub}) async {
        if (finalPages.contains(patternOf(loc0)) || neverTap.contains(label) || neverTap.contains(sub)) return null;
        await resume(loc0);
        // Cuộn xuống từng bước cho tới khi thấy nút (đà cuộn làm số bước không chính xác tuyệt đối).
        for (var q = 0; q < 10 && sc > 0 && !tappables().any((x) => x.$2 == label && x.$1.dy < 730); q++) {
          await tester.dragFrom(const Offset(201, 600), const Offset(0, -300));
          await settle(2);
          scrolled++;
        }
        String texts() => [for (final t in tester.widgetList<Text>(find.byType(Text))) t.data ?? ''].join('|');
        final here = tappables().where((x) => x.$2 == label).toList()..sort((a, b) => a.$1.dy.compareTo(b.$1.dy));
        if (here.isEmpty) {
          if (loc0 == '/settings' && sc == 0) debugPrint('NOTHERE "${label.replaceAll('\n', ' / ')}" sc=$sc loc=${loc(c)} vis=${[for (final x in tappables()) x.$2.split('\n').first].take(12).toList()}');
          return null;
        }
        var before = texts();
        final labelsBefore = {for (final x in tappables()) x.$2};
        // Mục bung tại chỗ (nhóm ở Cài đặt) giữ nguyên trạng thái mở khi quay lại trang: bấm lần nữa là đóng, mục con biến mất. Đã thấy mục con thì thôi.
        if (sub == null || !labelsBefore.contains(sub)) {
          await tester.tapAt(here.first.$1);
          taps++;
          await settle(3);
        }
        if (sub != null) {
          // Mục con có thể nằm dưới màn hình.
          for (var q = 0; q < 4 && !tappables().any((x) => x.$2 == sub); q++) {
            await tester.dragFrom(const Offset(201, 600), const Offset(0, -300));
            await settle(2);
            scrolled++;
          }
          final inner = tappables().where((x) => x.$2 == sub).toList();
          if (inner.isEmpty) return null;
          before = texts();
          await tester.tapAt(inner.first.$1);
          taps++;
          await settle(3);
        }
        final err = tester.takeException();
        if (err != null) errors.add('$loc0 "$label"${sub == null ? '' : ' → "$sub"'}: ${err.toString().split('\n').first}');
        final overlay = find.byType(AnimatedModalBarrier).evaluate().isNotEmpty || tappables().any((x) => x.$2 == ml(2));
        final next = loc(c), changed = texts() != before;
        final after = {for (final x in tappables()) x.$2};
        if (sub == null && !overlay && next == loc0 && after.difference(labelsBefore).isNotEmpty) {
          // Vừa bung tại chỗ: phần dưới của nó có thể nằm ngoài màn hình.
          for (var q = 0; q < 2; q++) {
            await tester.dragFrom(const Offset(201, 600), const Offset(0, -300));
            await settle(2);
            scrolled++;
            after.addAll([for (final x in tappables()) x.$2]);
          }
        }
        return (next: next, changed: changed, overlay: overlay, fresh: after.difference(labelsBefore));
      }

      var guard = 0;
      while (queue.isNotEmpty && guard++ < 400 && (full || taps < 60)) {
        final loc0 = queue.removeAt(0);
        final pat = patternOf(loc0);
        if (pat == null) continue;
        final qkey = loc0.contains('#q=') ? '$pat?q' : pat;
        if (!explored.add(qkey)) continue;
        if (!loc0.contains('#q=') && const {'/settings', '/notes/search', '/calendar/search'}.contains(pat)) queue.add('$pat#q=a'); // rồi duyệt lại với một chữ trong ô tìm
        await resume(loc0);
        // Kế hoạch: những gì thấy được ở đầu trang, rồi cuộn dần xuống (tối đa 8 lần) để gặp cả phần dưới màn hình.
        final plan = <(int, Offset, String)>[];
        final labels = <String>{};
        for (var k = 0; k <= 8; k++) {
          if (k > 0) {
            await resume(loc0);
            for (var q = 0; q < k; q++) {
              await tester.dragFrom(const Offset(201, 600), const Offset(0, -420));
              await settle(2);
              scrolled++;
            }
          }
          final fresh = [for (final x in tappables()) if (labels.add(x.$2.replaceAll(RegExp(r'\d+'), '#'))) (k, x.$1, x.$2)]; // nút chỉ khác số (ô ngày, mục danh sách) bấm một lần
          plan.addAll(fresh);
          if (k > 0 && fresh.isEmpty) break;
        }
        debugPrint('PAGE $loc0 tappables=${plan.length}');
        debugPrint('PLAN $loc0 ${[for (final x in plan) '${x.$1}:${x.$3.split('\n').first}']}');
        for (var i = 0; i < plan.length && i < 60 && (full || taps < 60); i++) {
          final (sc, _, label) = plan[i];
          final r = await press(loc0, sc, label);
          if (r == null) {
            debugPrint('SKIP $loc0 "$label" (không còn thấy sau khi cuộn)');
            continue; // đã đổi chỗ: bỏ qua, không đoán
          }
          if (r.next != loc0) {
            note(loc0, label, r.next);
          } else if (!r.changed && !r.overlay) {
            dead.add('$loc0 "$label"');
          } else if (r.overlay || r.fresh.isNotEmpty) {
            // Trình đơn/bảng vừa mở, hoặc mục vừa bung ra tại chỗ: bấm tiếp từng mục mới (bước thứ hai).
            final subs = (r.overlay ? {for (final x in tappables()) x.$2} : r.fresh).difference({ml(0), ml(1), ml(2), label}).toList();
            for (final sub in subs.take(30)) {
              final r2 = await press(loc0, sc, label, sub: sub);
              if (r2 == null) continue;
              if (r2.next != loc0) {
                note(loc0, '$label → $sub', r2.next);
              } else if (!r2.changed && !r2.overlay) {
                dead.add('$loc0 "$label" → "$sub"');
              }
            }
          }
        }
      }
      semantics.dispose();
      debugPrint('TAPS $taps');
      expect(taps, greaterThanOrEqualTo(60), reason: 'bộ duyệt gần như không bấm được gì (cây trợ năng rỗng?): bài xanh mà không kiểm gì');
      for (final pt in patterns) {
        debugPrint('${reached.keys.contains(pt) ? "REACH" : "MISS "} $pt ${reached[pt] ?? ""}');
      }
      final missing = [for (final p in patterns) if (!reached.containsKey(p)) p];
      final allowed = {...explainedUnreachable, ...?explainedByRole[role]};
      final extra = Platform.environment['ONLY'] != null ? <String>[] : [for (final p in missing) if (!allowed.containsKey(p)) p];
      final stale = [for (final p in allowed.keys) if (reached.containsKey(p)) p];
      if (full) {
        expect(extra, isEmpty, reason: '[$code/${role.name}] route không tới được bằng cách bấm mà chưa có lý do (có thể là lỗi: không có nút dẫn tới)');
        expect(stale, isEmpty, reason: '[$code/${role.name}] bảng lý do cũ: route này nay tới được');
      }
      expect(errors, isEmpty, reason: '[$code/${role.name}] ngoại lệ khi bấm');
      for (final e in errors) {
        debugPrint('ERR $e');
      }
      for (final d in dead) {
        debugPrint('DEAD $d');
      }
    });
  }
}

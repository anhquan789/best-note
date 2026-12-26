import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/versions_providers.dart';
import 'package:best_note/features/editor/note_version_restore_page.dart';
import 'package:best_note/features/editor/note_version_view_page.dart';
import 'package:best_note/features/editor/note_versions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

late FakeVersionsRepository repo;
late GoRouter router;

String idOf(int n) => 'n1-v$n';

Future<void> pump(WidgetTester tester, {String start = '/notes/edit/n1/versions', WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool release = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  var n = 0;
  repo = FakeVersionsRepository(now: () => DateTime.utc(2026, 12, 4, 9), newId: () => 'new-${n++}');
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}')), routes: [
      GoRoute(path: 'versions', builder: (_, s) => NoteVersionsPage(noteId: s.pathParameters['id']!), routes: [
        GoRoute(path: ':vid', builder: (_, s) => NoteVersionViewPage(noteId: s.pathParameters['id']!, versionId: s.pathParameters['vid']!), routes: [
          GoRoute(path: 'restore', builder: (_, s) => NoteVersionRestorePage(noteId: s.pathParameters['id']!, versionId: s.pathParameters['vid']!)),
        ]),
      ]),
    ]),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      versionsRepositoryProvider.overrideWithValue(release ? null : repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (offline) offlineProvider.overrideWith(_Offline.new),
      releaseModeProvider.overrideWithValue(release),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  router.push(start);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

/// SCR-VER-LIST, SCR-VER-VIEW, SCR-VER-RESTORE.
void main() {
  setUpAll(loadTestFonts);

  group('SCR-VER-LIST', () {
    testWidgets('liệt kê 5 phiên bản mới nhất lên đầu, chỉ bản đầu có dấu Bản hiện tại, có tóm tắt thay đổi', (tester) async {
      await pump(tester);
      final ys = [for (var i = 5; i >= 1; i--) tester.getTopLeft(find.byKey(Key('ver-row-${idOf(i)}'))).dy];
      expect(ys, [...ys]..sort());
      expect(find.byKey(const Key('ver-current-badge')), findsOneWidget);
      expect(find.text('Bản đầu tiên'), findsOneWidget);
      expect(find.textContaining('thêm 1'), findsWidgets);
      await unmount(tester);
    });

    testWidgets('chạm một dòng mở màn xem phiên bản đó', (tester) async {
      await pump(tester);
      await tapKey(tester, 'ver-row-${idOf(3)}');
      expect(find.byKey(const Key('vv-tab-content')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('bản tạo bằng khôi phục ghi rõ "Khôi phục từ …"', (tester) async {
      await pump(tester);
      await repo.restore('n1', idOf(2), actorId: 'u1');
      final c = ProviderScope.containerOf(tester.element(find.byType(NoteVersionsPage)));
      c.invalidate(versionHistoryProvider('n1'));
      await settle(tester);
      expect(find.textContaining('Khôi phục từ'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('người xem: vẫn xem được danh sách, có ghi chú giải thích', (tester) async {
      await pump(tester, role: WorkspaceRole.viewer);
      expect(find.text('Người xem và người bình luận chỉ xem, so sánh được; không khôi phục.'), findsOneWidget);
      expect(find.byKey(Key('ver-row-${idOf(5)}')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('kho chưa khả dụng (release): báo lỗi có nút Thử lại', (tester) async {
      await pump(tester, release: true);
      expect(find.text('Không tải được lịch sử phiên bản'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('tên cho trình đọc màn hình; chữ lớn 200% không tràn', (tester) async {
      final h = tester.ensureSemantics();
      await pump(tester, scale: 2);
      expect(find.bySemanticsLabel(RegExp('^Bản hiện tại, ')), findsOneWidget);
      expect(tester.takeException(), isNull);
      h.dispose();
      await unmount(tester);
    });
  });

  group('SCR-VER-VIEW', () {
    testWidgets('bản cũ: chỉ đọc, hiện nội dung, có nút Khôi phục; tab So với hiện tại hiện chữ thêm/xóa', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}');
      expect(find.text('Bạn đang xem bản cũ — chỉ đọc, ghi chú hiện tại không bị đổi.'), findsOneWidget);
      expect(find.text('Chốt phạm vi quý 4.'), findsOneWidget);
      expect(find.byKey(const Key('vv-restore')), findsOneWidget);
      await tapKey(tester, 'vv-tab-diff');
      expect(find.byKey(const Key('vv-diff-summary')), findsOneWidget);
      expect(find.byKey(const Key('vv-diff-title')), findsOneWidget, reason: 'tiêu đề bản hiện tại đã đổi');
      await unmount(tester);
    });

    testWidgets('bản hiện tại: báo đây là bản hiện tại, không có tab so sánh và không có nút khôi phục', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(5)}');
      expect(find.text('Đây là bản hiện tại của ghi chú.'), findsOneWidget);
      expect(find.byKey(const Key('vv-tab-diff')), findsNothing);
      expect(find.byKey(const Key('vv-restore')), findsNothing);
      await unmount(tester);
    });

    testWidgets('người xem: không có nút khôi phục, có giải thích; vẫn so sánh được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('vv-restore')), findsNothing);
      expect(find.byKey(const Key('vv-viewer-note')), findsOneWidget);
      await tapKey(tester, 'vv-tab-diff');
      expect(find.byKey(const Key('vv-diff-summary')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('phiên bản không có trong lịch sử: báo không tìm thấy', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/khong-co');
      expect(find.text('Không tìm thấy phiên bản'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('SCR-VER-RESTORE', () {
    testWidgets('xác nhận: giải thích tạo bản mới, ba thẻ; Khôi phục → đã khôi phục, lịch sử có thêm bản và KHÔNG mất bản nào', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}/restore');
      expect(find.textContaining('Khôi phục = tạo một bản mới.'), findsOneWidget);
      for (final k in ['rs-card-current', 'rs-card-source', 'rs-card-new']) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      }
      await tapKey(tester, 'rs-confirm');
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('rs-ok')), findsOneWidget);
      expect(find.textContaining('vẫn nằm trong lịch sử'), findsOneWidget);
      expect(await repo.history('n1'), hasLength(6));
      await unmount(tester);
    });

    testWidgets('sau khi khôi phục, "Xem lịch sử" đưa về danh sách có 6 bản và bản mới nhất ghi "Khôi phục từ"', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}/restore');
      await tapKey(tester, 'rs-confirm');
      await tester.pump(const Duration(milliseconds: 500));
      await tapKey(tester, 'rs-history');
      expect(find.textContaining('Khôi phục từ'), findsOneWidget);
      expect(find.byKey(const Key('ver-current-badge')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('ngoại tuyến: có giải thích và nút Khôi phục bị khóa (không đụng kho)', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}/restore', offline: true);
      expect(find.byKey(const Key('rs-offline')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rs-confirm')));
      await settle(tester);
      expect(await repo.history('n1'), hasLength(5));
      await unmount(tester);
    });

    testWidgets('người xem: màn bị khóa kèm giải thích, không có nút Khôi phục', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}/restore', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('rs-forbidden')), findsOneWidget);
      expect(find.byKey(const Key('rs-confirm')), findsNothing);
      await unmount(tester);
    });

    testWidgets('bản hiện tại: báo không cần khôi phục', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(5)}/restore');
      expect(find.byKey(const Key('rs-current')), findsOneWidget);
      expect(find.byKey(const Key('rs-confirm')), findsNothing);
      await unmount(tester);
    });

    testWidgets('Hủy quay về mà không tạo bản mới', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}/restore');
      await tapKey(tester, 'rs-cancel');
      expect(await repo.history('n1'), hasLength(5));
      expect(find.byKey(const Key('rs-confirm')), findsNothing);
      await unmount(tester);
    });

    testWidgets('chữ lớn 200% không tràn', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}/restore', scale: 2);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });
}

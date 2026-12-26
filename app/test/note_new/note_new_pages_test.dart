import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/features/notes/new_note_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

enum Which { newNote, templates }

/// Dựng một trang trong GoRouter nhỏ để bắt được điều hướng sang trình soạn thảo / mẫu.
Future<GoRouter> pump(
  WidgetTester tester,
  Which which, {
  FakeTemplatesScenario scenario = FakeTemplatesScenario.normal,
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
  String? workspace,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
      GoRoute(path: '/page', builder: (_, _) => Scaffold(body: which == Which.newNote ? const NewNotePage() : const TemplatesPage())),
      GoRoute(path: '/notes/editor', builder: (_, s) => Text('EDITOR ${s.uri.query}')),
      GoRoute(path: '/notes/templates', builder: (_, _) => const Scaffold(body: TemplatesPage())),
      GoRoute(path: '/notes/new', builder: (_, _) => const Scaffold(body: NewNotePage())),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      templatesRepositoryProvider.overrideWithValue(FakeTemplatesRepository(scenario)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (workspace != null) currentWorkspaceProvider.overrideWithValue(WorkspaceSummary(id: 'w9', name: workspace, initial: 'P', colorIndex: 0, role: role)),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
    ),
  ));
  router.go('/page');
  await settle(tester);
  return router;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400)); // thư mục và mẫu tải nối tiếp nhau
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  testWidgets('màn chỉ có quyền xem gọi đúng tên không gian đang mở (Q242)', (tester) async {
    await pump(tester, Which.newNote, role: WorkspaceRole.viewer, workspace: 'Phòng Thiết Kế');
    expect(find.textContaining('ở Phòng Thiết Kế chưa cho tạo ghi chú'), findsOneWidget);
    expect(find.textContaining('Hoa Mai'), findsNothing);
  });

  const cases = <String, ({Which w, FakeTemplatesScenario s, bool offline, WorkspaceRole role})>{
    'new-default': (w: Which.newNote, s: FakeTemplatesScenario.normal, offline: false, role: WorkspaceRole.owner),
    'new-offline': (w: Which.newNote, s: FakeTemplatesScenario.normal, offline: true, role: WorkspaceRole.owner),
    'new-viewer': (w: Which.newNote, s: FakeTemplatesScenario.normal, offline: false, role: WorkspaceRole.viewer),
    'new-templates-loading': (w: Which.newNote, s: FakeTemplatesScenario.loading, offline: false, role: WorkspaceRole.owner),
    'new-templates-error': (w: Which.newNote, s: FakeTemplatesScenario.error, offline: false, role: WorkspaceRole.owner),
    'tpl-default': (w: Which.templates, s: FakeTemplatesScenario.normal, offline: false, role: WorkspaceRole.owner),
    'tpl-offline': (w: Which.templates, s: FakeTemplatesScenario.normal, offline: true, role: WorkspaceRole.owner),
    'tpl-viewer': (w: Which.templates, s: FakeTemplatesScenario.normal, offline: false, role: WorkspaceRole.viewer),
    'tpl-builtin-only': (w: Which.templates, s: FakeTemplatesScenario.empty, offline: false, role: WorkspaceRole.owner),
    'tpl-loading': (w: Which.templates, s: FakeTemplatesScenario.loading, offline: false, role: WorkspaceRole.owner),
    'tpl-error': (w: Which.templates, s: FakeTemplatesScenario.error, offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, e.value.w, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, e.value.w, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  group('Ghi chú mới', () {
    testWidgets('hiện nơi lưu, cách bắt đầu và 4 mẫu có sẵn (không kèm mẫu của team)', (tester) async {
      await pump(tester, Which.newNote);
      expect(find.text('Không thư mục'), findsOneWidget);
      expect(find.text('Họp hằng tuần'), findsOneWidget);
      expect(find.text('Ghi chú trống'), findsOneWidget);
      expect(find.text('Checklist'), findsOneWidget);
      for (final n in ['Họp', 'Retro', 'Danh sách công việc', 'Biên bản họp']) {
        expect(find.text(n), findsOneWidget, reason: n);
      }
      expect(find.text('Họp 1-1 với khách'), findsNothing);
    });

    testWidgets('chọn thư mục rồi bắt đầu ghi chú trống: truyền thư mục sang trình soạn thảo', (tester) async {
      await pump(tester, Which.newNote);
      await tester.tap(find.text('Khách hàng'));
      await tester.pump();
      await tester.tap(find.text('Ghi chú trống'));
      await tester.pumpAndSettle();
      expect(find.text('EDITOR start=blank&folder=f3'), findsOneWidget);
    });

    testWidgets('không chọn thư mục thì không có tham số folder; checklist và mẫu', (tester) async {
      await pump(tester, Which.newNote);
      await tester.tap(find.text('Checklist'));
      await tester.pumpAndSettle();
      expect(find.text('EDITOR start=checklist'), findsOneWidget);
      await pump(tester, Which.newNote);
      await tester.tap(find.text('Retro'));
      await tester.pumpAndSettle();
      expect(find.text('EDITOR start=template&tpl=retro'), findsOneWidget);
    });

    testWidgets('"Xem tất cả mẫu" mở màn Mẫu', (tester) async {
      await pump(tester, Which.newNote);
      await tester.tap(find.text('Xem tất cả mẫu'));
      await tester.pumpAndSettle();
      expect(find.text('Mẫu ghi chú'), findsOneWidget);
    });

    testWidgets('người xem: chỉ thấy lời giải thích, không có lựa chọn tạo', (tester) async {
      await pump(tester, Which.newNote, role: WorkspaceRole.viewer);
      expect(find.text('Bạn chỉ có quyền xem'), findsOneWidget);
      expect(find.text('Ghi chú trống'), findsNothing);
      expect(find.text('Lưu vào'.toUpperCase()), findsNothing);
    });

    testWidgets('mẫu lỗi: có thông báo và thử lại; đang tải: khung chờ', (tester) async {
      await pump(tester, Which.newNote, scenario: FakeTemplatesScenario.error);
      expect(find.text('Chưa tải được mẫu.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      await pump(tester, Which.newNote, scenario: FakeTemplatesScenario.loading);
      expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Đang tải mẫu'), findsOneWidget);
    });
  });

  group('Mẫu ghi chú', () {
    testWidgets('hiện mẫu đầu tiên; sang mẫu sau bằng nút; thanh dưới cập nhật tên', (tester) async {
      await pump(tester, Which.templates);
      expect(find.text('Họp'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Mẫu sau'));
      await tester.pumpAndSettle();
      expect(find.text('Retro'), findsWidgets);
      expect(find.text('Nhìn lại sprint: điều tốt, điều cần cải thiện, hành động.'), findsOneWidget);
    });

    testWidgets('vuốt ngang cũng đổi mẫu', (tester) async {
      await pump(tester, Which.templates);
      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Retro sprint [số]'), findsOneWidget);
    });

    testWidgets('"Dùng mẫu này" mở trình soạn thảo với mẫu đang xem', (tester) async {
      await pump(tester, Which.templates);
      await tester.tap(find.bySemanticsLabel('Mẫu sau'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dùng mẫu này'));
      await tester.pumpAndSettle();
      expect(find.text('EDITOR start=template&tpl=retro'), findsOneWidget);
    });

    testWidgets('lưu thành mẫu: tên rỗng và trùng báo lỗi, hợp lệ thì có thêm mẫu của team', (tester) async {
      await pump(tester, Which.templates);
      await tester.tap(find.bySemanticsLabel('Lưu thành mẫu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu mẫu'));
      await tester.pump();
      expect(find.text('Hãy nhập tên mẫu'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'retro');
      await tester.pump();
      expect(find.text('Đã có mẫu tên này'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Họp khách Nhật');
      await tester.pump();
      await tester.tap(find.text('Lưu mẫu'));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu mẫu “Họp khách Nhật”'), findsOneWidget);
    });

    testWidgets('mẫu của team: đổi tên rồi xóa kèm Hoàn tác', (tester) async {
      await pump(tester, Which.templates);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.bySemanticsLabel('Mẫu sau'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Mẫu của team'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Thao tác mẫu Họp 1-1 với khách'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đổi tên'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Họp 1-1 mới');
      await tester.tap(find.text('Lưu mẫu'));
      await tester.pumpAndSettle();
      expect(find.text('Họp 1-1 mới'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Thao tác mẫu Họp 1-1 mới'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa mẫu'));
      await tester.pumpAndSettle();
      expect(find.text('Đã xóa mẫu “Họp 1-1 mới”'), findsOneWidget);
      expect(find.text('Họp 1-1 mới'), findsNothing);
      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      expect(find.text('Họp 1-1 mới'), findsWidgets);
    });

    testWidgets('mẫu có sẵn luôn hiện đủ 4 mẫu trước mẫu của team', (tester) async {
      await pump(tester, Which.templates);
      for (final name in ['Retro', 'Danh sách công việc', 'Biên bản họp']) {
        await tester.tap(find.bySemanticsLabel('Mẫu sau'));
        await tester.pumpAndSettle();
        expect(find.text(name), findsWidgets, reason: name);
      }
    });

    testWidgets('mẫu có sẵn không có nút thao tác; người xem không lưu, không sửa, không dùng', (tester) async {
      await pump(tester, Which.templates, role: WorkspaceRole.viewer);
      expect(find.bySemanticsLabel('Lưu thành mẫu'), findsNothing);
      expect(find.textContaining('Thao tác mẫu'), findsNothing);
      await tester.tap(find.text('Dùng mẫu này'));
      await tester.pumpAndSettle();
      expect(find.textContaining('EDITOR'), findsNothing, reason: 'người xem chưa được tạo ghi chú');
    });

    testWidgets('chưa có mẫu của team vẫn còn mẫu có sẵn; lỗi (thử lại), ngoại tuyến có thông báo', (tester) async {
      await pump(tester, Which.templates, scenario: FakeTemplatesScenario.empty);
      expect(find.text('Chưa có mẫu nào'), findsNothing, reason: 'mẫu có sẵn luôn có, nên không bao giờ rỗng hẳn');
      expect(find.text('Mẫu có sẵn'), findsWidgets);
      await pump(tester, Which.templates, scenario: FakeTemplatesScenario.error);
      expect(find.text('Chưa tải được mẫu'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      await pump(tester, Which.templates, offline: true);
      expect(find.text('Ngoại tuyến — dùng được các mẫu đã tải'), findsOneWidget);
    });
  });

  testWidgets('vùng chạm các nút ≥ 44dp ở mọi trạng thái', (tester) async {
    final handle = tester.ensureSemantics();
    for (final e in cases.entries) {
      await pump(tester, e.value.w, scenario: e.value.s, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty, reason: e.key);
      for (final n in buttons) {
        if (n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5 || n.rect.right >= 402 - 0.5) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: '${e.key}: ${n.label}');
      }
    }
    handle.dispose();
  });
}

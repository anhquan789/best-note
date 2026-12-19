import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

const demoted = RejectedChange(
  opId: 'op1',
  title: 'Họp kế hoạch quý 4',
  reason: 'Quyền của bạn đã bị hạ',
  lines: ['Thêm câu “Ưu tiên chạy offline.” vào đoạn Mục tiêu', '☑ Gửi báo giá cho Kuma'],
  canKeepAsNote: true,
);

late GoRouter router;
late FakeNoteDocumentsRepository repo;
final clipboard = <String>[];

/// SCR-EDIT-READONLY: ghi chú chỉ đọc theo vai trò (người xem / người bình luận), bị hạ quyền lúc ngoại tuyến, không có quyền xem.
Future<void> pump(
  WidgetTester tester, {
  WorkspaceRole role = WorkspaceRole.viewer,
  FakeDocumentsScenario scenario = FakeDocumentsScenario.normal,
  RejectedChange? rejected,
  double scale = 1,
}) async {
  clipboard.clear();
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') clipboard.add((call.arguments as Map)['text'] as String);
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  repo = FakeNoteDocumentsRepository(scenario);
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1')))),
    GoRoute(path: '/notes/sync/rejected/:opId', builder: (_, s) => Text('REJECTED ${s.pathParameters['opId']}')),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteDocumentsRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      noteRejectedProvider('n1').overrideWith((ref) async => rejected),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('người xem: chip "Chỉ xem" và biểu ngữ nói rõ không gõ được', (tester) async {
    await pump(tester);
    expect(find.text('Chỉ xem'), findsOneWidget);
    expect(find.text('Chỉ xem: nội dung cập nhật theo thời gian thực nhưng bạn không gõ được.'), findsOneWidget);
    expect(find.text('Chỉ bình luận'), findsNothing);
    await unmount(tester);
  });

  testWidgets('người bình luận: chip "Chỉ bình luận" và biểu ngữ đọc + bình luận', (tester) async {
    await pump(tester, role: WorkspaceRole.commenter);
    expect(find.text('Chỉ bình luận'), findsOneWidget);
    expect(find.text('Bạn đọc và bình luận được, chưa sửa được nội dung.'), findsOneWidget);
    expect(find.text('Chỉ xem'), findsNothing);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
    testWidgets('${r.name}: không có chip chỉ đọc cũng không có biểu ngữ chỉ đọc', (tester) async {
      await pump(tester, role: r);
      expect(find.text('Chỉ xem'), findsNothing);
      expect(find.text('Chỉ bình luận'), findsNothing);
      expect(find.textContaining('chưa sửa được nội dung'), findsNothing);
      expect(find.textContaining('không gõ được'), findsNothing);
      await unmount(tester);
    });
  }

  for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    testWidgets('${r.name}: chạm ô checklist không đổi và báo "chỉ có quyền xem"; không lưu gì', (tester) async {
      final h = tester.ensureSemantics();
      await pump(tester, role: r);
      await tester.tap(find.bySemanticsLabel('Tích hoàn thành việc').first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1/3 việc'), findsOneWidget);
      expect(find.text('Bạn chỉ có quyền xem nên không đổi được ô này'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(repo.saves, 0);
      h.dispose();
      await unmount(tester);
    });

    testWidgets('${r.name}: mọi ô chữ chỉ đọc, không có thanh định dạng', (tester) async {
      await pump(tester, role: r);
      for (final f in tester.widgetList<TextField>(find.byType(TextField))) {
        expect(f.readOnly, isTrue);
      }
      expect(find.bySemanticsLabel('Xóa khối'), findsNothing);
      await unmount(tester);
    });
  }

  testWidgets('bị hạ quyền lúc ngoại tuyến: hiện thẻ từ chối, bản nháp trên máy và hai nút', (tester) async {
    await pump(tester, rejected: demoted);
    expect(find.text('Thay đổi của bạn bị từ chối'), findsOneWidget);
    expect(find.text('Quyền của bạn bị hạ xuống lúc đang ngoại tuyến. Bản nháp vẫn giữ trên máy để bạn sao chép.'), findsOneWidget);
    expect(find.text('Bản nháp trên máy'), findsOneWidget);
    expect(find.text('Thêm câu “Ưu tiên chạy offline.” vào đoạn Mục tiêu'), findsOneWidget);
    expect(find.text('Sao chép bản nháp'), findsOneWidget);
    expect(find.text('Chi tiết bị từ chối'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Sao chép bản nháp đưa toàn bộ dòng vào bộ nhớ tạm và báo đã chép', (tester) async {
    await pump(tester, rejected: demoted);
    await tester.ensureVisible(find.text('Sao chép bản nháp'));
    await tester.pump();
    await tester.tap(find.text('Sao chép bản nháp'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(clipboard.single, 'Thêm câu “Ưu tiên chạy offline.” vào đoạn Mục tiêu\n☑ Gửi báo giá cho Kuma');
    expect(find.text('Đã sao chép bản nháp'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Chi tiết bị từ chối mở màn chi tiết của đúng thao tác', (tester) async {
    await pump(tester, rejected: demoted);
    await tester.ensureVisible(find.text('Chi tiết bị từ chối'));
    await tester.pump();
    await tester.tap(find.text('Chi tiết bị từ chối'));
    await tester.pumpAndSettle();
    expect(find.text('REJECTED op1'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chủ sửa được thì không hiện thẻ từ chối dù còn thao tác bị từ chối cũ', (tester) async {
    await pump(tester, role: WorkspaceRole.owner, rejected: demoted);
    expect(find.text('Thay đổi của bạn bị từ chối'), findsNothing);
    await unmount(tester);
  });

  testWidgets('không có quyền xem: thông báo và nút về danh sách, không có chip chỉ đọc', (tester) async {
    await pump(tester, scenario: FakeDocumentsScenario.noAccess);
    expect(find.text('Bạn không có quyền xem ghi chú này'), findsOneWidget);
    expect(find.text('Chỉ xem'), findsNothing);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn (người xem, người bình luận, bị từ chối)', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
    await pump(tester, role: WorkspaceRole.commenter, scale: 2);
    expect(tester.takeException(), isNull);
    await pump(tester, rejected: demoted, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}

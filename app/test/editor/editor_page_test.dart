import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/data/providers/sync_providers.dart';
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

Future<(ProviderContainer, FakeNoteDocumentsRepository)> pump(
  WidgetTester tester, {
  FakeDocumentsScenario scenario = FakeDocumentsScenario.normal,
  EditorArgs args = const EditorArgs(noteId: 'n1'),
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeNoteDocumentsRepository(scenario);
  final c = ProviderContainer(overrides: [
    eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    noteDocumentsRepositoryProvider.overrideWithValue(repo),
    offlineProvider.overrideWith(() => _Offline(offline)),
    syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: EditorPage(args: args))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await settle(tester);
  return (c, repo);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

/// Chờ debounce tự lưu (600 ms) và thời gian lưu của repository giả.
Future<void> autosave(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeDocumentsScenario s, EditorArgs args, bool offline, WorkspaceRole role})>{
    'default': (s: FakeDocumentsScenario.normal, args: EditorArgs(noteId: 'n1'), offline: false, role: WorkspaceRole.owner),
    'new': (s: FakeDocumentsScenario.normal, args: EditorArgs(), offline: false, role: WorkspaceRole.owner),
    'offline': (s: FakeDocumentsScenario.normal, args: EditorArgs(noteId: 'n1'), offline: true, role: WorkspaceRole.owner),
    'readonly': (s: FakeDocumentsScenario.normal, args: EditorArgs(noteId: 'n1'), offline: false, role: WorkspaceRole.viewer),
    'loading': (s: FakeDocumentsScenario.loading, args: EditorArgs(noteId: 'n1'), offline: false, role: WorkspaceRole.owner),
    'error': (s: FakeDocumentsScenario.error, args: EditorArgs(noteId: 'n1'), offline: false, role: WorkspaceRole.owner),
    'no-permission': (s: FakeDocumentsScenario.noAccess, args: EditorArgs(noteId: 'n1'), offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden editor ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, args: e.value.args, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/editor_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('editor ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, args: e.value.args, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mở ghi chú: hiện tiêu đề, khối, tiến độ việc và "Đã lưu"', (tester) async {
    await pump(tester);
    expect(find.text('Họp kế hoạch quý 4'), findsWidgets);
    expect(find.text('Mục tiêu'), findsOneWidget);
    expect(find.text('Chốt phạm vi'), findsOneWidget);
    expect(find.text('1/3 việc'), findsOneWidget);
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('sửa chữ: chuyển "Đang lưu…" rồi tự lưu thành "Đã lưu" và repository nhận nội dung mới', (tester) async {
    final (_, repo) = await pump(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Ra bản beta trước 20/12.');
    await tester.pump();
    expect(find.text('Đang lưu…'), findsOneWidget);
    expect(repo.saves, 0, reason: 'chưa tới hạn debounce');
    await autosave(tester);
    expect(repo.saves, 1);
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('tích một việc: cập nhật tiến độ ngay', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Tích hoàn thành việc').first);
    await tester.pump();
    expect(find.text('2/3 việc'), findsOneWidget);
    await autosave(tester);
  });

  testWidgets('Enter ở một việc tạo việc mới bên dưới', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(TextField, 'Đặt phòng họp'));
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(find.widgetWithText(TextField, ''), findsWidgets, reason: 'có thêm một ô việc trống');
    await autosave(tester);
  });

/// Thanh công cụ cuộn ngang; thêm nút kiểu chữ và bảng làm các nút cuối nằm ngoài màn hình hẹp nên cuộn trước khi chạm.
Future<void> scrollToolbar(WidgetTester tester) async {
  await tester.drag(find.byKey(const Key('tb-style')), const Offset(-400, 0));
  await tester.pump();
}

  testWidgets('thanh công cụ: đổi loại khối, thêm khối, xóa khối', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Tiêu đề mục'));
    await tester.pump();
    await scrollToolbar(tester);
    await tester.tap(find.bySemanticsLabel('Xóa khối'));
    await tester.pump();
    expect(find.text('Ra bản beta trước 15/12.'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Thêm khối'));
    await tester.pump();
    await autosave(tester);
  });

  testWidgets('chưa chạm khối nào mà bấm Xóa khối: nhắc chạm trước', (tester) async {
    await pump(tester);
    await scrollToolbar(tester);
    await tester.tap(find.bySemanticsLabel('Xóa khối'));
    await tester.pump();
    expect(find.text('Chạm vào một khối trước'), findsOneWidget);
  });

  testWidgets('chỉ đọc: có thông báo, không có thanh công cụ, ô nhập chỉ đọc', (tester) async {
    final (_, repo) = await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Chỉ xem: bạn đọc được nhưng không sửa được ghi chú này.'), findsOneWidget);
    expect(find.bySemanticsLabel('Xóa khối'), findsNothing);
    for (final f in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(f.readOnly, isTrue);
    }
    await tester.tap(find.bySemanticsLabel('Tích hoàn thành việc').first);
    await tester.pump();
    expect(find.text('1/3 việc'), findsOneWidget, reason: 'người đọc không tích được');
    await autosave(tester);
    expect(repo.saves, 0);
  });

  testWidgets('ngoại tuyến: có banner; sửa xong hiện "Đã lưu trên máy"', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — bạn vẫn sửa được, thay đổi gộp khi có mạng'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Sửa khi mất mạng');
    await autosave(tester);
    expect(find.text('Đã lưu trên máy'), findsOneWidget);
  });

  testWidgets('lỗi lưu: hiện "Chưa lưu được · Thử lại", chữ vẫn còn, thử lại thành công', (tester) async {
    final (_, repo) = await pump(tester);
    repo.failSaves = true;
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Chữ không được mất');
    await autosave(tester);
    expect(find.text('Chưa lưu được · Thử lại'), findsOneWidget);
    expect(find.text('Chữ không được mất'), findsOneWidget);
    repo.failSaves = false;
    await tester.tap(find.text('Chưa lưu được · Thử lại'));
    await autosave(tester);
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('lỗi mở: có thông báo và nút thử lại', (tester) async {
    await pump(tester, scenario: FakeDocumentsScenario.error);
    expect(find.text('Chưa mở được ghi chú'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('không quyền xem: có thông báo và nút về danh sách', (tester) async {
    await pump(tester, scenario: FakeDocumentsScenario.noAccess);
    expect(find.text('Bạn không có quyền xem ghi chú này'), findsOneWidget);
    expect(find.text('Về danh sách ghi chú'), findsOneWidget);
  });

  testWidgets('đang tải: khung xương', (tester) async {
    await pump(tester, scenario: FakeDocumentsScenario.loading);
    expect(find.text('Đang hiện dữ liệu đã lưu trên máy…'), findsOneWidget);
  });

  testWidgets('ghi chú mới còn trống: thoát thì không tạo gì', (tester) async {
    final (_, repo) = await pump(tester, args: const EditorArgs());
    expect(find.text('Ghi chú mới'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Quay lại danh sách ghi chú'));
    await tester.pumpAndSettle();
    expect(find.text('LIST'), findsOneWidget);
    expect(repo.saves, 0);
  });

  testWidgets('thoát khi còn chữ chưa lưu: lưu ngay trước khi đóng', (tester) async {
    final (_, repo) = await pump(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Lưu khi thoát');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Quay lại danh sách ghi chú'));
    await tester.pumpAndSettle();
    expect(repo.saves, 1);
    expect(find.text('LIST'), findsOneWidget);
  });

  testWidgets('thoát khi lưu lỗi: hỏi lại; "Ở lại" giữ nguyên chữ', (tester) async {
    final (_, repo) = await pump(tester);
    repo.failSaves = true;
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Chữ chưa lưu');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Quay lại danh sách ghi chú'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa lưu được'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(find.text('LIST'), findsNothing);
    expect(find.text('Chữ chưa lưu'), findsOneWidget);
  });

  testWidgets('thoát khi lưu lỗi: "Thoát và bỏ" mới rời đi', (tester) async {
    final (_, repo) = await pump(tester);
    repo.failSaves = true;
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Chữ chưa lưu');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Quay lại danh sách ghi chú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thoát và bỏ'));
    await tester.pumpAndSettle();
    expect(find.text('LIST'), findsOneWidget);
  });

  testWidgets('xung đột: hiện "Có bản mới · Chọn"; giữ bản mới thay nội dung', (tester) async {
    final (_, repo) = await pump(tester);
    repo.editElsewhere('n1', 'Đã sửa ở máy khác');
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Của tôi');
    await autosave(tester);
    expect(find.text('Có bản mới · Chọn'), findsOneWidget);
    expect(find.text('Của tôi'), findsOneWidget);
    await tester.tap(find.text('Có bản mới · Chọn'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đã sửa ở máy khác'), findsWidgets);
    await tester.tap(find.text('Dùng bản mới'));
    await tester.pumpAndSettle();
    expect(find.text('Của tôi'), findsNothing);
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('xung đột: giữ bản của tôi thì ghi đè và về "Đã lưu"', (tester) async {
    final (_, repo) = await pump(tester);
    repo.editElsewhere('n1', 'Đã sửa ở máy khác');
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Của tôi');
    await autosave(tester);
    await tester.tap(find.text('Có bản mới · Chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giữ bản của tôi'));
    await autosave(tester);
    await tester.pumpAndSettle();
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(repo.peek('n1')!.blocks.any((b) => b.text == 'Của tôi'), isTrue);
  });

  testWidgets('thoát khi đang xung đột: cảnh báo riêng', (tester) async {
    final (_, repo) = await pump(tester);
    repo.editElsewhere('n1', 'Máy khác');
    await tester.enterText(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'), 'Của tôi');
    await autosave(tester);
    await tester.tap(find.bySemanticsLabel('Quay lại danh sách ghi chú'));
    await tester.pumpAndSettle();
    expect(find.text('Ghi chú đã được sửa ở nơi khác'), findsOneWidget);
    expect(find.text('Thay đổi của bạn chưa được lưu. Thoát bây giờ sẽ bỏ chúng.'), findsOneWidget);
  });

  for (final e in cases.entries) {
    testWidgets('vùng chạm các nút ≥ 44dp: ${e.key}', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, scenario: e.value.s, args: e.value.args, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty);
      for (final n in buttons) {
        if (n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5 || n.rect.right >= 402 - 0.5) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
      }
      handle.dispose();
    });
  }
}

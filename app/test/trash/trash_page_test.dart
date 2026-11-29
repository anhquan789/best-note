import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:best_note/features/trash/trash_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

Future<ProviderContainer> pump(
  WidgetTester tester, {
  FakeTrashScenario scenario = FakeTrashScenario.normal,
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = ProviderContainer(overrides: [
    trashRepositoryProvider.overrideWithValue(FakeTrashRepository(scenario)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    key: UniqueKey(),
    container: container,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const Scaffold(body: TrashPage()),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return container;
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeTrashScenario s, bool offline, WorkspaceRole role})>{
    'default': (s: FakeTrashScenario.normal, offline: false, role: WorkspaceRole.owner),
    'offline': (s: FakeTrashScenario.normal, offline: true, role: WorkspaceRole.owner),
    'viewer': (s: FakeTrashScenario.normal, offline: false, role: WorkspaceRole.viewer),
    'editor': (s: FakeTrashScenario.normal, offline: false, role: WorkspaceRole.editor),
    'empty': (s: FakeTrashScenario.empty, offline: false, role: WorkspaceRole.owner),
    'loading': (s: FakeTrashScenario.loading, offline: false, role: WorkspaceRole.owner),
    'error': (s: FakeTrashScenario.error, offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden trash ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/trash_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('trash ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ghi chú sắp hết hạn: còn 1 ngày hiện "Hết hạn ngày mai"', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(find.text('Ý tưởng logo bản nháp'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Hết hạn ngày mai'), findsOneWidget);
    expect(find.textContaining('(đã xóa)'), findsOneWidget, reason: 'chỉ ghi chú t4 có thư mục gốc đã bị xóa');
  });

  testWidgets('khôi phục một ghi chú: biến mất khỏi danh sách', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Khôi phục').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Retro sprint 11'), findsNothing);
    expect(find.text('Menu thử nghiệm quán mới'), findsOneWidget);
  });

  testWidgets('khôi phục tất cả: thùng rác trống', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Khôi phục tất cả'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Thùng rác trống'), findsOneWidget);
  });

  testWidgets('xóa vĩnh viễn: hỏi xác nhận, hủy thì giữ nguyên, đồng ý thì xóa', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Xóa vĩnh viễn').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Xóa vĩnh viễn “Retro sprint 11”?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Retro sprint 11'), findsOneWidget);
    await tester.tap(find.text('Xóa vĩnh viễn').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa vĩnh viễn').last);
    await tester.pumpAndSettle();
    expect(find.text('Retro sprint 11'), findsNothing);
  });

  testWidgets('ngoại tuyến: khôi phục được, xóa vĩnh viễn báo cần mạng và không hỏi', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — khôi phục được; xóa vĩnh viễn cần mạng'), findsOneWidget);
    await tester.tap(find.text('Xóa vĩnh viễn').first);
    await tester.pump();
    expect(find.text('Cần có mạng để xóa vĩnh viễn'), findsOneWidget);
    expect(find.textContaining('Không thể khôi phục sau khi xóa'), findsNothing);
    expect(find.text('Retro sprint 11'), findsOneWidget);
  });

  testWidgets('người chỉnh sửa khôi phục được nhưng không xóa vĩnh viễn; người xem không có nút nào', (tester) async {
    await pump(tester, role: WorkspaceRole.editor);
    expect(find.text('Khôi phục'), findsWidgets);
    expect(find.text('Xóa vĩnh viễn'), findsNothing);
    expect(find.textContaining('Dọn thùng rác'), findsNothing);
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Khôi phục'), findsNothing);
    expect(find.text('Khôi phục tất cả'), findsNothing);
    expect(find.text('Bạn chỉ có quyền xem: đọc được nhưng không khôi phục hay xóa.'), findsOneWidget);
  });

  testWidgets('lỗi: có thử lại; đang tải: khung xương', (tester) async {
    await pump(tester, scenario: FakeTrashScenario.error);
    expect(find.text('Chưa tải được thùng rác'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await pump(tester, scenario: FakeTrashScenario.loading);
    expect(find.text('Đang hiện dữ liệu đã lưu trên máy…'), findsOneWidget);
  });

  testWidgets('vùng chạm các nút ≥ 44dp ở mọi trạng thái', (tester) async {
    final handle = tester.ensureSemantics();
    for (final e in cases.entries) {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty, reason: e.key);
      for (final n in buttons) {
        if (n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: '${e.key}: ${n.label}');
      }
    }
    handle.dispose();
  });

  testWidgets('khôi phục hiện thông báo kèm nút Hoàn tác, bấm thì ghi chú trở lại', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Khôi phục').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Retro sprint 11'), findsNothing);
    await tester.pump(const Duration(milliseconds: 600)); // chờ SnackBar trượt vào hết
    expect(find.textContaining('Đã khôi phục về “Họp hằng tuần” cùng lịch sử phiên bản'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Retro sprint 11'), findsOneWidget);
  });

  testWidgets('thư mục cũ đã mất: thông báo nói rõ', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(find.text('Danh sách khách hàng Hà Nội'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Khôi phục').at(3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('danh sách chính (thư mục cũ đã mất)'), findsOneWidget);
  });

  testWidgets('repository lỗi: ghi chú ở lại và có thông báo lỗi', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FailingRestore();
    await tester.pumpWidget(ProviderScope(
      overrides: [trashRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: TrashPage())),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.tap(find.text('Khôi phục').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Retro sprint 11'), findsOneWidget);
    expect(find.text('Mất mạng'), findsOneWidget);
  });
}

class _FailingRestore extends FakeTrashRepository {
  @override
  Future<void> restore(String id) async => throw const TrashException('Mất mạng');
}

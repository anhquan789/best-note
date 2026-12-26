import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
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

Future<void> pump(
  WidgetTester tester, {
  FakeFoldersScenario scenario = FakeFoldersScenario.normal,
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      foldersRepositoryProvider.overrideWithValue(FakeFoldersRepository(scenario)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const Scaffold(body: FoldersPage()),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeFoldersScenario s, bool offline, WorkspaceRole role})>{
    'default': (s: FakeFoldersScenario.normal, offline: false, role: WorkspaceRole.owner),
    'offline': (s: FakeFoldersScenario.normal, offline: true, role: WorkspaceRole.owner),
    'viewer': (s: FakeFoldersScenario.normal, offline: false, role: WorkspaceRole.viewer),
    'empty': (s: FakeFoldersScenario.empty, offline: false, role: WorkspaceRole.owner),
    'empty-viewer': (s: FakeFoldersScenario.empty, offline: false, role: WorkspaceRole.viewer),
    'loading': (s: FakeFoldersScenario.loading, offline: false, role: WorkspaceRole.owner),
    'error': (s: FakeFoldersScenario.error, offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden folders ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/folders_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('folders ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hiện tổng số ghi chú và các thư mục theo thứ tự', (tester) async {
    await pump(tester);
    expect(find.text('Tất cả ghi chú'), findsOneWidget);
    final real = (await tester.runAsync(() => FakeNotesStore().loadNotes()))!.notes;
    expect(tester.widget<Text>(find.byKey(const Key('folders-all-count'))).data, '${real.length}', reason: 'đếm từ ghi chú, không cộng số mẫu (#624)');
    expect(tester.widget<Text>(find.byKey(const Key('folders-none-count'))).data, '${real.where((n) => n.folderId.isEmpty).length}');
    expect(find.text('Họp hằng tuần'), findsOneWidget);
    expect(find.text('Khách hàng'), findsOneWidget);
  });

  testWidgets('người xem: không có nút tạo và nút thao tác, có thông báo chỉ xem', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.bySemanticsLabel('Tạo thư mục'), findsNothing);
    expect(find.textContaining('Thao tác thư mục'), findsNothing);
    expect(find.text('Bạn chỉ có quyền xem thư mục.'), findsOneWidget);
  });

  testWidgets('tạo thư mục: tên rỗng báo lỗi, trùng báo lỗi, hợp lệ thì thêm vào cuối', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Tạo thư mục'));
    await tester.pumpAndSettle();
    expect(find.text('Thư mục mới'), findsOneWidget);
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(find.text('Hãy nhập tên thư mục'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'khách HÀNG');
    await tester.pump();
    expect(find.text('Đã có thư mục tên này'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Khách hàng Nhật');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('Khách hàng Nhật'), findsOneWidget);
  });

  testWidgets('đổi tên và màu qua menu thao tác', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Họp hằng tuần'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đổi tên và màu'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa thư mục'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Họp tuần');
    await tester.tap(find.text('Lưu'));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('Họp tuần'), findsOneWidget);
    expect(find.text('Họp hằng tuần'), findsNothing);
  });

  testWidgets('đưa xuống rồi hoàn tác trả lại thứ tự', (tester) async {
    await pump(tester);
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Họp hằng tuần'), lessThan(y('Ý tưởng sản phẩm')));
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Họp hằng tuần'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đưa xuống'));
    await tester.pumpAndSettle();
    expect(y('Họp hằng tuần'), greaterThan(y('Ý tưởng sản phẩm')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(y('Họp hằng tuần'), lessThan(y('Ý tưởng sản phẩm')));
  });

  testWidgets('đưa lên khi đã ở đầu: báo vị trí', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Họp hằng tuần'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đưa lên'));
    await tester.pumpAndSettle();
    expect(find.text('Đã ở vị trí đầu'), findsOneWidget);
  });

  testWidgets('xóa thư mục: hỏi cách xử lý ghi chú, hủy thì giữ, xóa thì mất', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Khách hàng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa thư mục').first);
    await tester.pumpAndSettle();
    expect(find.text('Xóa thư mục “Khách hàng”?'), findsOneWidget);
    expect(find.text('Chuyển ra ngoài'), findsOneWidget);
    expect(find.text('Chuyển vào thùng rác'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Khách hàng'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Khách hàng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa thư mục').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển vào thùng rác'));
    await tester.pump();
    await tester.tap(find.text('Xóa thư mục').last);
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('Khách hàng'), findsNothing);
  });

  testWidgets('ngoại tuyến: vẫn sửa được, có banner', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — thay đổi thư mục sẽ đồng bộ khi có mạng'), findsOneWidget);
    expect(find.bySemanticsLabel('Tạo thư mục'), findsOneWidget);
  });

  testWidgets('sheet tạo và hộp xóa ở 200% không tràn', (tester) async {
    await pump(tester, scale: 2);
    await tester.tap(find.bySemanticsLabel('Tạo thư mục'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Họp hằng tuần'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Xóa thư mục').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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
}

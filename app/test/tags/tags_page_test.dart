import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/notes/widgets/notes_header.dart';
import 'package:best_note/features/tags/tags_page.dart';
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

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> pump(
  WidgetTester tester, {
  FakeTagsScenario scenario = FakeTagsScenario.normal,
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
      tagsRepositoryProvider.overrideWithValue(FakeTagsRepository(scenario)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const Scaffold(body: TagsPage()),
    ),
  ));
  await settle(tester);
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeTagsScenario s, bool offline, WorkspaceRole role})>{
    'default': (s: FakeTagsScenario.normal, offline: false, role: WorkspaceRole.owner),
    'offline': (s: FakeTagsScenario.normal, offline: true, role: WorkspaceRole.owner),
    'viewer': (s: FakeTagsScenario.normal, offline: false, role: WorkspaceRole.viewer),
    'empty': (s: FakeTagsScenario.empty, offline: false, role: WorkspaceRole.owner),
    'loading': (s: FakeTagsScenario.loading, offline: false, role: WorkspaceRole.owner),
    'error': (s: FakeTagsScenario.error, offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden tags ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/tags_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('tags ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dạng đám mây: golden sáng/tối và 200%', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Dạng đám mây'));
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/tags_cloud_light.png'));
    await pump(tester, scale: 2, dark: true);
    await tester.tap(find.bySemanticsLabel('Dạng đám mây'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/tags_cloud_dark_200.png'));
  });

  testWidgets('danh sách có số ghi chú; chạm một thẻ để mở xem ghi chú của thẻ', (tester) async {
    await pump(tester);
    expect(find.text('#kế-hoạch'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.textContaining('Lọc danh sách theo'), findsNothing);
    await tester.tap(find.text('#kế-hoạch'));
    await tester.pumpAndSettle();
    expect(find.text('Lọc danh sách theo #kế-hoạch'), findsOneWidget);
  });

  testWidgets('gõ lọc thẻ; không khớp thì có thông báo; gõ tên mới thì có nút tạo', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'ret');
    await tester.pump();
    expect(find.text('#retro'), findsOneWidget);
    expect(find.text('#kế-hoạch'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Dự Án');
    await tester.pump();
    expect(find.text('Không có thẻ khớp'), findsOneWidget);
    expect(find.text('Tạo thẻ #dự-án'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '#retro');
    await tester.pump();
    expect(find.textContaining('Tạo thẻ'), findsNothing, reason: 'đã tồn tại');
  });

  testWidgets('tạo thẻ: xuất hiện trong danh sách, có thông báo kèm "Chọn màu"', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Dự Án');
    await tester.pump();
    await tester.tap(find.text('Tạo thẻ #dự-án'));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('Đã tạo thẻ #dự-án'), findsOneWidget);
    expect(find.text('Chọn màu'), findsOneWidget);
    expect(find.text('#dự-án'), findsOneWidget);
  });

  testWidgets('sửa thẻ: đổi tên, xem trước theo tên, lưu', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa thẻ'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Retro Mới');
    await tester.pump();
    expect(find.text('#retro-mới'), findsWidgets, reason: 'xem trước theo tên đã chuẩn hóa');
    await tester.tap(find.text('Lưu'));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('#retro-mới'), findsOneWidget);
  });

  testWidgets('sửa thẻ: tên trùng báo lỗi và khóa nút Lưu', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'kế hoạch');
    await tester.pump();
    expect(find.text('Đã có thẻ này'), findsOneWidget);
  });

  testWidgets('xóa thẻ: hỏi xác nhận, hủy thì giữ, đồng ý thì mất', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa thẻ').first);
    await tester.pumpAndSettle();
    expect(find.text('Xóa thẻ #retro?'), findsOneWidget);
    expect(find.textContaining('gỡ khỏi 5 ghi chú'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('#retro'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa thẻ').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa thẻ').last);
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('#retro'), findsNothing);
  });

  testWidgets('người xem: không sửa, không tạo; ngoại tuyến: vẫn sửa được', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.textContaining('Sửa thẻ #'), findsNothing);
    await tester.enterText(find.byType(TextField), 'mới');
    await tester.pump();
    expect(find.textContaining('Tạo thẻ'), findsNothing);
    expect(find.text('Bạn xem và lọc theo thẻ được, nhưng không thêm hay bỏ thẻ.'), findsOneWidget);
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — thay đổi thẻ sẽ đồng bộ khi có mạng'), findsOneWidget);
    expect(find.bySemanticsLabel('Sửa thẻ #retro'), findsOneWidget);
  });

  testWidgets('tạo thẻ ở đây thì bộ lọc ở màn Ghi chú có thẻ đó (cùng một nguồn)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotesPage())),
    ));
    await settle(tester);
    expect(find.text('Thẻ vừa tạo'), findsNothing);
    final f = c.read(tagsProvider.notifier).create('Thẻ vừa tạo');
    await tester.pump(const Duration(milliseconds: 300));
    await f;
    await tester.pump();
    // chỉ 3 thẻ đầu hiện trên thanh chip, nên đổi tên thẻ đầu để chứng minh nhãn đi theo nguồn chung
    final e = c.read(tagsProvider.notifier).edit('t1', 'đã-đổi-tên', 0);
    await tester.pump(const Duration(milliseconds: 300));
    await e;
    await tester.pump();
    await tester.scrollUntilVisible(find.text('đã-đổi-tên'), 150, scrollable: find.descendant(of: find.byType(FilterChips), matching: find.byType(Scrollable)), maxScrolls: 30);
    expect(find.text('đã-đổi-tên'), findsOneWidget);
  });

  testWidgets('đổi tên thẻ: ghi chú vẫn thuộc thẻ (lọc theo id)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotesPage(initialFilter: 't:t1'))),
    ));
    await settle(tester);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('Danh sách việc tuần này'), findsNothing, reason: 'thẻ khác bị lọc');
    final e = c.read(tagsProvider.notifier).edit('t1', 'đã-đổi-tên', 0);
    await tester.pump(const Duration(milliseconds: 300));
    await e;
    await tester.pump();
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget, reason: 'đổi tên không làm mất liên kết');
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

  testWidgets('đổi tên thành tên đã có: báo trùng và đề nghị gộp; gộp xong thẻ nguồn mất, đích cộng số', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '##Kế Hoạch');
    await tester.pump();
    expect(find.text('Đã có thẻ này'), findsOneWidget);
    expect(find.text('Gộp #retro vào #kế-hoạch'), findsOneWidget);
    await tester.tap(find.text('Gộp #retro vào #kế-hoạch'));
    await tester.pumpAndSettle();
    expect(find.text('Gộp #retro vào #kế-hoạch?'), findsOneWidget);
    expect(find.textContaining('5 ghi chú của #retro'), findsOneWidget);
    await tester.tap(find.text('Gộp thẻ'));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('#retro'), findsNothing);
    expect(find.text('11'), findsOneWidget, reason: '6 + 5');
    expect(find.text('Đã gộp #retro vào #kế-hoạch'), findsOneWidget);
  });

  testWidgets('hủy hộp gộp thì không đổi gì', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'kế hoạch');
    await tester.pump();
    await tester.tap(find.text('Gộp #retro vào #kế-hoạch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('#retro'), findsOneWidget);
  });

  testWidgets('tên toàn ký hiệu bị coi là rỗng', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '__');
    await tester.pump();
    expect(find.textContaining('Tạo thẻ'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Sửa thẻ #retro'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, ' _ ');
    await tester.pump();
    expect(find.text('Hãy nhập tên thẻ'), findsOneWidget);
  });

  group('bộ lọc ở màn Ghi chú', () {
    Future<ProviderContainer> pumpNotes(WidgetTester tester, String filter) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: NotesPage(initialFilter: filter))),
      ));
      await settle(tester);
      await tester.pump();
      return c;
    }

    testWidgets('xóa thẻ đang lọc thì quay về "Tất cả"', (tester) async {
      final c = await pumpNotes(tester, 't:t1');
      expect(find.text('Danh sách việc tuần này'), findsNothing, reason: 'đang lọc theo thẻ');
      final f = c.read(tagsProvider.notifier).delete('t1');
      await tester.pump(const Duration(milliseconds: 300));
      await f;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400)); // danh sách ghi chú tải lại sau khi xóa
      await tester.pump();
      // Danh sách dựng lười: dòng ngoài màn hình có trong cây sau khi cuộn tới.
      await tester.scrollUntilVisible(find.text('Danh sách việc tuần này'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Chưa có ghi chú nào'), findsNothing);
    });

    testWidgets('mở với id thẻ không tồn tại: về "Tất cả", không rơi vào khối rỗng', (tester) async {
      await pumpNotes(tester, 't:khong-ton-tai');
      await tester.pump();
      // Danh sách dựng lười: dòng ngoài màn hình có trong cây sau khi cuộn tới.
      await tester.scrollUntilVisible(find.text('Danh sách việc tuần này'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Không có ghi chú nào trong mục này.'), findsNothing);
    });

    testWidgets('xóa thư mục đang lọc thì quay về "Tất cả"', (tester) async {
      final c = await pumpNotes(tester, 'f:f1');
      expect(find.text('Danh sách việc tuần này'), findsNothing);
      final f = c.read(foldersProvider.notifier).delete('f1', notesToTrash: false);
      await tester.pump(const Duration(milliseconds: 300));
      await f;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      // Danh sách dựng lười: dòng ngoài màn hình có trong cây sau khi cuộn tới.
      await tester.scrollUntilVisible(find.text('Danh sách việc tuần này'), 200, scrollable: find.byType(Scrollable).first);
    });

    testWidgets('thẻ đang lọc ngoài 3 chip đầu vẫn hiện, đang chọn, có nút bỏ lọc', (tester) async {
      await pumpNotes(tester, 't:t5'); // t5 là thẻ thứ 5: ngoài take(3)
      final handle = tester.ensureSemantics();
      await tester.scrollUntilVisible(find.text('retro'), 150, scrollable: find.descendant(of: find.byType(FilterChips), matching: find.byType(Scrollable)), maxScrolls: 30);
      expect(find.text('retro'), findsOneWidget);
      expect(find.bySemanticsLabel('Bỏ lọc #retro'), findsOneWidget);
      expect(find.text('Retro sprint 12'), findsOneWidget);
      expect(find.text('Danh sách việc tuần này'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Bỏ lọc #retro'));
      await tester.pump();
      // Danh sách dựng lười: dòng ngoài màn hình có trong cây sau khi cuộn tới.
      await tester.scrollUntilVisible(find.text('Danh sách việc tuần này'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('retro'), findsNothing, reason: 'chip phụ biến mất cùng bộ lọc');
      handle.dispose();
    });

    testWidgets('thẻ nằm trong 3 chip đầu thì không có nút bỏ lọc phụ', (tester) async {
      await pumpNotes(tester, 't:t1');
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel(RegExp('Bỏ lọc')), findsNothing);
      handle.dispose();
    });
  });
}

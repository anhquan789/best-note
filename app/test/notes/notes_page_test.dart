import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/notes/widgets/notes_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';
import 'package:best_note/l10n/app_localizations.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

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

/// Dựng NotesPage rồi chờ dữ liệu giả (300 ms) tải xong, trừ kịch bản `loading`.
Future<void> pump(
  WidgetTester tester, {
  String scenario = '',
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
  SyncBlock? block,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      offlineProvider.overrideWith(() => _Offline(offline)),
      currentRoleProvider.overrideWith(() => _Role(role)),
      // Ngoại tuyến: xét trường hợp đồng bộ đang chạy (chưa chạy được thì viên ghi "Chỉ trên máy này").
      if (block != null || offline) syncBlockProvider.overrideWithValue(block ?? SyncBlock.none),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(body: NotesPage(scenario: scenario)),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

final skeleton = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Đang tải ghi chú');

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({String scenario, bool offline, WorkspaceRole role})>{
    'default': (scenario: '', offline: false, role: WorkspaceRole.owner),
    'offline': (scenario: '', offline: true, role: WorkspaceRole.owner),
    'loading': (scenario: 'loading', offline: false, role: WorkspaceRole.owner),
    'empty': (scenario: 'empty', offline: false, role: WorkspaceRole.owner),
    'empty-viewer': (scenario: 'empty', offline: false, role: WorkspaceRole.viewer),
    'error': (scenario: 'error', offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden notes ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.scenario, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/notes_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('notes ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.scenario, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scenario in ['loading', 'error']) {
    for (final offline in [false, true]) {
      testWidgets('$scenario ${offline ? 'ngoại tuyến' : 'có mạng'}: không khẳng định đã đồng bộ, không đếm 0 ghi chú (#621)', (tester) async {
        await pump(tester, scenario: scenario, offline: offline);
        expect(find.byType(SyncRow), findsNothing);
        expect(find.text(vi.notesSynced), findsNothing);
        expect(find.text(vi.notesCount(0)), findsNothing);
      });
    }
  }

  testWidgets('tải xong: hiện ghi chú đã ghim và nút tạo cho người chỉnh sửa', (tester) async {
    await pump(tester);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.bySemanticsLabel('Tạo ghi chú'), findsOneWidget);
  });

  testWidgets('người xem: không có nút tạo ghi chú', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.bySemanticsLabel('Tạo ghi chú'), findsNothing);
  });

  testWidgets('đang tải: khung xương, chưa có ghi chú thật', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, scenario: 'loading');
    expect(skeleton, findsOneWidget);
    expect(find.text(vi.connectivityFirstLaunchCaption), findsOneWidget, reason: 'chưa có dữ liệu đã lưu nên không nói "đang hiện dữ liệu đã lưu"');
    expect(find.text('Họp kế hoạch quý 4'), findsNothing);
    handle.dispose();
  });

  testWidgets('rỗng: người chỉnh sửa thấy nút tạo, người xem thấy lời giải thích', (tester) async {
    await pump(tester, scenario: 'empty');
    expect(find.text('Chưa có ghi chú nào'), findsOneWidget);
    expect(find.text('Tạo ghi chú'), findsOneWidget);
    await pump(tester, scenario: 'empty', role: WorkspaceRole.viewer);
    expect(find.text('Bạn chỉ có quyền xem nên chưa thể tạo ghi chú.'), findsOneWidget);
    expect(find.text('Tạo ghi chú'), findsNothing);
  });

  testWidgets('lỗi: hiện thông báo và nút thử lại gọi tải lại', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, scenario: 'error');
    expect(find.text('Chưa tải được ghi chú'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    expect(find.text('Đang thử lại…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(skeleton, findsOneWidget, reason: 'đang tải lại');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Chưa tải được ghi chú'), findsOneWidget, reason: 'kịch bản vẫn lỗi nên quay lại màn lỗi');
    handle.dispose();
  });

  testWidgets('ngoại tuyến: banner, nút Chi tiết và nhãn trên dòng đồng bộ', (tester) async {
    await pump(tester, offline: true, block: SyncBlock.none);
    expect(find.text('Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng'), findsOneWidget);
    expect(find.text('Ngoại tuyến'), findsOneWidget);
    expect(find.text('Đã đồng bộ'), findsNothing);
    expect(find.byKey(const Key('connectivity-offline')), findsOneWidget, reason: 'dùng biểu ngữ kết nối dùng chung');
    expect(find.byKey(const Key('connectivity-details')), findsOneWidget);
  });

  testWidgets('chạm tên không gian ở thanh trên mở bảng chuyển nhanh', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('workspace-chip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(vi.wsAdminSwitcherTitle), findsOneWidget);
    expect(find.byKey(const Key('ws-w2')), findsOneWidget);
  });

  testWidgets('chưa có dữ liệu (đang tải lần đầu): khung chờ, chờ lâu thì giải thích lần đầu mở', (tester) async {
    await pump(tester, scenario: 'loading');
    expect(skeleton, findsWidgets);
    expect(find.byKey(const Key('first-launch-note')), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('first-launch-note')), findsOneWidget);
  });

  testWidgets('vùng chạm các nút ≥ 44dp ở mọi trạng thái', (tester) async {
    final handle = tester.ensureSemantics();
    for (final e in cases.entries) {
      await pump(tester, scenario: e.value.scenario, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty, reason: e.key);
      for (final n in buttons) {
        // Nút bị cắt ở mép màn hình (cuộn dở) có chiều cao hiển thị nhỏ hơn thật; bỏ qua.
        final clipped = n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5;
        if (clipped) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: '${e.key}: ${n.label}');
      }
    }
    handle.dispose();
  });

  test('vai trò mặc định ít quyền nhất (viewer); chỉ debug/test mới nâng quyền', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    expect(c.read(currentRoleProvider).canEdit, isFalse);
  });

  group('thư mục dùng chung một nguồn với màn Thư mục', () {
    Future<ProviderContainer> pumpShared(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotesPage())),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      return c;
    }

    testWidgets('tạo thư mục ở nơi khác thì bộ lọc ở màn Ghi chú có thư mục đó', (tester) async {
      final c = await pumpShared(tester);
      expect(find.text('Họp hằng tuần'), findsWidgets);
      final f = c.read(foldersProvider.notifier).create('Thư mục vừa tạo', 3);
      await tester.pump(const Duration(milliseconds: 300)); // repository giả dùng Future.delayed: phải bơm đồng hồ trước khi await
      await f;
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Thư mục vừa tạo'), 150, scrollable: find.descendant(of: find.byType(FilterChips), matching: find.byType(Scrollable)), maxScrolls: 30);
      expect(find.text('Thư mục vừa tạo'), findsOneWidget);
    });

    testWidgets('đổi tên thư mục: ghi chú vẫn thuộc thư mục và hiện tên mới', (tester) async {
      final c = await pumpShared(tester);
      await tester.tap(find.text('Họp hằng tuần').first); // chip lọc theo id f1
      await tester.pump();
      expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
      expect(find.text('Khách hàng'), findsNothing, reason: 'ghi chú thư mục khác bị lọc');
      final f = c.read(foldersProvider.notifier).edit('f1', 'Họp tuần mới', 0);
      await tester.pump(const Duration(milliseconds: 300));
      await f;
      await tester.pump();
      expect(find.text('Họp kế hoạch quý 4'), findsOneWidget, reason: 'bộ lọc theo id, đổi tên không làm mất liên kết');
      expect(find.textContaining('Họp tuần mới'), findsWidgets);
      expect(find.text('Họp hằng tuần'), findsNothing);
    });

    testWidgets('xóa thư mục: ghi chú không còn hiện tên thư mục đã xóa', (tester) async {
      final c = await pumpShared(tester);
      final f = c.read(foldersProvider.notifier).delete('f1', notesToTrash: false);
      await tester.pump(const Duration(milliseconds: 300));
      await f;
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('· Họp hằng tuần'), findsNothing);
    });
  });
}

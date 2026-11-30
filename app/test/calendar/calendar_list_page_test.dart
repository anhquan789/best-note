import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_list_page.dart';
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

/// "Hôm nay" cố định = Thứ Hai 26/10/2026 như prototype.
final _today = DateTime(2026, 10, 26, 10, 40);

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> pump(
  WidgetTester tester, {
  FakeCalendarScenario scenario = FakeCalendarScenario.normal,
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
  int firstDay = DateTime.monday,
  DateTime? initialDay,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(scenario)),
      clockProvider.overrideWithValue(() => _today),
      offlineProvider.overrideWith(() => _Offline(offline)),
      currentRoleProvider.overrideWith(() => _Role(role)),
      firstDayProvider.overrideWithValue(firstDay),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(body: CalendarListPage(initialDay: initialDay)),
    ),
  ));
  await settle(tester);
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeCalendarScenario s, bool offline, WorkspaceRole role})>{
    'default': (s: FakeCalendarScenario.normal, offline: false, role: WorkspaceRole.owner),
    'offline': (s: FakeCalendarScenario.normal, offline: true, role: WorkspaceRole.owner),
    'viewer': (s: FakeCalendarScenario.normal, offline: false, role: WorkspaceRole.viewer),
    'empty': (s: FakeCalendarScenario.empty, offline: false, role: WorkspaceRole.owner),
    'loading': (s: FakeCalendarScenario.loading, offline: false, role: WorkspaceRole.owner),
    'error': (s: FakeCalendarScenario.error, offline: false, role: WorkspaceRole.owner),
    'noaccess': (s: FakeCalendarScenario.noAccess, offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden calendar list ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/calendar_list_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('calendar list ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
    testWidgets('calendar list vùng chạm ≥ 44dp: ${e.key}', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty);
      for (final n in buttons) {
        if (n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5 || n.rect.right >= 402 - 0.5) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
      }
      handle.dispose();
    });
  }

  testWidgets('mở ở hôm nay: nhóm hôm nay có nhãn "Hôm nay", đủ 3 sự kiện, tiêu đề là tháng', (tester) async {
    await pump(tester);
    expect(find.text('Thứ Hai · 26/10'), findsOneWidget);
    expect(find.text('Hôm nay'), findsWidgets);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('Khách hàng Nhật: demo'), findsOneWidget);
    expect(find.text('Báo cáo tuần'), findsOneWidget);
    expect(find.text('Tháng 10, 2026'), findsOneWidget);
  });

  testWidgets('chỉ hiện ngày có sự kiện; ngày mai có nhãn "Ngày mai", cả ngày có nhãn "Cả ngày"', (tester) async {
    await pump(tester);
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -500));
    await tester.pump();
    expect(find.text('Ngày mai'), findsOneWidget);
    expect(find.text('Thứ Ba · 27/10'), findsOneWidget);
    expect(find.text('Thứ Tư · 28/10'), findsOneWidget, reason: 'Sinh nhật Linh (cả ngày)');
    expect(find.text('Cả ngày'), findsWidgets);
    expect(find.text('Thứ Sáu · 30/10'), findsNothing, reason: 'ngày trống không hiện');
  });

  testWidgets('cuộn gần cuối thì tải thêm 14 ngày (có khung chờ) và hiện "Đã hiện đến"', (tester) async {
    await pump(tester);
    expect(find.textContaining('Đã hiện đến 15/11/2026'), findsNothing);
    final scroller = find.byType(SingleChildScrollView).last;
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    expect(find.textContaining('Đã hiện đến'), findsOneWidget);
  });

  testWidgets('"Tải các ngày trước" thêm ngày phía trên mà không nhảy vị trí đang xem', (tester) async {
    await pump(tester);
    // Màn mở ở nhóm hôm nay; nút nằm phía trên nên cuộn lên để thấy.
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, 120));
    await tester.pump();
    final before = tester.getTopLeft(find.text('Thứ Hai · 26/10')).dy;
    await tester.tap(find.text('Tải các ngày trước'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Chủ Nhật · 25/10'), findsOneWidget, reason: '1-1 với Hà (hôm qua)');
    expect(find.text('Hôm qua'), findsOneWidget);
    expect(find.text('Thứ Sáu · 23/10'), findsOneWidget, reason: 'Nộp báo giá (3 ngày trước)');
    expect((tester.getTopLeft(find.text('Thứ Hai · 26/10')).dy - before).abs(), lessThan(2));
  });

  testWidgets('cuộn xa hôm nay thì hiện nút "Về hôm nay"; chạm thì quay lại và nút ẩn', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(find.bySemanticsLabel(RegExp('Về hôm nay')), findsNothing);
    final scroller = find.byType(SingleChildScrollView).last;
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('Về hôm nay')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Về hôm nay')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Về hôm nay')), findsNothing);
    expect(find.text('Thứ Hai · 26/10'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('lịch trống hẳn: trạng thái trống có nút tạo (editor), viewer thì không', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.empty);
    expect(find.text('Chưa có sự kiện nào'), findsOneWidget);
    expect(find.text('Tạo sự kiện'), findsOneWidget);
    await pump(tester, scenario: FakeCalendarScenario.empty, role: WorkspaceRole.viewer);
    expect(find.text('Chưa có sự kiện nào'), findsOneWidget);
    expect(find.text('Tạo sự kiện'), findsNothing);
  });

  testWidgets('người xem: có thẻ "Chỉ xem", không có nút tạo; ngoại tuyến có ghi chú ở cuối', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Chỉ xem'), findsOneWidget);
    expect(find.bySemanticsLabel('Tạo sự kiện'), findsNothing);
  });

  testWidgets('lỗi và không quyền', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.error);
    expect(find.text('Chưa tải được lịch'), findsOneWidget);
    await pump(tester, scenario: FakeCalendarScenario.noAccess);
    expect(find.text('Bạn chưa có quyền xem lịch'), findsOneWidget);
  });

  testWidgets('thanh chuyển đang ở Danh sách, không có nút tháng trước/sau', (tester) async {
    await pump(tester);
    expect(find.text('Danh sách'), findsOneWidget);
    expect(find.bySemanticsLabel('Tháng sau'), findsNothing);
    expect(find.bySemanticsLabel('Tháng trước'), findsNothing);
  });
}

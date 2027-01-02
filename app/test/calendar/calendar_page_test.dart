import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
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
      home: const Scaffold(body: CalendarPage()),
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
      testWidgets('golden calendar ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/calendar_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('calendar ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mở đúng tháng hiện tại, hôm nay được chọn và hiện sự kiện của hôm nay', (tester) async {
    await pump(tester);
    expect(find.text('Tháng 10, 2026'), findsOneWidget);
    expect(find.text('Thứ Hai, 26/10 · 3 sự kiện'), findsOneWidget);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('09:00 – 10:30'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);
  });

  testWidgets('chạm số ngày 28: xem trước ngày 28, hiện "Cả ngày" của Sinh nhật Linh', (tester) async {
    await pump(tester);
    await tester.tap(find.text('28').last);
    await tester.pump();
    expect(find.text('Thứ Tư, 28/10 · 1 sự kiện'), findsOneWidget);
    expect(find.text('Sinh nhật Linh'), findsOneWidget);
    expect(find.text('Cả ngày'), findsOneWidget);
  });

  testWidgets('ngày không có sự kiện: thông báo; lịch trống hẳn: gợi ý tạo sự kiện đầu tiên', (tester) async {
    await pump(tester);
    await tester.tap(find.text('30').last);
    await tester.pump();
    expect(find.text('Ngày này chưa có sự kiện.'), findsOneWidget);
  });

  testWidgets('lịch trống hẳn: gợi ý tạo sự kiện đầu tiên', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.empty);
    expect(find.text('Lịch còn trống — chạm “Thêm” để tạo sự kiện đầu tiên.'), findsOneWidget);
  });

  testWidgets('sự kiện cả ngày hai ngày hiện ở cả hai ngày', (tester) async {
    await pump(tester);
    await tester.tap(find.text('31').first);
    await tester.pump();
    expect(find.text('Hội thảo sản phẩm'), findsOneWidget);
    await tester.tap(find.text('1').last);
    await tester.pump();
    expect(find.text('Hội thảo sản phẩm'), findsOneWidget);
  });

  testWidgets('nút tháng sau / tháng trước đổi tiêu đề và ngày được chọn', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Tháng sau').first);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 11, 2026'), findsOneWidget);
    expect(find.textContaining('· Không có sự kiện'), findsWidgets, reason: 'ngày được chọn ở tháng 11 chưa có sự kiện trong dữ liệu mẫu');
    await tester.tap(find.bySemanticsLabel('Tháng trước').first);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 10, 2026'), findsOneWidget);
    expect(find.text('Thứ Hai, 26/10 · 3 sự kiện'), findsOneWidget, reason: 'về tháng hiện tại thì chọn hôm nay');
  });

  testWidgets('vuốt ngang đổi tháng', (tester) async {
    await pump(tester);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 11, 2026'), findsOneWidget);
  });

  testWidgets('"Hôm nay" quay về tháng và ngày hiện tại', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Tháng sau').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Tháng sau').first);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
    await tester.tap(find.text('Hôm nay'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 10, 2026'), findsOneWidget);
    expect(find.text('Thứ Hai, 26/10 · 3 sự kiện'), findsOneWidget);
  });

  testWidgets('tháng chưa tải về máy (xa hơn ±2 tháng): báo cần mạng, không hiện sự kiện', (tester) async {
    await pump(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.bySemanticsLabel('Tháng sau').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Tháng 2, 2027'), findsOneWidget);
    expect(find.text('Khoảng thời gian này chưa được tải về máy. Cần mạng để xem.'), findsOneWidget);
    expect(find.text('Chưa có dữ liệu ngày này trên máy.'), findsOneWidget);
  });

  testWidgets('ngày đầu tuần là Chủ nhật: cột đầu là CN và lưới bắt đầu 27/9', (tester) async {
    await pump(tester, firstDay: DateTime.sunday);
    final cn = tester.getTopLeft(find.text('CN')).dx, t2 = tester.getTopLeft(find.text('T2')).dx;
    expect(cn, lessThan(t2));
    expect(tester.getTopLeft(find.text('27').first).dx, lessThan(tester.getTopLeft(find.text('28').first).dx));
    expect(find.text('Thứ Hai, 26/10 · 3 sự kiện'), findsOneWidget);
  });

  testWidgets('người xem: có thẻ "Chỉ xem", không có nút tạo và nút Thêm', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Chỉ xem'), findsOneWidget);
    expect(find.bySemanticsLabel('Tạo sự kiện'), findsNothing);
    expect(find.text('Thêm'), findsNothing);
  });

  testWidgets('người chỉnh sửa thấy nút tạo; bấm mở sheet tạo sự kiện nhanh', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Tạo sự kiện'));
    await tester.pumpAndSettle();
    expect(find.text('Sự kiện mới'), findsOneWidget);
  });


  testWidgets('ngoại tuyến: banner kèm "Chi tiết"', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — xem được sự kiện đã tải'), findsOneWidget);
    expect(find.text('Chi tiết'), findsOneWidget);
  });

  testWidgets('lỗi: có thử lại; không quyền: có giải thích; đang tải: khung chờ', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.error);
    expect(find.text('Chưa tải được lịch'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('không quyền xem lịch', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.noAccess);
    expect(find.text('Bạn chưa có quyền xem lịch'), findsOneWidget);
  });

  testWidgets('đang tải', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.loading);
    expect(find.text('Đang hiện dữ liệu đã lưu trên máy…'), findsOneWidget);
  });

  for (final e in cases.entries) {
    testWidgets('vùng chạm các nút ≥ 44dp: ${e.key}', (tester) async {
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
}

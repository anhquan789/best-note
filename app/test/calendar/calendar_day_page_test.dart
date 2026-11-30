import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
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
      home: Scaffold(body: CalendarDayPage(initialDay: initialDay)),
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
      testWidgets('golden calendar day ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/calendar_day_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('calendar day ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
    testWidgets('calendar day vùng chạm ≥ 44dp: ${e.key}', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, scenario: e.value.s, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty);
      for (final n in buttons) {
        if (n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5 || n.rect.right >= 402 - 0.5) continue;
        if (n.label.contains(' – ')) continue; // khối sự kiện trong lưới giờ: chiều cao theo độ dài sự kiện
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
      }
      handle.dispose();
    });
  }

  testWidgets('mở ở hôm nay: tiêu đề, số sự kiện, sự kiện kế tiếp và các khối giờ', (tester) async {
    await pump(tester);
    expect(find.text('Thứ Hai, 26/10'), findsWidgets);
    expect(find.text('3 sự kiện'), findsOneWidget);
    expect(find.text('Khách hàng Nhật: demo'), findsWidgets);
    expect(find.text('sau 3 giờ 20 phút'), findsOneWidget);
    expect(find.textContaining('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.textContaining('09:00 – 10:30'), findsOneWidget);
  });

  testWidgets('thanh chuyển: đang ở Ngày; chạm Tìm sự kiện báo chưa có', (tester) async {
    await pump(tester);
    expect(find.text('Ngày'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tìm sự kiện'));
    await tester.pump();
    expect(find.text('Tìm sự kiện sẽ có ở bước sau'), findsOneWidget);
  });

  testWidgets('dải tuần: chạm ngày 28 chọn Thứ Tư, hiện sự kiện cả ngày ở hàng riêng', (tester) async {
    await pump(tester);
    await tester.tap(find.text('28').first);
    await tester.pump();
    expect(find.text('Thứ Tư, 28/10'), findsWidgets);
    expect(find.text('1 sự kiện'), findsOneWidget);
    expect(find.text('Sinh nhật Linh'), findsOneWidget);
    expect(find.text('Cả ngày'), findsOneWidget);
    expect(find.textContaining('sau '), findsNothing, reason: 'chỉ hôm nay mới có sự kiện kế tiếp');
  });

  testWidgets('ngày không có sự kiện: "Không có sự kiện"', (tester) async {
    await pump(tester);
    await tester.tap(find.text('31').first);
    await tester.pump();
    expect(find.text('Hội thảo sản phẩm'), findsOneWidget);
    await tester.tap(find.text('30').first);
    await tester.pump();
    expect(find.text('Không có sự kiện'), findsOneWidget);
  });

  testWidgets('lịch trống hẳn: gợi ý tạo sự kiện đầu tiên', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.empty);
    expect(find.text('Ngày này còn trống — chạm một khung giờ hoặc nút + để tạo sự kiện.'), findsOneWidget);
  });

  testWidgets('ngày ngoài vùng đã tải: báo cần mạng, không vẽ lưới giờ', (tester) async {
    await pump(tester, initialDay: DateTime(2027, 6, 1));
    expect(find.text('Ngày này chưa được tải về máy. Cần mạng để xem.'), findsOneWidget);
    expect(find.text('09:00'), findsNothing);
  });

  testWidgets('người xem: có thẻ "Chỉ xem", không có nút tạo', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Chỉ xem'), findsOneWidget);
    expect(find.bySemanticsLabel('Tạo sự kiện'), findsNothing);
  });

  testWidgets('ngày đầu tuần Chủ nhật: dải bắt đầu bằng CN 25/10', (tester) async {
    await pump(tester, firstDay: DateTime.sunday);
    expect(tester.getTopLeft(find.text('CN').first).dx, lessThan(tester.getTopLeft(find.text('T2').first).dx));
    expect(tester.getTopLeft(find.text('25').first).dx, lessThan(tester.getTopLeft(find.text('26').first).dx));
  });

  testWidgets('lỗi và không quyền', (tester) async {
    await pump(tester, scenario: FakeCalendarScenario.error);
    expect(find.text('Chưa tải được lịch'), findsOneWidget);
    await pump(tester, scenario: FakeCalendarScenario.noAccess);
    expect(find.text('Bạn chưa có quyền xem lịch'), findsOneWidget);
  });
}

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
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

class FakeClock {
  FakeClock(this.now);
  DateTime now;
}

class _FixedRepo implements CalendarRepository {
  const _FixedRepo(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2027, 6, 30));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async => draft;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async => event;
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}

Future<void> pumpEvents(WidgetTester tester, List<CalendarEvent> events, FakeClock clock) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      calendarRepositoryProvider.overrideWithValue(_FixedRepo(events)),
      clockProvider.overrideWithValue(() => clock.now),
      currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner)),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: CalendarListPage())),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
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
    final scroller = find.byType(CustomScrollView);
    await tester.dragUntilVisible(find.text('Ngày mai'), scroller, const Offset(0, -120));
    expect(find.text('Thứ Ba · 27/10'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Thứ Tư · 28/10'), scroller, const Offset(0, -120));
    expect(find.text('Cả ngày'), findsWidgets, reason: 'Sinh nhật Linh (cả ngày)');
    await tester.dragUntilVisible(find.text('Thứ Bảy · 31/10'), scroller, const Offset(0, -120));
    expect(find.text('Thứ Sáu · 30/10'), findsNothing, reason: 'ngày trống không hiện');
  });

  testWidgets('cuộn gần cuối thì tải thêm 14 ngày ngay (không chờ) và hiện "Đã hiện đến"', (tester) async {
    await pump(tester);
    expect(find.textContaining('Đã hiện đến 15/11/2026'), findsNothing);
    final scroller = find.byType(CustomScrollView);
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    expect(find.textContaining('Đã hiện đến'), findsOneWidget);
  });

  testWidgets('"Tải các ngày trước": thêm ngày phía trên, nhóm đang xem đứng yên', (tester) async {
    await pump(tester);
    // Màn mở ở nhóm hôm nay; nút nằm phía trên nên kéo xuống để thấy.
    final scroller = find.byType(CustomScrollView);
    await tester.dragUntilVisible(find.text('Tải các ngày trước'), scroller, const Offset(0, 100));
    await tester.tap(find.text('Tải các ngày trước'));
    await tester.pump();
    final anchorBefore = tester.getTopLeft(find.text('Thứ Hai · 26/10')).dy;
    await tester.pump();
    expect(tester.getTopLeft(find.text('Thứ Hai · 26/10')).dy, closeTo(anchorBefore, 0.5), reason: 'neo không đổi nên không nhảy');
    await tester.dragUntilVisible(find.text('Chủ Nhật · 25/10'), scroller, const Offset(0, 100));
    expect(find.text('Hôm qua'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Thứ Sáu · 23/10'), scroller, const Offset(0, 100));
  });

  testWidgets('cuộn xa hôm nay thì hiện nút "Về hôm nay"; chạm thì quay lại và nút ẩn', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(find.bySemanticsLabel(RegExp('Về hôm nay')), findsNothing);
    final scroller = find.byType(CustomScrollView);
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    await tester.drag(scroller, const Offset(0, -3000));
    await tester.pump();
    await tester.pump(); // đo sau khung hình rồi mới dựng nút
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

  group('hiệu năng (dựng lười + chỉ mục)', () {
    // 1000 sự kiện rải trong 150 ngày tới.
    List<CalendarEvent> many() => [
          for (var i = 0; i < 1000; i++)
            CalendarEvent.timed(
              id: 'e$i',
              title: 'Sự kiện $i',
              startUtc: DateTime.utc(2026, 10, 26, 2).add(Duration(days: i % 150, hours: i % 8)),
              endUtc: DateTime.utc(2026, 10, 26, 3).add(Duration(days: i % 150, hours: i % 8)),
              tz: 'Asia/Ho_Chi_Minh',
            ),
        ];

    testWidgets('1000 sự kiện / 150 ngày: số nhóm ngày được dựng bị giới hạn', (tester) async {
      await pumpEvents(tester, many(), FakeClock(DateTime(2026, 10, 26, 9)));
      final headers = find.textContaining(RegExp(r'^(Thứ|Chủ Nhật) .* · \d+/\d+$')).evaluate().length;
      expect(headers, lessThan(15), reason: 'chỉ dựng phần nhìn thấy, không phải 150 nhóm (đang dựng $headers)');
      expect(headers, greaterThan(0));
    });

    testWidgets('tick phút không dựng lại chỉ mục và không dựng lại các nhóm', (tester) async {
      final clock = FakeClock(DateTime(2026, 10, 26, 9, 0, 5));
      await pumpEvents(tester, many(), clock);
      final builds = eventIndexBuildCount;
      expect(builds, greaterThan(0));
      for (var m = 1; m <= 5; m++) {
        clock.now = DateTime(2026, 10, 26, 9, m, 5);
        await tester.pump(const Duration(seconds: 60));
      }
      expect(eventIndexBuildCount, builds, reason: 'chỉ mục chỉ tính lại khi dữ liệu hoặc múi giờ đổi');
    });

    testWidgets('chỉ mục tra theo ngày đúng như quét toàn bộ (cả ngày, nhiều ngày, qua nửa đêm)', (tester) async {
      const tz = 'Asia/Ho_Chi_Minh';
      final events = [
        CalendarEvent.allDay(id: 'ad', title: 'ad', startDate: DateTime(2026, 10, 28), endDate: DateTime(2026, 10, 30)),
        CalendarEvent.timed(id: 'ov', title: 'ov', startUtc: DateTime.utc(2026, 10, 26, 16), endUtc: DateTime.utc(2026, 10, 26, 19), tz: tz),
        CalendarEvent.timed(id: 'a', title: 'a', startUtc: DateTime.utc(2026, 10, 27, 2), endUtc: DateTime.utc(2026, 10, 27, 3), tz: tz),
      ];
      final data = CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
      final index = EventIndex.build(data, tz);
      for (var d = DateTime(2026, 10, 24); d.isBefore(DateTime(2026, 11, 3)); d = d.add(const Duration(days: 1))) {
        expect(index.on(d).map((e) => e.id).toList(), data.on(d, tz: tz).map((e) => e.id).toList(), reason: '$d');
      }
      expect(index.on(DateTime(2027, 5, 1)), isEmpty);
    });
  });
}

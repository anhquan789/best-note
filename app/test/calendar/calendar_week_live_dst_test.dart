import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const ny = 'America/New_York';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class FakeClock {
  FakeClock(this.now);
  DateTime now;
}

class FixedRepo implements CalendarRepository {
  const FixedRepo(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 1, 1), to: DateTime(2026, 12, 31));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async => draft;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async => event;
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}


Future<void> pump(WidgetTester tester, FakeClock clock, List<CalendarEvent> events, {DateTime? initialDay, String tz = ny}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FixedRepo(events)),
      clockProvider.overrideWithValue(() => clock.now),
      viewerTzProvider.overrideWithValue(tz),
      currentRoleProvider.overrideWith(_Role.new),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: CalendarWeekPage(initialDay: initialDay))),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

CalendarEvent at(String id, DateTime wallStart, DateTime wallEnd) => CalendarEvent.timed(id: id, title: id, startUtc: utcFromWall(wallStart, ny), endUtc: utcFromWall(wallEnd, ny), tz: ny);

void main() {
  setUpAll(loadTestFonts);

  testWidgets('đường "bây giờ" của tuần di chuyển khi đồng hồ chạy', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 9, 0, 0));
    await pump(tester, clock, const [], tz: 'Asia/Ho_Chi_Minh');
    final y0 = tester.getTopLeft(find.byKey(const ValueKey('now-line'))).dy;
    clock.now = DateTime(2026, 10, 26, 10, 0);
    await tester.pump(const Duration(seconds: 61));
    expect(tester.getTopLeft(find.byKey(const ValueKey('now-line'))).dy - y0, closeTo(56, 1), reason: 'một giờ = một hàng giờ nén (56dp)');
  });

  testWidgets('qua nửa đêm: tuần theo "hôm nay" sang tuần mới; đang xem tuần khác thì giữ nguyên', (tester) async {
    final clock = FakeClock(DateTime(2026, 11, 1, 23, 59, 30)); // Chủ nhật, cuối tuần 26/10–1/11
    await pump(tester, clock, const [], tz: 'Asia/Ho_Chi_Minh');
    expect(find.text('26/10 – 1/11/2026'), findsOneWidget);
    clock.now = DateTime(2026, 11, 2, 0, 0, 10);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('2/11 – 8/11/2026'), findsOneWidget);
  });

  testWidgets('qua nửa đêm: đang xem tuần khác thì giữ nguyên tuần đó', (tester) async {
    final clock = FakeClock(DateTime(2026, 11, 1, 23, 59, 30));
    await pump(tester, clock, const [], initialDay: DateTime(2026, 11, 18), tz: 'Asia/Ho_Chi_Minh');
    expect(find.text('16/11 – 22/11/2026'), findsOneWidget);
    clock.now = DateTime(2026, 11, 2, 0, 0, 10);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('16/11 – 22/11/2026'), findsOneWidget);
  });

  // Hàng giờ nén: nhãn "03:00" nằm ở y = 3 * 56 trong lưới; khối sự kiện đặt theo giờ tường của người xem.
  double offsetFromLabel(WidgetTester tester, String label, String eventTitle) {
    final labelY = tester.getCenter(find.text(label)).dy;
    final eventTop = tester.getRect(find.bySemanticsLabel(RegExp('^$eventTitle,')).first).top;
    return eventTop - labelY;
  }

  testWidgets('tuần có 8/3/2026 (ngày 23 giờ): sự kiện 03:30 nằm nửa hàng dưới nhãn 03:00; cột Chủ nhật đúng', (tester) async {
    final handle = tester.ensureSemantics();
    final clock = FakeClock(DateTime(2026, 3, 8, 9, 0));
    await pump(tester, clock, [at('dst', DateTime(2026, 3, 8, 3, 30), DateTime(2026, 3, 8, 4, 30))], initialDay: DateTime(2026, 3, 8));
    expect(find.text('2/3 – 8/3/2026'), findsOneWidget);
    expect(offsetFromLabel(tester, '03:00', 'dst'), closeTo(28 + 1, 3));
    // sự kiện nằm trong cột Chủ nhật (cột cuối)
    final r = tester.getRect(find.bySemanticsLabel(RegExp('^dst,')).first);
    expect(r.center.dx, greaterThan(402 - 60));
    handle.dispose();
  });

  testWidgets('tuần có 1/11/2026 (ngày 25 giờ): hai sự kiện 01:30 EDT và EST cùng hàng, chia đôi cột', (tester) async {
    final handle = tester.ensureSemantics();
    final clock = FakeClock(DateTime(2026, 11, 1, 9, 0));
    final edt = CalendarEvent.timed(id: 'edt', title: 'edt', startUtc: DateTime.utc(2026, 11, 1, 5, 30), endUtc: DateTime.utc(2026, 11, 1, 6), tz: ny);
    final est = CalendarEvent.timed(id: 'est', title: 'est', startUtc: DateTime.utc(2026, 11, 1, 6, 30), endUtc: DateTime.utc(2026, 11, 1, 7), tz: ny);
    await pump(tester, clock, [edt, est], initialDay: DateTime(2026, 11, 1));
    expect(find.text('26/10 – 1/11/2026'), findsOneWidget);
    final a = tester.getRect(find.bySemanticsLabel(RegExp('^edt,')).first), b = tester.getRect(find.bySemanticsLabel(RegExp('^est,')).first);
    expect(a.top, closeTo(b.top, 0.5));
    expect((a.left - b.left).abs(), greaterThan(10), reason: 'chia hai cột');
    expect(a.width, closeTo(b.width, 0.5));
    handle.dispose();
  });
}

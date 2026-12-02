import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/features/calendar/widgets/hour_grid.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';
const hh = 64.0; // AppTokens.calHourH
const gw = 48.0; // AppTokens.calGutterW
final _monday = DateTime(2026, 10, 26);

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

typedef Created = List<(DateTime, int, int)>;

Future<Created> pumpGrid(WidgetTester tester, {List<DateTime>? days, List<List<CalendarEvent>>? events, bool enabled = true, bool dense = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final created = <(DateTime, int, int)>[];
  final ds = days ?? [_monday];
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(Brightness.light),
    home: Scaffold(
      body: HourGrid(
        controller: ScrollController(),
        days: ds,
        events: events ?? [for (final _ in ds) const <CalendarEvent>[]],
        tz: vn,
        labels: const CalendarLabels(Locale('vi')),
        today: DateTime(2026, 10, 20),
        nowMinutes: 0,
        dense: dense,
        detail: !dense,
        onCreateRange: enabled ? (d, s, e) => created.add((d, s, e)) : null,
      ),
    ),
  ));
  await tester.pump();
  return created;
}

Finder get _scrollFinder => find.descendant(of: find.byType(HourGrid), matching: find.byType(SingleChildScrollView));
Offset gridTop(WidgetTester tester) => tester.getTopLeft(_scrollFinder);

/// Điểm trên màn hình ứng với toạ độ NỘI DUNG (x, dy) của lưới, tính cả độ cuộn hiện tại; cuộn trước nếu điểm nằm ngoài vùng nhìn.
Future<Offset> at(WidgetTester tester, double x, double dy) async {
  final c = tester.widget<SingleChildScrollView>(_scrollFinder).controller!;
  final viewport = tester.getSize(_scrollFinder).height;
  if (dy < c.offset + 40 || dy > c.offset + viewport - 40) {
    c.jumpTo((dy - viewport / 2).clamp(0, c.position.maxScrollExtent));
    await tester.pump();
  }
  return gridTop(tester) + Offset(x, dy - c.offset);
}

/// Kéo giữ lâu từ (x, phút a) tới (x, phút b) của cột có tâm x, theo lưới giờ cao [h].
Future<TestGesture> longDrag(WidgetTester tester, {required double x, required double fromDy, required double toDy}) async {
  final g = await tester.startGesture(await at(tester, x, fromDy));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
  final c = tester.widget<SingleChildScrollView>(_scrollFinder).controller!;
  final top = gridTop(tester);
  await g.moveTo(Offset(x, top.dy + (fromDy + toDy) / 2 - c.offset));
  await tester.pump();
  await g.moveTo(Offset(x, top.dy + toDy - c.offset));
  await tester.pump();
  return g;
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
  });

  group('HourGrid: tạo bằng cách chạm hoặc kéo giữ lâu', () {
    testWidgets('chạm ô trống tạo sự kiện 60 phút từ giờ chạm (làm tròn 15 phút)', (tester) async {
      final created = await pumpGrid(tester);
      await tester.tapAt(await at(tester, 100, 10 * hh));
      await tester.pump();
      expect(created, [(_monday, 600, 660)]);
      await tester.tapAt(await at(tester, 100, 13.4 * hh)); // 13:24 → 13:30
      await tester.pump();
      expect(created.last, (_monday, 810, 870));
    });

    testWidgets('kéo giữ lâu từ 09:00 tới 10:30: khoảng 09:00–10:30; hiện khung xem trước khi kéo, mất khi thả', (tester) async {
      final created = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 100, 9 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, 100, 9.5 * hh));
      await tester.pump();
      await g.moveTo(await at(tester, 100, 10.5 * hh));
      await tester.pump();
      expect(find.byKey(const Key('create-ghost')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('create-ghost')), matching: find.textContaining('09:00')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('create-ghost')), matching: find.textContaining('10:30')), findsOneWidget);
      await g.up();
      await tester.pump();
      expect(created, [(_monday, 540, 630)]);
      expect(find.byKey(const Key('create-ghost')), findsNothing);
    });

    testWidgets('hệ điều hành hủy cử chỉ giữa chừng: khung xem trước biến mất và không tạo gì', (tester) async {
      final created = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 100, 9 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, 100, 10 * hh));
      await tester.pump();
      expect(find.byKey(const Key('create-ghost')), findsOneWidget);
      await g.cancel();
      await tester.pump();
      expect(find.byKey(const Key('create-ghost')), findsNothing);
      expect(created, isEmpty);
    });

    testWidgets('kéo ngược (từ dưới lên) vẫn ra khoảng đúng thứ tự', (tester) async {
      final created = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 100, 15 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, 100, 14 * hh));
      await tester.pump();
      await g.moveTo(await at(tester, 100, 13 * hh));
      await tester.pump();
      await g.up();
      await tester.pump();
      expect(created, [(_monday, 780, 900)]);
    });

    testWidgets('kéo xuống tận cuối ngày: kẹp ở 24:00, không tràn sang ngày sau', (tester) async {
      final created = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 100, 23 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, 100, 23.5 * hh));
      await tester.pump();
      await g.moveTo(await at(tester, 100, 24 * hh + 30));
      await tester.pump();
      await g.up();
      await tester.pump();
      expect(created.single.$3, 1440);
      expect(created.single.$2, 1380);
    });

    testWidgets('kéo rất ngắn (dưới 15 phút) vẫn dài tối thiểu 15 phút', (tester) async {
      final created = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 100, 9 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, 100, 9 * hh + 12));
      await tester.pump();
      await g.up();
      await tester.pump();
      expect(created.single.$3 - created.single.$2, greaterThanOrEqualTo(15));
    });

    testWidgets('lưới tuần: ngày lấy theo cột nơi bắt đầu kéo', (tester) async {
      final days = [for (var i = 0; i < 7; i++) DateTime(2026, 10, 26 + i)];
      final created = await pumpGrid(tester, days: days, dense: true);
      const dgw = 40.0, dhh = 56.0;
      final colW = (402 - dgw) / 7;
      for (final c in [0, 3, 6]) {
        await tester.tapAt(await at(tester, dgw + colW * c + colW / 2, 9 * dhh));
        await tester.pump();
        expect(created.last.$1, days[c], reason: 'cột $c');
        expect(created.last.$2, 540);
      }
    });

    testWidgets('chạm vào lề giờ (bên trái các cột) không tạo gì', (tester) async {
      final created = await pumpGrid(tester);
      await tester.tapAt(await at(tester, 20, 10 * hh));
      await tester.pump();
      expect(created, isEmpty);
    });

    testWidgets('chạm vào một khối sự kiện không tạo mới (khối nhận chạm)', (tester) async {
      final e = CalendarEvent.timed(id: 'x', title: 'Họp', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: vn); // 09:00–10:00
      final created = await pumpGrid(tester, events: [[e]]);
      await tester.tapAt(await at(tester, 150, 9.5 * hh));
      await tester.pump();
      expect(created, isEmpty);
    });

    testWidgets('không truyền onCreateRange (chỉ xem): chạm hay kéo đều không tạo và không có khung xem trước', (tester) async {
      final created = await pumpGrid(tester, enabled: false);
      await tester.tapAt(await at(tester, 100, 10 * hh));
      await tester.pump();
      final g = await tester.startGesture(await at(tester, 100, 9 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, 100, 10 * hh));
      await tester.pump();
      expect(find.byKey(const Key('create-ghost')), findsNothing);
      await g.up();
      expect(created, isEmpty);
    });

    testWidgets('lướt nhanh để cuộn (không giữ lâu) không tạo sự kiện', (tester) async {
      final created = await pumpGrid(tester);
      await tester.drag(find.descendant(of: find.byType(HourGrid), matching: find.byType(SingleChildScrollView)), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(created, isEmpty);
    });
  });

  group('trang Lịch ngày/tuần: kéo mở sheet tạo nhanh với khoảng giờ đã chọn', () {
    Future<void> pumpPage(WidgetTester tester, Widget page, {WorkspaceRole role = WorkspaceRole.owner}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(FakeCalendarScenario.empty)),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
          currentRoleProvider.overrideWith(() => _Role(role)),
        ],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: page)),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }

    testWidgets('ngày: kéo 09:00→10:30 mở sheet với "09:00 – 10:30"; Lưu tạo đúng sự kiện (giờ Việt Nam)', (tester) async {
      await pumpPage(tester, CalendarDayPage(initialDay: _monday));
      final g = await longDrag(tester, x: 150, fromDy: 9 * hh, toDy: 10.5 * hh);
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('Sự kiện mới'), findsOneWidget);
      expect(find.text('09:00 – 10:30'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Họp kéo thả');
      await tester.pump();
      await tester.tap(find.text('Lưu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(CalendarDayPage)));
      final e = container.read(calendarProvider).value!.events.singleWhere((x) => x.title == 'Họp kéo thả');
      expect(e.startUtc, DateTime.utc(2026, 10, 26, 2));
      expect(e.endUtc, DateTime.utc(2026, 10, 26, 3, 30));
    });

    testWidgets('ngày: chạm một ô trống mở sheet với khoảng 60 phút từ giờ chạm', (tester) async {
      await pumpPage(tester, CalendarDayPage(initialDay: _monday));
      await tester.tapAt(await at(tester, 150, 14 * hh));
      await tester.pumpAndSettle();
      expect(find.text('14:00 – 15:00'), findsOneWidget);
    });

    testWidgets('ngày: người chỉ xem kéo hay chạm đều không mở sheet', (tester) async {
      await pumpPage(tester, CalendarDayPage(initialDay: _monday), role: WorkspaceRole.viewer);
      final g = await longDrag(tester, x: 150, fromDy: 9 * hh, toDy: 10.5 * hh);
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('Sự kiện mới'), findsNothing);
      await tester.tapAt(await at(tester, 150, 14 * hh));
      await tester.pumpAndSettle();
      expect(find.text('Sự kiện mới'), findsNothing);
    });

    testWidgets('tuần: kéo ở cột thứ Tư mở sheet đúng ngày Thứ Tư, 28/10', (tester) async {
      await pumpPage(tester, CalendarWeekPage(initialDay: _monday));
      const dgw = 40.0, dhh = 56.0;
      final colW = (402 - dgw) / 7;
      final g = await tester.startGesture(await at(tester, dgw + colW * 2 + colW / 2, 9 * dhh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveTo(await at(tester, dgw + colW * 2 + colW / 2, 9.5 * dhh));
      await tester.pump();
      await g.moveTo(await at(tester, dgw + colW * 2 + colW / 2, 10 * dhh));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('Thứ Tư, 28/10'), findsOneWidget);
      expect(find.text('09:00 – 10:00'), findsOneWidget);
    });
  });
}

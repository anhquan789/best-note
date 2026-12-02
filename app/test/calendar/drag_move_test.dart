import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/widgets/hour_grid.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';
const hh = 64.0;
final _monday = DateTime(2026, 10, 26);

CalendarEvent ev({String id = 'x', int hour = 9, int minutes = 60, String? rrule}) => CalendarEvent.timed(id: id, title: 'Họp', startUtc: DateTime.utc(2026, 10, 26, hour - 7), endUtc: DateTime.utc(2026, 10, 26, hour - 7).add(Duration(minutes: minutes)), tz: vn, rrule: rrule);

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

typedef Changed = List<(String, DateTime, int, int)>;

Finder get _scroll => find.descendant(of: find.byType(HourGrid), matching: find.byType(SingleChildScrollView));

Future<Offset> at(WidgetTester tester, double x, double dy) async {
  final c = tester.widget<SingleChildScrollView>(_scroll).controller!;
  final viewport = tester.getSize(_scroll).height;
  if (dy < c.offset + 40 || dy > c.offset + viewport - 40) {
    c.jumpTo((dy - viewport / 2).clamp(0, c.position.maxScrollExtent));
    await tester.pump();
  }
  return tester.getTopLeft(_scroll) + Offset(x, dy - c.offset);
}

Future<Changed> pumpGrid(WidgetTester tester, {List<CalendarEvent>? events, bool enabled = true, List<DateTime>? days, bool dense = false, void Function(CalendarEvent)? onTap}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final changed = <(String, DateTime, int, int)>[];
  final ds = days ?? [_monday];
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(Brightness.light),
    home: Scaffold(
      body: HourGrid(
        controller: ScrollController(),
        days: ds,
        events: [for (var i = 0; i < ds.length; i++) i == (ds.length > 3 ? 2 : 0) ? (events ?? [ev()]) : const <CalendarEvent>[]],
        tz: vn,
        labels: const CalendarLabels(Locale('vi')),
        today: DateTime(2026, 10, 20),
        nowMinutes: 0,
        dense: dense,
        detail: !dense,
        onTapEvent: onTap,
        onChangeEvent: enabled ? (e, d, s, en) => changed.add((e.id, d, s, en)) : null,
      ),
    ),
  ));
  await tester.pump();
  return changed;
}

/// Giữ lâu tại (x, dyStart) rồi kéo thẳng đứng thêm [delta] điểm, thả tay.
Future<void> longDragBy(WidgetTester tester, {required double x, required double dy, required double delta, bool release = true}) async {
  final g = await tester.startGesture(await at(tester, x, dy));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
  await g.moveBy(Offset(0, delta / 2));
  await tester.pump();
  await g.moveBy(Offset(0, delta / 2));
  await tester.pump();
  if (release) {
    await g.up();
    await tester.pump();
  }
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
  });

  group('HourGrid: kéo để dời và đổi độ dài sự kiện', () {
    testWidgets('giữ lâu giữa khối rồi kéo xuống 1 giờ: dời 09:00–10:00 → 10:00–11:00; hiện khung xem trước khi kéo', (tester) async {
      final changed = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 150, 9.5 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveBy(const Offset(0, hh / 2));
      await tester.pump();
      await g.moveBy(const Offset(0, hh / 2));
      await tester.pump();
      expect(find.byKey(const Key('move-ghost')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('move-ghost')), matching: find.textContaining('10:00')), findsOneWidget);
      expect(changed, isEmpty, reason: 'chưa thả thì chưa đổi');
      await g.up();
      await tester.pump();
      expect(changed, [('x', _monday, 600, 660)]);
      expect(find.byKey(const Key('move-ghost')), findsNothing);
    });

    testWidgets('kéo lên quá đầu ngày: kẹp ở 00:00 giữ nguyên độ dài; kéo xuống quá cuối ngày: kẹp để kết thúc ở 24:00', (tester) async {
      final changed = await pumpGrid(tester);
      await longDragBy(tester, x: 150, dy: 9.5 * hh, delta: -12 * hh);
      expect(changed.last, ('x', _monday, 0, 60));
      final changed2 = await pumpGrid(tester);
      await longDragBy(tester, x: 150, dy: 9.5 * hh, delta: 20 * hh);
      expect(changed2.last, ('x', _monday, 1380, 1440));
    });

    testWidgets('bám lưới 15 phút: kéo 20 phút (≈21 điểm) → 09:15', (tester) async {
      final changed = await pumpGrid(tester);
      await longDragBy(tester, x: 150, dy: 9.5 * hh, delta: 21);
      expect(changed.single, ('x', _monday, 555, 615));
    });

    testWidgets('kéo về đúng chỗ cũ: không gọi đổi', (tester) async {
      final changed = await pumpGrid(tester);
      await longDragBy(tester, x: 150, dy: 9.5 * hh, delta: 2);
      expect(changed, isEmpty);
    });

    testWidgets('giữ lâu ở mép dưới khối rồi kéo xuống 30 phút: đổi độ dài 09:00–10:30 (giữ đầu)', (tester) async {
      final changed = await pumpGrid(tester);
      await longDragBy(tester, x: 150, dy: 10 * hh - 6, delta: hh / 2);
      expect(changed.single, ('x', _monday, 540, 630));
    });

    testWidgets('đổi độ dài tối thiểu 15 phút: kéo mép dưới lên quá đầu khối', (tester) async {
      final changed = await pumpGrid(tester);
      await longDragBy(tester, x: 150, dy: 10 * hh - 6, delta: -3 * hh);
      expect(changed.single, ('x', _monday, 540, 555));
    });

    testWidgets('sự kiện ngắn 15 phút: dời không bị kéo giãn thành 30 phút', (tester) async {
      final changed = await pumpGrid(tester, events: [ev(minutes: 15)]);
      await longDragBy(tester, x: 150, dy: 9 * hh + 8, delta: hh);
      expect(changed.single, ('x', _monday, 600, 615));
    });

    testWidgets('sự kiện dưới 15 phút (10 phút) khi dời được coi là 15 phút', (tester) async {
      final changed = await pumpGrid(tester, events: [ev(minutes: 10)]);
      await longDragBy(tester, x: 150, dy: 9 * hh + 6, delta: hh);
      expect(changed.single, ('x', _monday, 600, 615));
    });

    testWidgets('lưới tuần: dời trong đúng cột (ngày giữ nguyên)', (tester) async {
      final days = [for (var i = 0; i < 7; i++) DateTime(2026, 10, 26 + i)];
      final wed = CalendarEvent.timed(id: 'x', title: 'Họp', startUtc: DateTime.utc(2026, 10, 28, 2), endUtc: DateTime.utc(2026, 10, 28, 3), tz: vn);
      final changed = await pumpGrid(tester, days: days, dense: true, events: [wed]);
      const dgw = 40.0, dhh = 56.0;
      final colW = (402 - dgw) / 7;
      await longDragBy(tester, x: dgw + colW * 2 + colW / 2, dy: 9.5 * dhh, delta: dhh);
      expect(changed.single, ('x', days[2], 600, 660));
    });

    testWidgets('chạm khối vẫn mở chi tiết (không bị cử chỉ kéo nuốt)', (tester) async {
      CalendarEvent? tapped;
      await pumpGrid(tester, onTap: (e) => tapped = e);
      await tester.tapAt(await at(tester, 150, 9.5 * hh));
      await tester.pump();
      expect(tapped?.id, 'x');
    });

    testWidgets('chỉ xem (không truyền onChangeEvent): giữ lâu rồi kéo không đổi gì, không có khung xem trước', (tester) async {
      final changed = await pumpGrid(tester, enabled: false);
      final g = await tester.startGesture(await at(tester, 150, 9.5 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveBy(const Offset(0, hh));
      await tester.pump();
      expect(find.byKey(const Key('move-ghost')), findsNothing);
      await g.up();
      expect(changed, isEmpty);
    });

    testWidgets('hủy cử chỉ giữa chừng: khung xem trước biến mất, không đổi gì', (tester) async {
      final changed = await pumpGrid(tester);
      final g = await tester.startGesture(await at(tester, 150, 9.5 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveBy(const Offset(0, hh));
      await tester.pump();
      expect(find.byKey(const Key('move-ghost')), findsOneWidget);
      await g.cancel();
      await tester.pump();
      expect(find.byKey(const Key('move-ghost')), findsNothing);
      expect(changed, isEmpty);
    });

    testWidgets('sự kiện qua nửa đêm không kéo được (chỉ một phần nằm trong ngày)', (tester) async {
      final e = CalendarEvent.timed(id: 'n', title: 'Đêm', startUtc: DateTime.utc(2026, 10, 26, 15), endUtc: DateTime.utc(2026, 10, 26, 19), tz: vn); // 22:00 → 02:00 hôm sau
      final changed = await pumpGrid(tester, events: [e]);
      await longDragBy(tester, x: 150, dy: 22.5 * hh, delta: -hh);
      expect(changed, isEmpty);
    });
  });

  group('trang Lịch ngày: kéo sự kiện để lưu thay đổi', () {
    late FakeCalendarRepository repo;
    Future<ProviderContainer> pumpPage(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool failSave = false, List<CalendarEvent> seed = const []}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      repo = FakeCalendarRepository();
      for (final e in seed) {
        await tester.runAsync(() => repo.createEvent(e));
      }
      repo.failSave = failSave;
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          calendarRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
          currentRoleProvider.overrideWith(() => _Role(role)),
        ],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: CalendarDayPage(initialDay: _monday))),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      return ProviderScope.containerOf(tester.element(find.byType(CalendarDayPage)));
    }

    // e2 của dữ liệu mẫu: 14:00–15:00 hôm nay.
    testWidgets('kéo sự kiện thường xuống 1 giờ: lưu ngay, giờ mới 15:00–16:00 (giờ Việt Nam)', (tester) async {
      final c = await pumpPage(tester);
      await longDragBy(tester, x: 150, dy: 14.5 * hh, delta: hh);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final e = c.read(calendarProvider).value!.eventById('e2')!;
      expect(e.startUtc, DateTime.utc(2026, 10, 26, 8));
      expect(e.endUtc, DateTime.utc(2026, 10, 26, 9));
    });

    testWidgets('sự kiện lặp: hỏi phạm vi; "Chỉ sự kiện này" loại lần đó và tạo sự kiện đơn ở giờ mới', (tester) async {
      final series = CalendarEvent.timed(id: 'ser', title: 'Họp tuần', startUtc: DateTime.utc(2026, 10, 26, 11), endUtc: DateTime.utc(2026, 10, 26, 12), tz: vn, rrule: 'FREQ=WEEKLY;COUNT=6'); // 18:00 (không trùng dữ liệu mẫu)
      final c = await pumpPage(tester, seed: [series]);
      await longDragBy(tester, x: 150, dy: 18.5 * hh, delta: hh);
      await tester.pumpAndSettle();
      expect(find.text('Áp dụng thay đổi cho…'), findsOneWidget);
      await tester.tap(find.byKey(const Key('scope-save')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final data = c.read(calendarProvider).value!;
      expect(data.eventById('ser')!.exdates.map((d) => d.toUtc()), [DateTime.utc(2026, 10, 26, 11)]);
      final one = data.events.singleWhere((e) => e.id != 'ser' && e.title == 'Họp tuần' && !e.isRecurring);
      expect(one.startUtc, DateTime.utc(2026, 10, 26, 12));
    });

    testWidgets('sự kiện lặp: Hủy hộp thoại phạm vi thì không đổi gì', (tester) async {
      final series = CalendarEvent.timed(id: 'ser', title: 'Họp tuần', startUtc: DateTime.utc(2026, 10, 26, 11), endUtc: DateTime.utc(2026, 10, 26, 12), tz: vn, rrule: 'FREQ=WEEKLY;COUNT=6'); // 18:00 (không trùng dữ liệu mẫu)
      final c = await pumpPage(tester, seed: [series]);
      await longDragBy(tester, x: 150, dy: 18.5 * hh, delta: hh);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('scope-cancel')));
      await tester.pumpAndSettle();
      final data = c.read(calendarProvider).value!;
      expect(data.eventById('ser')!.exdates, isEmpty);
      expect(data.events.where((e) => e.id != 'ser' && e.title == 'Họp tuần'), isEmpty);
    });

    testWidgets('lỗi lưu: hiện thông báo và sự kiện về chỗ cũ', (tester) async {
      final c = await pumpPage(tester, failSave: true);
      await longDragBy(tester, x: 150, dy: 14.5 * hh, delta: hh);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.textContaining('Không lưu được'), findsOneWidget);
      expect(c.read(calendarProvider).value!.eventById('e2')!.startUtc, DateTime.utc(2026, 10, 26, 7));
    });

    testWidgets('người chỉ xem không kéo được (không có khung xem trước, không lưu)', (tester) async {
      final c = await pumpPage(tester, role: WorkspaceRole.viewer);
      final g = await tester.startGesture(await at(tester, 150, 14.5 * hh));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 60));
      await g.moveBy(const Offset(0, hh));
      await tester.pump();
      expect(find.byKey(const Key('move-ghost')), findsNothing);
      await g.up();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(c.read(calendarProvider).value!.eventById('e2')!.startUtc, DateTime.utc(2026, 10, 26, 7));
    });
  });
}

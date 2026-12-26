import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_date_page.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/features/settings/calendar_settings_page.dart';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q276: giờ làm việc (Cài đặt lịch) và nền khung giờ ở lịch Ngày/Tuần.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double contrast(Color a, Color b) => (math.max(_lum(a), _lum(b)) + 0.05) / (math.min(_lum(a), _lum(b)) + 0.05);

Color bandColor(AppTokens t) => t.primarySoft.withValues(alpha: AppTokens.workBandOpacity);

Future<ProviderContainer> boot(WidgetTester tester, Widget home, {Map<String, Object> saved = const {}, DateTime? now, String? tz, Brightness brightness = Brightness.light}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues(saved);
  final p = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(p),
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => now ?? DateTime(2026, 10, 26, 10, 40)),
      currentRoleProvider.overrideWith(_Owner.new),
      if (tz != null) viewerTzProvider.overrideWithValue(tz),
    ],
    child: MaterialApp(theme: buildTheme(brightness), home: Scaffold(body: home)),
  ));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  test('mặc định 9:00–18:00; đổi từng 30 phút, kết thúc luôn sau bắt đầu; lưu bền', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    ProviderContainer make() {
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(p)]);
      addTearDown(c.dispose);
      return c;
    }

    final c = make();
    final n = c.read(workingHoursProvider.notifier);
    expect(c.read(workingHoursProvider), const WorkingHours(540, 1080));
    n.setStart(510);
    n.setEnd(1020);
    expect(c.read(workingHoursProvider), const WorkingHours(510, 1020));
    n.setStart(1020); // bằng giờ kết thúc: không nhận
    n.setEnd(510);
    n.setStart(-30);
    n.setEnd(1470);
    n.setStart(515); // không tròn 30 phút
    expect(c.read(workingHoursProvider), const WorkingHours(510, 1020));
    n.setStart(0);
    n.setEnd(1440);
    await Future<void>.delayed(Duration.zero);
    expect(make().read(workingHoursProvider), const WorkingHours(0, 1440));
  });

  test('dữ liệu lưu hỏng về 9:00–18:00', () async {
    for (final Object bad in ['x', '', '1080-540', '540-540', '545-1080', '0-1470', '-30-600', '540', 5, true]) {
      SharedPreferences.setMockInitialValues({'pref.cal.workHours': bad});
      final p = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(p)]);
      addTearDown(c.dispose);
      expect(c.read(workingHoursProvider), const WorkingHours(540, 1080), reason: '$bad');
    }
  });

  testWidgets('cài đặt: nút tăng giảm có nhãn cho trình đọc màn hình và khóa khi chạm giới hạn', (tester) async {
    final semantics = tester.ensureSemantics();
    final c = await boot(tester, const CalendarSettingsPage(), saved: {'pref.cal.workHours': '540-600'});
    Finder b(String k) => find.byKey(Key('cal-work-$k'));
    await tester.ensureVisible(b('end-later'));
    for (final (key, label) in [('start-earlier', 'Bắt đầu sớm hơn 30 phút'), ('start-later', 'Bắt đầu muộn hơn 30 phút'), ('end-earlier', 'Kết thúc sớm hơn 30 phút'), ('end-later', 'Kết thúc muộn hơn 30 phút')]) {
      expect(tester.getSemantics(b(key)).label, label);
      expect(tester.getSize(b(key)).shortestSide, greaterThanOrEqualTo(AppTokens.touch));
    }
    await tester.tap(b('start-later'));
    await tester.pump();
    expect(c.read(workingHoursProvider), const WorkingHours(570, 600));
    await tester.tap(b('start-later')); // sẽ bằng giờ kết thúc: khóa
    await tester.tap(b('end-earlier'));
    await tester.pump();
    expect(c.read(workingHoursProvider), const WorkingHours(570, 600));
    await tester.tap(b('end-later'));
    await tester.pump();
    expect(c.read(workingHoursProvider), const WorkingHours(570, 630));
    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);
    expect(find.textContaining('đồng đội'), findsNothing);
    semantics.dispose();
    await close(tester);
  });

  Future<void> bandIs(WidgetTester tester, int columns, double start, double hours, double hourHeight) async {
    final bands = find.byWidgetPredicate((w) => w is Positioned && '${w.key}'.contains('work-band-'));
    expect(bands, findsNWidgets(columns));
    for (var i = 0; i < columns; i++) {
      final band = tester.widget<Positioned>(bands.at(i));
      expect((band.top, band.height), (start * hourHeight, hours * hourHeight));
      expect((band.child as ColoredBox).color, bandColor(AppTokens.light));
    }
  }

  testWidgets('lịch Ngày tô nền đúng khung giờ đã chọn', (tester) async {
    await boot(tester, const CalendarDayPage(), saved: {'pref.cal.workHours': '510-1050'});
    await bandIs(tester, 1, 8.5, 9, AppTokens.calHourH);
    await close(tester);
  });

  testWidgets('lịch Tuần tô cả bảy cột', (tester) async {
    await boot(tester, const CalendarWeekPage());
    await bandIs(tester, 7, 9, 9, AppTokens.calHourHDense);
    await close(tester);
  });

  testWidgets('giờ làm việc là giờ đồng hồ đang xem: múi giờ khác và ngày đổi giờ vẫn 9:00–18:00', (tester) async {
    for (final (tz, day) in [('Asia/Tokyo', DateTime(2026, 10, 26, 10)), ('America/New_York', DateTime(2026, 11, 1, 12)), ('America/New_York', DateTime(2027, 3, 14, 12))]) {
      await boot(tester, const CalendarDayPage(), tz: tz, now: day);
      await bandIs(tester, 1, 9, 9, AppTokens.calHourH);
      await close(tester);
    }
  });

  test('dải giờ làm việc nhạt: khác nền ngoài dải, chữ phụ trên dải vẫn đạt 4,5:1 (sáng và tối, cả tương phản cao)', () {
    for (final t in [AppTokens.light, AppTokens.dark, AppTokens.lightHighContrast, AppTokens.darkHighContrast]) {
      final inside = Color.alphaBlend(bandColor(t), t.bg);
      expect(contrast(inside, t.bg), greaterThan(1.03), reason: 'còn thấy ranh giới');
      expect(contrast(inside, t.bg), lessThan(contrast(t.primarySoft, t.bg)), reason: 'nhạt hơn primarySoft đặc');
      expect(contrast(t.ink3, inside), greaterThanOrEqualTo(4.5));
    }
    expect(File('../design/prototype/assets/css/tokens.css').readAsStringSync(), contains('--work-band-opacity: ${AppTokens.workBandOpacity};'));
  });

  // Nền hổ phách sáng ở cả hai chế độ: chữ trên đó phải là mực tối (onAccent), không phải ink (gần trắng ở chế độ tối).
  for (final (name, page) in <(String, Widget Function())>[
    ('lịch Ngày', () => const CalendarDayPage()),
    ('lịch Tuần', () => const CalendarWeekPage()),
    ('trang một ngày', () => InheritedGoRouter(goRouter: GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())]), child: CalendarDatePage(day: DateTime(2026, 10, 26)))),
  ]) {
    testWidgets('$name, chế độ tối: số ngày hôm nay dùng onAccent', (tester) async {
      await boot(tester, page(), brightness: Brightness.dark);
      final circle = find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).color == AppTokens.dark.accent && (w.decoration! as BoxDecoration).shape == BoxShape.circle);
      final number = find.descendant(of: circle, matching: find.text('26'));
      expect(number, findsOneWidget);
      expect(tester.widget<Text>(number).style!.color, AppTokens.dark.onAccent);
      await close(tester);
    });
  }

}

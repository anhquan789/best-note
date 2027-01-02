import 'dart:ui' show Tristate;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/calendar_dates.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/settings/calendar_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<ProviderContainer> make({Map<String, Object> saved = const {}}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  group('isoWeekNumber (ISO 8601)', () {
    test('các mốc đầu/cuối năm và tuần 53', () {
      final cases = <DateTime, int>{
        DateTime(2026, 1, 1): 1, // Thứ Năm
        DateTime(2025, 12, 29): 1, // Thứ Hai thuộc tuần 1 của 2026
        DateTime(2024, 12, 30): 1, // thuộc tuần 1 của 2025
        DateTime(2021, 1, 3): 53, // Chủ Nhật thuộc tuần 53 của 2020
        DateTime(2020, 12, 31): 53,
        DateTime(2026, 12, 31): 53, // 2026 có 53 tuần
        DateTime(2027, 1, 1): 53, // Thứ Sáu vẫn thuộc tuần 53 của 2026
        DateTime(2027, 1, 4): 1,
        DateTime(2024, 2, 29): 9, // năm nhuận
        DateTime(2026, 10, 26): 44,
        DateTime(2026, 9, 28): 40,
      };
      cases.forEach((d, w) => expect(isoWeekNumber(d), w, reason: '$d'));
    });

    test('mọi ngày trong cùng tuần Thứ Hai–Chủ Nhật có cùng số tuần; ngày giờ trong ngày không ảnh hưởng', () {
      for (var m = DateTime(2026, 12, 28); m.isBefore(DateTime(2027, 1, 4)); m = m.add(const Duration(days: 1))) {
        expect(isoWeekNumber(m), isoWeekNumber(DateTime(2026, 12, 28)), reason: '$m');
      }
      expect(isoWeekNumber(DateTime(2026, 10, 26, 23, 59)), 44);
    });
  });

  group('tùy chọn hiện số tuần', () {
    test('mặc định tắt; bật và lưu bền; giá trị lưu sai kiểu thì tắt', () async {
      final c = await make();
      expect(c.read(showWeekNumbersProvider), isFalse);
      c.read(showWeekNumbersProvider.notifier).set(true);
      expect(c.read(showWeekNumbersProvider), isTrue);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      expect(c2.read(showWeekNumbersProvider), isTrue);
      for (final bad in <Object>['true', 1, 'lạ']) {
        expect((await make(saved: {'pref.cal.weekNum': bad})).read(showWeekNumbersProvider), isFalse, reason: '$bad');
      }
    });

    testWidgets('công tắc trong Cài đặt lịch bật/tắt và báo trạng thái', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = await make();
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: CalendarSettingsPage())),
      ));
      await tester.pump();
      expect(find.byKey(const Key('cal-weeknum-switch')), findsOneWidget);
      expect(tester.widget<Switch>(find.byKey(const Key('cal-weeknum-switch'))).value, isFalse);
      await tester.ensureVisible(find.byKey(const Key('cal-weeknum-switch'))); // Q269 thêm mục phía trên nên hàng này nằm dưới màn
      await tester.pump();
      await tester.tap(find.byKey(const Key('cal-weeknum-switch')));
      await tester.pump();
      expect(c.read(showWeekNumbersProvider), isTrue);
      expect(tester.widget<Switch>(find.byKey(const Key('cal-weeknum-switch'))).value, isTrue);
      expect(tester.getSemantics(find.byKey(const Key('cal-weeknum-row'))).flagsCollection.isToggled, Tristate.isTrue);
    });
  });

  group('lịch tháng', () {
    Future<void> open(WidgetTester tester, {required bool on, int firstDay = DateTime.monday}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues(on ? {'pref.cal.weekNum': true} : {});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
          currentRoleProvider.overrideWith(_Owner.new),
          firstDayProvider.overrideWithValue(firstDay),
        ],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: CalendarPage())),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }

    testWidgets('tắt: không có cột số tuần', (tester) async {
      await open(tester, on: false);
      expect(find.byKey(const Key('month-weeknum-0')), findsNothing);
    });

    testWidgets('bật, tuần bắt đầu Thứ Hai: tháng 10/2026 hiện 40–45 theo từng hàng', (tester) async {
      await open(tester, on: true);
      for (var r = 0; r < 6; r++) {
        expect(tester.widget<Text>(find.byKey(Key('month-weeknum-$r'))).data, '${40 + r}', reason: 'hàng $r');
      }
    });

    testWidgets('bật, tuần bắt đầu Chủ Nhật: số tuần lấy theo ngày Thứ Năm của hàng, không lệch tuần', (tester) async {
      await open(tester, on: true, firstDay: DateTime.sunday);
      // Hàng 0 là Chủ Nhật 27/9 … Thứ Bảy 3/10; Thứ Năm 1/10 thuộc tuần 40.
      for (var r = 0; r < 6; r++) {
        expect(tester.widget<Text>(find.byKey(Key('month-weeknum-$r'))).data, '${40 + r}', reason: 'hàng $r');
      }
    });

    testWidgets('bật không làm tràn ở chữ 200%', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({'pref.cal.weekNum': true});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
          currentRoleProvider.overrideWith(_Owner.new),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: c!),
          home: const Scaffold(body: CalendarPage()),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    });
  });
}

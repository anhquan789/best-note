import 'dart:ui' show Locale, Tristate;

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/features/settings/region_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

DateTime t(int h, int m) => DateTime(2026, 12, 3, h, m);

Future<ProviderContainer> make({Map<String, Object> saved = const {}, LanguageChoice lang = LanguageChoice.vi}) async {
  SharedPreferences.setMockInitialValues({'pref.language': lang.name, ...saved});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  group('CalendarLabels.hm', () {
    test('mặc định 24 giờ, đệm số 0: 09:05, 00:00, 23:59', () {
      const l = CalendarLabels(Locale('vi'));
      expect([l.hm(t(9, 5)), l.hm(t(0, 0)), l.hm(t(23, 59))], ['09:05', '00:00', '23:59']);
    });

    test('12 giờ tiếng Việt: SA/CH; 0 giờ = 12:xx SA, 12 giờ = 12:xx CH', () {
      const l = CalendarLabels(Locale('vi'), use24h: false);
      expect([l.hm(t(0, 5)), l.hm(t(9, 5)), l.hm(t(12, 0)), l.hm(t(13, 30)), l.hm(t(23, 59))], ['12:05 SA', '9:05 SA', '12:00 CH', '1:30 CH', '11:59 CH']);
    });

    test('12 giờ English: AM/PM; 日本語: 午前/午後 đứng trước', () {
      const en = CalendarLabels(Locale('en'), use24h: false), ja = CalendarLabels(Locale('ja'), use24h: false);
      expect([en.hm(t(0, 5)), en.hm(t(12, 0)), en.hm(t(13, 30))], ['12:05 AM', '12:00 PM', '1:30 PM']);
      expect([ja.hm(t(0, 5)), ja.hm(t(12, 0)), ja.hm(t(13, 30))], ['午前12:05', '午後12:00', '午後1:30']);
    });

    test('ngôn ngữ lạ rơi về tiếng Việt (như các nhãn khác)', () {
      expect(const CalendarLabels(Locale('fr'), use24h: false).hm(t(13, 30)), '1:30 CH');
    });
  });

  group('định dạng giờ theo cài đặt vùng', () {
    test('mặc định "theo ngôn ngữ": tiếng Việt và 日本語 → 24 giờ; English → 12 giờ', () async {
      expect((await make()).read(timeFormatChoiceProvider), TimeFormatChoice.auto);
      expect((await make()).read(use24HourProvider), isTrue);
      expect((await make(lang: LanguageChoice.ja)).read(use24HourProvider), isTrue);
      expect((await make(lang: LanguageChoice.en)).read(use24HourProvider), isFalse);
    });

    test('chọn rõ thắng ngôn ngữ; lưu bền; giá trị hỏng/sai kiểu → theo ngôn ngữ', () async {
      final c = await make(lang: LanguageChoice.en);
      c.read(timeFormatChoiceProvider.notifier).set(TimeFormatChoice.h24);
      expect(c.read(use24HourProvider), isTrue);
      c.read(timeFormatChoiceProvider.notifier).set(TimeFormatChoice.h12);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      expect(c2.read(timeFormatChoiceProvider), TimeFormatChoice.h12);
      expect((await make(saved: {'pref.timeFormat': 'lạ'})).read(timeFormatChoiceProvider), TimeFormatChoice.auto);
      expect((await make(saved: {'pref.timeFormat': 12})).read(timeFormatChoiceProvider), TimeFormatChoice.auto);
    });

    test('calendarLabelsProvider phản ánh lựa chọn: mọi màn lịch dùng chung', () async {
      final c = await make();
      expect(c.read(calendarLabelsProvider).hm(t(13, 30)), '13:30');
      c.read(timeFormatChoiceProvider.notifier).set(TimeFormatChoice.h12);
      expect(c.read(calendarLabelsProvider).hm(t(13, 30)), '1:30 CH');
    });
  });

  group('RegionPage — định dạng giờ', () {
    Future<ProviderContainer> open(WidgetTester tester, {double scale = 1}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = await make();
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
          home: const Scaffold(body: RegionPage()),
        ),
      ));
      await tester.pump();
      return c;
    }

    testWidgets('ba lựa chọn; chạm là áp dụng; dòng ví dụ đổi theo; đang chọn có trạng thái selected', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await open(tester);
      for (final o in TimeFormatChoice.values) {
        await tester.scrollUntilVisible(find.byKey(Key('region-time-${o.name}')), 200, scrollable: find.byType(Scrollable).first);
      }
      String example() => tester.widget<Text>(find.byKey(const Key('region-time-example'))).data!;
      expect(tester.getSemantics(find.byKey(const Key('region-time-auto'))).flagsCollection.isSelected, Tristate.isTrue);
      expect(example(), contains('14:30'));
      await tester.tap(find.byKey(const Key('region-time-h12')));
      await tester.pump();
      expect(c.read(timeFormatChoiceProvider), TimeFormatChoice.h12);
      expect(example(), contains('2:30 CH'));
      expect(tester.getSemantics(find.byKey(const Key('region-time-h12'))).flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('nút đủ 44dp; 200% không tràn', (tester) async {
      await open(tester, scale: 2);
      expect(tester.takeException(), isNull);
      for (final o in TimeFormatChoice.values) {
        await tester.scrollUntilVisible(find.byKey(Key('region-time-${o.name}')), 200, scrollable: find.byType(Scrollable).first);
        expect(tester.getSize(find.byKey(Key('region-time-${o.name}'))).height, greaterThanOrEqualTo(44), reason: o.name);
      }
      expect(tester.takeException(), isNull);
    });
  });
}

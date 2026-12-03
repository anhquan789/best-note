import 'dart:ui' show Locale;

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/region_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<ProviderContainer> make({Map<String, Object> saved = const {}, LanguageChoice lang = LanguageChoice.vi}) async {
  SharedPreferences.setMockInitialValues({'pref.language': lang.name, ...saved});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), deviceLocaleProvider.overrideWithValue(const Locale('vi'))]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  group('ngày đầu tuần', () {
    test('mặc định là "theo ngôn ngữ": tiếng Việt → Thứ Hai; English/日本語 → Chủ Nhật', () async {
      expect((await make()).read(firstDayChoiceProvider), FirstDayChoice.auto);
      expect((await make()).read(firstDayProvider), DateTime.monday);
      expect((await make(lang: LanguageChoice.en)).read(firstDayProvider), DateTime.sunday);
      expect((await make(lang: LanguageChoice.ja)).read(firstDayProvider), DateTime.sunday);
    });

    test('chọn rõ ràng thắng ngôn ngữ: Thứ Hai / Chủ Nhật / Thứ Bảy', () async {
      final c = await make(lang: LanguageChoice.en);
      final n = c.read(firstDayChoiceProvider.notifier);
      n.set(FirstDayChoice.monday);
      expect(c.read(firstDayProvider), DateTime.monday);
      n.set(FirstDayChoice.saturday);
      expect(c.read(firstDayProvider), DateTime.saturday);
      n.set(FirstDayChoice.sunday);
      expect(c.read(firstDayProvider), DateTime.sunday);
      n.set(FirstDayChoice.auto);
      expect(c.read(firstDayProvider), DateTime.sunday, reason: 'auto theo English');
    });

    test('đổi ngôn ngữ khi đang "theo ngôn ngữ" thì ngày đầu tuần đổi theo', () async {
      final c = await make();
      expect(c.read(firstDayProvider), DateTime.monday);
      c.read(languageChoiceProvider.notifier).set(LanguageChoice.en);
      expect(c.read(firstDayProvider), DateTime.sunday);
    });

    test('lưu bền; giá trị hỏng/lạ thì về "theo ngôn ngữ"', () async {
      final c = await make();
      c.read(firstDayChoiceProvider.notifier).set(FirstDayChoice.saturday);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      expect(c2.read(firstDayChoiceProvider), FirstDayChoice.saturday);
      expect((await make(saved: {'pref.firstDay': 'lạ'})).read(firstDayChoiceProvider), FirstDayChoice.auto);
      expect((await make(saved: {'pref.firstDay': 7})).read(firstDayChoiceProvider), FirstDayChoice.auto);
    });
  });

  group('RegionPage', () {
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

    test('mục "Ngôn ngữ và khu vực" trong Cài đặt dẫn tới màn thật, không cần đăng nhập', () {
      final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'region');
      expect(item.route, '/settings/region');
      expect(item.needsAuth, isFalse);
    });

    testWidgets('bốn lựa chọn; chạm là áp dụng và lưu; lựa chọn đang chọn có trạng thái selected', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await open(tester);
      for (final o in FirstDayChoice.values) {
        expect(find.byKey(Key('region-firstday-${o.name}')), findsOneWidget, reason: o.name);
      }
      expect(tester.getSemantics(find.byKey(const Key('region-firstday-auto'))).flagsCollection.isSelected, Tristate.isTrue);
      await tester.tap(find.byKey(const Key('region-firstday-sunday')));
      await tester.pump();
      expect(c.read(firstDayChoiceProvider), FirstDayChoice.sunday);
      expect(tester.getSemantics(find.byKey(const Key('region-firstday-sunday'))).flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('xem trước: bảy ngày bắt đầu đúng từ ngày đầu tuần đã chọn', (tester) async {
      await open(tester);
      List<String> row() => [for (var i = 0; i < 7; i++) tester.widget<Text>(find.byKey(Key('region-dow-$i'))).data!];
      expect(row().first, 'T2');
      expect(row().last, 'CN');
      await tester.tap(find.byKey(const Key('region-firstday-saturday')));
      await tester.pump();
      expect(row().first, 'T7');
      expect(row().last, 'T6');
    });

    testWidgets('nút đủ 44dp; 200% không tràn', (tester) async {
      await open(tester, scale: 2);
      expect(tester.takeException(), isNull);
      for (final o in FirstDayChoice.values) {
        expect(tester.getSize(find.byKey(Key('region-firstday-${o.name}'))).height, greaterThanOrEqualTo(44), reason: o.name);
      }
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}

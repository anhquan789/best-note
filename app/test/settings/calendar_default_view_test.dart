import 'dart:ui' show Tristate;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/features/settings/calendar_settings_page.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<SharedPreferences> prefsWith(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  return SharedPreferences.getInstance();
}

/// Q142: kiểu xem mặc định của Lịch (Tháng / Tuần / Ngày / Danh sách), lưu cục bộ, mở đúng kiểu lần đầu mỗi lần vào app.
void main() {
  setUpAll(loadTestFonts);
  final l = AppLocalizationsVi();

  group('defaultCalendarViewProvider', () {
    Future<ProviderContainer> make(Map<String, Object> saved) async {
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(await prefsWith(saved))]);
      addTearDown(c.dispose);
      return c;
    }

    test('mặc định là Tháng (giữ như hiện tại)', () async => expect((await make({})).read(defaultCalendarViewProvider), CalendarViewKind.month));
    test('có đủ bốn kiểu và đường dẫn tương ứng', () {
      expect(CalendarViewKind.values.map((k) => k.route), ['/calendar', '/calendar/week', '/calendar/day', '/calendar/list']);
    });
    test('đặt thì đổi và lưu bền; giá trị lưu lạ thì về Tháng', () async {
      final c = await make({});
      c.read(defaultCalendarViewProvider.notifier).set(CalendarViewKind.list);
      expect(c.read(defaultCalendarViewProvider), CalendarViewKind.list);
      await Future<void>.delayed(Duration.zero);
      final again = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance())]);
      addTearDown(again.dispose);
      expect(again.read(defaultCalendarViewProvider), CalendarViewKind.list);
      for (final bad in <Object>['lạ', 3, '']) {
        expect((await make({'pref.cal.view': bad})).read(defaultCalendarViewProvider), CalendarViewKind.month, reason: '$bad');
      }
    });
    test('calendarOpenedProvider: chỉ lần đầu được "dùng"', () async {
      final c = await make({});
      expect(c.read(calendarOpenedProvider.notifier).take(), isTrue);
      expect(c.read(calendarOpenedProvider.notifier).take(), isFalse);
    });
  });

  group('màn Cài đặt lịch', () {
    Future<ProviderContainer> open(WidgetTester tester, {Map<String, Object> saved = const {}, double scale = 1, bool dark = false}) async {
      tester.view.physicalSize = const Size(402, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(await prefsWith(saved))]);
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildTheme(dark ? Brightness.dark : Brightness.light),
          builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
          home: const Scaffold(body: CalendarSettingsPage()),
        ),
      ));
      await tester.pump();
      return c;
    }

    testWidgets('hiện bốn ô, Tháng đang chọn; chọn ô khác thì lưu', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await open(tester);
      for (final k in ['month', 'week', 'day', 'list']) {
        expect(find.byKey(Key('cal-view-$k')), findsOneWidget);
      }
      expect(find.text(l.settingsCalView), findsOneWidget);
      expect(tester.getSemantics(find.byKey(const Key('cal-view-month'))).flagsCollection.isSelected, Tristate.isTrue);
      await tester.tap(find.byKey(const Key('cal-view-week')));
      await tester.pump();
      expect(c.read(defaultCalendarViewProvider), CalendarViewKind.week);
      expect(tester.getSemantics(find.byKey(const Key('cal-view-week'))).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.byKey(const Key('cal-view-month'))).flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });
    testWidgets('mỗi ô cao ít nhất 44, chữ 200% sáng/tối không tràn', (tester) async {
      for (final dark in [false, true]) {
        await open(tester, scale: 2, dark: dark);
        for (final k in ['month', 'week', 'day', 'list']) {
          expect(tester.getSize(find.byKey(Key('cal-view-$k'))).height, greaterThanOrEqualTo(44));
        }
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('lịch mở đúng kiểu đã chọn', () {
    Future<GoRouter> boot(WidgetTester tester, CalendarViewKind kind) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(initialLocation: '/calendar', routes: [
        GoRoute(path: '/calendar', builder: (_, _) => const Scaffold(body: CalendarPage()), routes: [
          for (final k in CalendarViewKind.values.skip(1)) GoRoute(path: k.name, builder: (_, _) => Scaffold(body: Text('view-${k.name}'))),
        ]),
        GoRoute(path: '/elsewhere', builder: (_, _) => const Scaffold(body: Text('elsewhere'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await prefsWith({'pref.cal.view': kind.name})),
          calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(FakeCalendarScenario.normal)),
          currentRoleProvider.overrideWith(_Role.new),
        ],
        child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light)),
      ));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      return router;
    }

    for (final k in CalendarViewKind.values.skip(1)) {
      testWidgets('đã chọn ${k.name}: /calendar lần đầu chuyển sang ${k.route}', (tester) async {
        await boot(tester, k);
        expect(find.text('view-${k.name}'), findsOneWidget);
      });
    }
    testWidgets('đã chọn Tháng (mặc định): ở lại lịch tháng', (tester) async {
      await boot(tester, CalendarViewKind.month);
      expect(find.byType(CalendarPage), findsOneWidget);
    });
    testWidgets('chỉ chuyển một lần: quay lại /calendar sau đó vẫn ở lịch tháng', (tester) async {
      final router = await boot(tester, CalendarViewKind.week);
      expect(find.text('view-week'), findsOneWidget);
      router.go('/elsewhere');
      await tester.pump(const Duration(milliseconds: 200));
      router.go('/calendar');
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(CalendarPage), findsOneWidget);
      expect(find.text('view-week'), findsNothing);
    });
  });
}

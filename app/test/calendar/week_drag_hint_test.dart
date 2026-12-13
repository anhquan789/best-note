import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/week_drag_hint.dart';
import 'package:best_note/features/calendar/calendar_week_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

final _today = DateTime(2026, 10, 26, 10, 40);

Future<ProviderContainer> pump(
  WidgetTester tester, {
  WorkspaceRole role = WorkspaceRole.owner,
  Map<String, Object> prefs = const {},
  Locale locale = const Locale('vi'),
  bool dark = false,
  double scale = 1,
  FakeCalendarScenario scenario = FakeCalendarScenario.normal,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final overrides = [
    sharedPreferencesProvider.overrideWithValue(sp),
    calendarRepositoryProvider.overrideWithValue(
      FakeCalendarRepository(scenario),
    ),
    clockProvider.overrideWithValue(() => _today),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: c!,
        ),
        home: const Scaffold(body: CalendarWeekPage()),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return ProviderScope.containerOf(
    tester.element(find.byType(CalendarWeekPage)),
  );
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('lần đầu: người sửa được thấy thẻ gợi ý kéo-để-tạo', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('week-drag-hint')), findsOneWidget);
    expect(find.textContaining('Kéo trên lưới'), findsOneWidget);
  });

  testWidgets('đóng thẻ: biến mất và nhớ qua lần mở lại (lưu trên máy)', (
    tester,
  ) async {
    final c = await pump(tester);
    await tester.tap(find.byKey(const Key('week-drag-hint-close')));
    await tester.pump();
    expect(find.byKey(const Key('week-drag-hint')), findsNothing);
    expect(c.read(scopedSettingsProvider).valueOf(defWeekDragHintSeen), true);
    final stored = (await SharedPreferences.getInstance()).getString(
      'pref.scoped',
    );
    await tester.pumpWidget(const SizedBox());
    await pump(tester, prefs: {'pref.scoped': stored!});
    expect(find.byKey(const Key('week-drag-hint')), findsNothing);
  });

  testWidgets('đã từng thấy: không hiện', (tester) async {
    final first = await pump(tester);
    first.read(scopedSettingsProvider.notifier).set(defWeekDragHintSeen, true);
    await tester.pump();
    expect(find.byKey(const Key('week-drag-hint')), findsNothing);
  });

  testWidgets('chạm lưới để tạo sự kiện cũng tắt thẻ (đã biết cách tạo)', (
    tester,
  ) async {
    final c = await pump(tester, scenario: FakeCalendarScenario.empty);
    await tester.tapAt(const Offset(200, 600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(c.read(scopedSettingsProvider).valueOf(defWeekDragHintSeen), true);
    expect(find.byKey(const Key('week-drag-hint')), findsNothing);
  });

  testWidgets('người xem/bình luận không tạo được nên không thấy thẻ', (
    tester,
  ) async {
    for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      final c = await pump(tester, role: r);
      expect(
        find.byKey(const Key('week-drag-hint')),
        findsNothing,
        reason: '$r',
      );
      expect(
        c.read(scopedSettingsProvider).valueOf(defWeekDragHintSeen),
        false,
        reason: 'không đánh dấu đã xem khi chưa từng hiện',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'chưa tải được tuần: không hiện thẻ (tránh chồng với thông báo)',
    (tester) async {
      await pump(tester, scenario: FakeCalendarScenario.error);
      expect(find.byKey(const Key('week-drag-hint')), findsNothing);
    },
  );

  testWidgets(
    'nút đóng ≥ 44dp và có nhãn cho trình đọc màn hình; thẻ là một vùng có nghĩa',
    (tester) async {
      final sem = tester.ensureSemantics();
      await pump(tester);
      final s = tester.getSize(find.byKey(const Key('week-drag-hint-close')));
      expect(s.width, greaterThanOrEqualTo(44));
      expect(s.height, greaterThanOrEqualTo(44));
      expect(find.bySemanticsLabel('Đóng gợi ý'), findsOneWidget);
      sem.dispose();
    },
  );

  for (final (loc, text, close) in [
    (const Locale('en'), 'Drag on the grid', 'Dismiss tip'),
    (const Locale('ja'), 'グリッドをドラッグ', 'ヒントを閉じる'),
  ]) {
    testWidgets('ngôn ngữ ${loc.languageCode}', (tester) async {
      final sem = tester.ensureSemantics();
      await pump(tester, locale: loc);
      expect(find.byKey(const Key('week-drag-hint')), findsOneWidget);
      if (text.isNotEmpty) {
        expect(find.textContaining(text), findsOneWidget);
        expect(find.bySemanticsLabel(close), findsOneWidget);
      }
      sem.dispose();
    });
  }

  testWidgets('tối và chữ 200%: không tràn', (tester) async {
    await pump(tester, dark: true, scale: 2);
    expect(find.byKey(const Key('week-drag-hint')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

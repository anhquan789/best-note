import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/calendar/calendar_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Repo implements CalendarRepository {
  _Repo(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

CalendarEvent timed(String id, int day, int hour, {int color = 0}) => CalendarEvent.timed(id: id, title: 'Sự kiện $id', startUtc: DateTime.utc(2026, 10, day, hour), endUtc: DateTime.utc(2026, 10, day, hour + 1), tz: vn, colorIndex: color);
CalendarEvent allDay(String id, int day, {int color = 0}) => CalendarEvent.allDay(id: id, title: 'Cả ngày $id', startDate: DateTime.utc(2026, 10, day), colorIndex: color);

// Tháng 10/2026: ngày 5 không có gì; 6 có 1; 7 có 3; 8 có 6; 9 chỉ có một sự kiện cả ngày; 12 có 2 + 1 cả ngày.
final _events = [
  timed('a', 6, 1),
  for (var i = 0; i < 3; i++) timed('b$i', 7, 1 + i),
  for (var i = 0; i < 6; i++) timed('c$i', 8, 1 + i),
  allDay('d', 9, color: 3),
  timed('e0', 12, 1),
  timed('e1', 12, 3),
  allDay('e2', 12, color: 5),
];

Future<void> pump(WidgetTester tester, {bool dark = false, double scale = 1, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(_Repo(_events)),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
      currentRoleProvider.overrideWith(_Role.new),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(lang),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      home: const Scaffold(body: CalendarPage()),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}


Finder k(String key) => find.byKey(Key(key));
Finder title(String t) => find.text(t);

/// Q131: dòng gợi ý của lịch tháng có cặp mũi tên nhỏ đổi tháng (theo prototype cal-month.html), cùng hành vi cặp lớn.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mũi tên nhỏ "sau" sang tháng 11, "trước" quay lại tháng 10', (tester) async {
    await pump(tester);
    expect(title('Tháng 10, 2026'), findsOneWidget);
    await tester.tap(k('hint-next'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(title('Tháng 11, 2026'), findsOneWidget);
    await tester.tap(k('hint-prev'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(title('Tháng 10, 2026'), findsOneWidget);
  });

  testWidgets('bấm "sau" hai lần sang tháng 12; ngày được chọn của tháng vẫn dùng được', (tester) async {
    await pump(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(k('hint-next'));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(title('Tháng 12, 2026'), findsOneWidget);
    expect(find.byKey(const Key('month-day-2026-12-05')), findsOneWidget);
  });

  testWidgets('Semantics: nút có nhãn "Tháng trước"/"Tháng sau" (vi, en, ja)', (tester) async {
    final sem = tester.ensureSemantics();
    for (final (lang, prev, next) in [('vi', 'Tháng trước', 'Tháng sau'), ('en', 'Previous month', 'Next month'), ('ja', '前の月', '次の月')]) {
      await pump(tester, lang: lang);
      expect(tester.getSemantics(k('hint-prev')).label, prev, reason: lang);
      expect(tester.getSemantics(k('hint-next')).label, next, reason: lang);
      await tester.pumpWidget(const SizedBox());
    }
    sem.dispose();
  });

  testWidgets('vùng chạm ≥ 44; tối và chữ 200% không tràn', (tester) async {
    await pump(tester, dark: true, scale: 2);
    for (final key in ['hint-prev', 'hint-next']) {
      final s = tester.getSize(k(key));
      expect(s.width, greaterThanOrEqualTo(44), reason: key);
      expect(s.height, greaterThanOrEqualTo(44), reason: key);
    }
    expect(tester.takeException(), isNull);
  });
}

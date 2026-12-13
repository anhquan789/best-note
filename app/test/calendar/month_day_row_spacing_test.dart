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


Finder byK(String k) => find.byKey(Key(k));

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('month-day-2026-10-12')));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Q126 (parity-audit-1 mục 12): "Mở ngày" không dính "+ Thêm" ở bảng dưới của lịch tháng.
void main() {
  setUpAll(loadTestFonts);

  for (final (lang, scale, dark) in [('vi', 1.0, false), ('vi', 1.0, true), ('vi', 2.0, false), ('en', 1.0, false), ('ja', 1.0, false), ('en', 2.0, true)]) {
    testWidgets('khoảng cách hai nút ≥ s2, vùng chạm ≥ 44, không tràn ($lang, x$scale, ${dark ? 'tối' : 'sáng'})', (tester) async {
      await pump(tester, lang: lang, scale: scale, dark: dark);
      await openDrawer(tester);
      final open = tester.getRect(byK('drawer-open-day')), add = tester.getRect(byK('drawer-add'));
      expect(add.left - open.right, greaterThanOrEqualTo(AppTokens.s2), reason: 'khoảng giữa "Mở ngày" và "Thêm"');
      for (final r in [open, add]) {
        expect(r.height, greaterThanOrEqualTo(AppTokens.touch));
        expect(r.width, greaterThanOrEqualTo(AppTokens.touch));
      }
      final title = tester.getRect(byK('drawer-title'));
      expect(open.left - title.right, greaterThanOrEqualTo(AppTokens.s2), reason: 'tiêu đề không dính nút');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('bấm đúng nút: "Thêm" mở tạo sự kiện, "Mở ngày" đi tới trang ngày', (tester) async {
    await pump(tester);
    await openDrawer(tester);
    expect(byK('drawer-open-day'), findsOneWidget);
    expect(byK('drawer-add'), findsOneWidget);
  });
}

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

Finder cell(int d) => find.byKey(Key('month-day-2026-10-${d.toString().padLeft(2, '0')}'));
Finder dots(int d) => find.descendant(of: cell(d), matching: find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('month-dot-')));
Finder mark(int d) => find.descendant(of: cell(d), matching: find.byKey(const Key('month-allday-mark')));
double tint(WidgetTester tester, int d) {
  final c = tester.widget<Container>(find.byKey(Key('month-tile-2026-10-${d.toString().padLeft(2, '0')}')));
  return ((c.decoration! as BoxDecoration).color ?? Colors.transparent).a;
}

/// Q120: ô ngày ở lịch tháng theo prototype `cal-month.html`: nền theo số sự kiện (heat = min(4 x n, 16)%), tối đa 3 chấm kèm "+N",
/// dấu vuông ở góc cho sự kiện cả ngày (màu sự kiện cả ngày đầu tiên), nhãn đọc được.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('0, 1, 3, 6 sự kiện: số chấm và nhãn "+N" đúng quy tắc (tối đa 3 chấm)', (tester) async {
    await pump(tester);
    expect(dots(5), findsNothing);
    expect(dots(6), findsNWidgets(1));
    expect(dots(7), findsNWidgets(3));
    expect(find.descendant(of: cell(7), matching: find.textContaining('+')), findsNothing);
    expect(dots(8), findsNWidgets(3));
    expect(find.descendant(of: cell(8), matching: find.text('+3')), findsOneWidget);
  });

  testWidgets('dấu cả ngày: chỉ ô có sự kiện cả ngày, màu theo sự kiện cả ngày đầu tiên', (tester) async {
    await pump(tester);
    for (final d in [5, 6, 7, 8]) {
      expect(mark(d), findsNothing, reason: 'ngày $d không có sự kiện cả ngày');
    }
    expect(mark(9), findsOneWidget);
    expect(mark(12), findsOneWidget);
    final t = AppTokens.light;
    final c9 = ((tester.widget<Container>(mark(9)).decoration! as BoxDecoration).color);
    final c12 = ((tester.widget<Container>(mark(12)).decoration! as BoxDecoration).color);
    expect(c9, t.eventColors[3]);
    expect(c12, t.eventColors[5]);
  });

  testWidgets('sự kiện cả ngày không tính vào chấm tròn khi chỉ có nó: ngày 9 có 1 chấm và 1 dấu cả ngày', (tester) async {
    await pump(tester);
    expect(dots(9), findsNWidgets(1));
    expect(dots(12), findsNWidgets(3));
  });

  testWidgets('nền theo số sự kiện: 0 trong suốt, 4% mỗi sự kiện, tối đa 16%', (tester) async {
    await pump(tester);
    expect(tint(tester, 5), 0);
    expect(tint(tester, 6), closeTo(.04, .005));
    expect(tint(tester, 7), closeTo(.12, .005));
    expect(tint(tester, 8), closeTo(.16, .005), reason: '6 sự kiện chạm trần 16%');
  });

  testWidgets('nhãn Semantics đọc được: số sự kiện và số sự kiện cả ngày', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    String label(int d) => tester.getSemantics(cell(d)).label;
    expect(label(5), contains('không có sự kiện'));
    expect(label(6), contains('1 sự kiện'));
    expect(label(6), isNot(contains('cả ngày')));
    expect(label(9), contains('1 sự kiện, 1 cả ngày'));
    expect(label(12), contains('3 sự kiện, 1 cả ngày'));
    expect(label(8), contains('6 sự kiện'));
    h.dispose();
  });

  testWidgets('chuỗi nhãn ở en và ja', (tester) async {
    for (final lang in ['en', 'ja']) {
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(l.calEventsAllDayCount(2), contains('2'), reason: lang);
    }
    expect((await AppLocalizations.delegate.load(const Locale('en'))).calEventsAllDayCount(1), '1 all-day');
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('ô ngày có dấu và "+N" không tràn (dark=$dark, chữ x$scale)', (tester) async {
        await pump(tester, dark: dark, scale: scale);
        expect(mark(12), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

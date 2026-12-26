import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/text_fold.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/search/note_bodies.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q309: đường gõ tìm trên kho lớn. Đếm số lần tính (không đo giờ): di con trỏ không lọc lại, đổi múi giờ của sự kiện chỉ một lần cho mỗi bộ
/// dữ liệu, toàn văn lớn được bỏ dấu sẵn ngoài luồng giao diện.
class _Repo implements CalendarRepository {
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(
        events: [CalendarEvent.timed(id: 'e1', title: 'Họp nhóm', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: 'Asia/Ho_Chi_Minh')],
        from: DateTime(2026, 8, 1),
        to: DateTime(2026, 12, 31),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, {required bool events}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [notesRepositoryProvider.overrideWithValue(FakeNotesRepository()), calendarRepositoryProvider.overrideWithValue(_Repo())],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(body: SearchPage(initialEvents: events)),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _type(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _moveCursor(WidgetTester tester) async {
  tester.widget<TextField>(find.byType(TextField)).controller!.selection = const TextSelection.collapsed(offset: 0);
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('ghi chú: di con trỏ không lọc lại, gõ thêm thì lọc lại', (tester) async {
    await _pump(tester, events: false);
    await _type(tester, 'h');
    final runs = noteSearchRuns;
    await _moveCursor(tester);
    expect(noteSearchRuns, runs);
    await _type(tester, 'ho');
    expect(noteSearchRuns, runs + 1);
  });

  testWidgets('sự kiện: di con trỏ không lọc lại; số ngày cách hôm nay không tính lại mỗi phím', (tester) async {
    await _pump(tester, events: true);
    await _type(tester, 'h');
    final runs = eventSearchRuns, days = eventDaysAwayBuilds;
    await _moveCursor(tester);
    expect(eventSearchRuns, runs);
    await _type(tester, 'ho');
    expect(eventSearchRuns, runs + 1);
    expect(eventDaysAwayBuilds, days);
    expect(find.byKey(const Key('event-hit-e1')), findsOneWidget);
  });

  test('toàn văn: kho lớn được bỏ dấu sẵn, kết quả y như bỏ dấu lúc tìm', () async {
    final text = {for (var i = 0; i < prefoldThreshold + 1; i++) 'n$i': 'Đồng bộ ngoại tuyến $i'};
    final ready = await loadNoteBodies(text);
    expect(ready.isFolded('n1'), isTrue);
    expect(ready.foldedOf('n1'), foldPlain(text['n1']!));
    final small = await loadNoteBodies({'a': 'Đá'});
    expect((small.isFolded('a'), small.foldedOf('a')), (false, 'da'));
  });
}

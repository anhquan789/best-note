import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:best_note/features/calendar/event_paths.dart';
import 'package:best_note/features/calendar/scope_chooser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final _first = DateTime.utc(2026, 10, 19, 2); // thứ Hai 19/10 09:00 giờ Việt Nam
final _nov2 = DateTime.utc(2026, 11, 2, 2);
final _today = DateTime(2026, 10, 26, 10, 40);

CalendarEvent series({String rule = 'FREQ=WEEKLY;COUNT=8'}) => CalendarEvent.timed(id: 'ser', title: 'Họp tuần', startUtc: _first, endUtc: _first.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: rule);

class H {
  H(this.router, this.container, this.repo);
  final GoRouter router;
  final ProviderContainer container;
  final FakeCalendarRepository repo;
  String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;
  CalendarData get data => container.read(calendarProvider).value!;
}

Future<H> open(WidgetTester tester, {bool edit = false, DateTime? at, bool dark = false, double scale = 1, CalendarEvent? event}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeCalendarRepository();
  // Bản giả trì hoãn bằng Timer thật: phải chạy ngoài đồng hồ giả của testWidgets.
  await tester.runAsync(() => repo.createEvent(event ?? series()));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Center(child: Text('Trang lịch')))),
    GoRoute(
      path: '/calendar/event/:id',
      builder: (_, s) => CalendarEventPage(eventId: s.pathParameters['id']!, occurrenceStart: occurrenceFromQuery(s.uri)),
      routes: [GoRoute(path: 'edit', builder: (_, s) => CalendarEventEditPage(eventId: s.pathParameters['id']!, occurrenceStart: occurrenceFromQuery(s.uri)))],
    ),
  ]);
  addTearDown(router.dispose);
  late ProviderContainer container;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => _today),
      currentRoleProvider.overrideWith(_Role.new),
    ],
    child: Builder(builder: (context) {
      container = ProviderScope.containerOf(context);
      return MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        routerConfig: router,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      );
    }),
  ));
  await tester.pump();
  container.listen(calendarProvider, (_, _) {});
  await tester.pump(const Duration(milliseconds: 400));
  final id = (event ?? series()).id;
  router.push(eventPath(id, at: at ?? _nov2));
  await tester.pump();
  await tester.pump();
  if (edit) {
    router.push(eventPath(id, at: at ?? _nov2, edit: true));
    await tester.pump();
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 100));
  return H(router, container, repo);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String k) async {
  await tester.ensureVisible(find.byKey(Key(k)));
  await tester.tap(find.byKey(Key(k)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  group('đường dẫn sự kiện', () {
    test('eventPath: không có lần xảy ra thì như cũ; có thì kèm at (mili giây UTC) và đọc lại đúng', () {
      expect(eventPath('a'), '/calendar/event/a');
      expect(eventPath('a', edit: true), '/calendar/event/a/edit');
      final p = eventPath('a', at: _nov2);
      expect(p, '/calendar/event/a?at=${_nov2.millisecondsSinceEpoch}');
      expect(occurrenceFromQuery(Uri.parse(p)), _nov2);
      expect(occurrenceFromQuery(Uri.parse(eventPath('a', at: _nov2, edit: true))), _nov2);
      expect(eventPath('a', at: _nov2, edit: true), '/calendar/event/a/edit?at=${_nov2.millisecondsSinceEpoch}');
    });
    test('occurrenceFromQuery: thiếu hoặc hỏng → null', () {
      expect(occurrenceFromQuery(Uri.parse('/calendar/event/a')), isNull);
      expect(occurrenceFromQuery(Uri.parse('/calendar/event/a?at=abc')), isNull);
    });
    test('eventPathOf: sự kiện gốc không kèm lần; một lần xảy ra (có giờ hoặc cả ngày) kèm đúng mốc', () {
      expect(eventPathOf(series()), '/calendar/event/ser');
      expect(eventPathOf(series().asOccurrence(_nov2)), eventPath('ser', at: _nov2));
      expect(eventPathOf(series().asOccurrence(_nov2), edit: true), eventPath('ser', at: _nov2, edit: true));
      final d = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 10, 19), rrule: 'FREQ=WEEKLY').asOccurrence(DateTime.utc(2026, 11, 2));
      expect(occurrenceFromQuery(Uri.parse(eventPathOf(d))), DateTime.utc(2026, 11, 2));
    });
    test('asOccurrence: dời giờ bắt đầu/kết thúc theo lần xảy ra và đánh dấu isOccurrence; cả ngày dời theo ngày', () {
      final o = series().asOccurrence(_nov2);
      expect((o.startUtc, o.endUtc, o.isOccurrence), (_nov2, _nov2.add(const Duration(hours: 1)), true));
      final d = CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 10, 19), endDate: DateTime.utc(2026, 10, 20), rrule: 'FREQ=WEEKLY').asOccurrence(DateTime.utc(2026, 11, 2));
      expect((d.startDate, d.endDate), (DateTime.utc(2026, 11, 2), DateTime.utc(2026, 11, 3)));
    });
  });

  group('ScopeChooser', () {
    testWidgets('ba lựa chọn, mặc định "Chỉ sự kiện này"; chọn đổi giá trị; vùng chạm ≥ 44dp', (tester) async {
      var v = EditScope.thisOnly;
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(body: StatefulBuilder(builder: (context, set) => ScopeChooser(value: v, onChanged: (x) => set(() => v = x)))),
      ));
      expect(find.text('Chỉ sự kiện này'), findsOneWidget);
      expect(find.text('Sự kiện này và các lần sau'), findsOneWidget);
      expect(find.text('Tất cả các lần'), findsOneWidget);
      expect(find.byKey(const Key('scope-radio-on')), findsOneWidget);
      for (final k in ['scope-this', 'scope-future', 'scope-all']) {
        expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
      }
      await tester.tap(find.byKey(const Key('scope-future')));
      await tester.pump();
      expect(v, EditScope.thisAndFollowing);
      await tester.tap(find.byKey(const Key('scope-all')));
      await tester.pump();
      expect(v, EditScope.all);
    });

    testWidgets('enabled: false thì không đổi được', (tester) async {
      var v = EditScope.thisOnly;
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(body: ScopeChooser(value: v, enabled: false, onChanged: (x) => v = x)),
      ));
      await tester.tap(find.byKey(const Key('scope-all')));
      await tester.pump();
      expect(v, EditScope.thisOnly);
    });
  });

  group('sửa sự kiện lặp', () {
    testWidgets('mở theo lần xảy ra: điền đúng ngày và giờ của lần đó (2/11), không phải ngày đầu của chuỗi', (tester) async {
      await open(tester, edit: true);
      expect(find.text('Thứ Hai, 2/11'), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);
    });

    testWidgets('Lưu hiện hộp thoại phạm vi; Hủy giữ nguyên, không lưu gì', (tester) async {
      final h = await open(tester, edit: true);
      await tester.enterText(find.byType(TextField), 'Tên mới');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Áp dụng thay đổi cho…'), findsOneWidget);
      await tester.tap(find.byKey(const Key('scope-cancel')));
      await settle(tester);
      expect(h.data.events.where((e) => e.title == 'Tên mới'), isEmpty);
      expect(h.data.eventById('ser')!.exdates, isEmpty);
      expect(h.location, contains('/edit'));
    });

    testWidgets('Chỉ sự kiện này: chuỗi loại lần 2/11, có sự kiện đơn lẻ mang chỗ sửa', (tester) async {
      final h = await open(tester, edit: true);
      await tester.enterText(find.byType(TextField), 'Họp dời');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-save');
      await settle(tester);
      expect(h.data.eventById('ser')!.exdates.map((d) => d.toUtc()), [_nov2]);
      final one = h.data.events.singleWhere((e) => e.title == 'Họp dời');
      expect((one.isRecurring, one.startUtc), (false, _nov2));
      expect(h.data.eventById('ser')!.title, 'Họp tuần');
    });

    testWidgets('Tất cả các lần: đổi tên chuỗi gốc, giữ ngày bắt đầu gốc', (tester) async {
      final h = await open(tester, edit: true);
      await tester.enterText(find.byType(TextField), 'Tên mới');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-all');
      await tapKey(tester, 'scope-save');
      await settle(tester);
      final s = h.data.eventById('ser')!;
      expect((s.title, s.startUtc), ('Tên mới', _first));
      expect(h.data.events.where((e) => e.id != 'ser' && e.title == 'Tên mới'), isEmpty);
    });

    testWidgets('Từ lần này trở đi: chuỗi cũ cắt còn 2 lần, chuỗi mới 6 lần mang chỗ sửa', (tester) async {
      final h = await open(tester, edit: true);
      await tester.enterText(find.byType(TextField), 'Họp mới');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-future');
      await tapKey(tester, 'scope-save');
      await settle(tester);
      expect(h.data.eventById('ser')!.rrule, 'FREQ=WEEKLY;COUNT=2');
      final fresh = h.data.events.singleWhere((e) => e.title == 'Họp mới');
      expect((fresh.rrule, fresh.startUtc), ('FREQ=WEEKLY;COUNT=6', _nov2));
    });

    testWidgets('sự kiện không lặp lưu thẳng, không hỏi phạm vi', (tester) async {
      final one = CalendarEvent.timed(id: 'one', title: 'Họp lẻ', startUtc: _nov2, endUtc: _nov2.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh');
      final h = await open(tester, edit: true, event: one);
      await tester.enterText(find.byType(TextField), 'Họp lẻ 2');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await settle(tester);
      expect(find.text('Áp dụng thay đổi cho…'), findsNothing);
      expect(h.data.eventById('one')!.title, 'Họp lẻ 2');
    });

    testWidgets('xung đột: người khác sửa chuỗi trước → hộp thoại xung đột, không tạo sự kiện mới', (tester) async {
      final h = await open(tester, edit: true);
      h.repo.simulateRemoteEdit('ser', title: 'Người khác sửa');
      await tester.enterText(find.byType(TextField), 'Họp dời');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-save');
      await settle(tester);
      expect(find.text('Sự kiện đã được sửa ở nơi khác'), findsOneWidget);
      expect(h.data.events.where((e) => e.title == 'Họp dời'), isEmpty);
    });

    testWidgets('xung đột rồi "Giữ bản của tôi": áp dụng lại ĐÚNG phạm vi đã chọn, không hỏi lại', (tester) async {
      final h = await open(tester, edit: true);
      h.repo.simulateRemoteEdit('ser', title: 'Người khác sửa');
      await tester.enterText(find.byType(TextField), 'Họp dời');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-save');
      await settle(tester);
      expect(find.text('Sự kiện đã được sửa ở nơi khác'), findsOneWidget);
      await tester.tap(find.text('Giữ bản của tôi'));
      await settle(tester);
      expect(find.text('Áp dụng thay đổi cho…'), findsNothing);
      expect(h.data.eventById('ser')!.exdates.map((d) => d.toUtc()), [_nov2]);
      expect(h.data.events.where((e) => e.title == 'Họp dời'), hasLength(1));
    });

    for (final dark in [false, true]) {
      testWidgets('golden hộp thoại phạm vi ${dark ? 'tối' : 'sáng'}', (tester) async {
        await open(tester, edit: true, dark: dark);
        await tester.tap(find.text('Lưu sự kiện'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 400)); // chờ hộp thoại hiện đủ (không chụp giữa chừng hiệu ứng)
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_scope_edit_${dark ? 'dark' : 'light'}.png'));
      });
    }

    testWidgets('chữ 200% không tràn ở hộp thoại phạm vi', (tester) async {
      await open(tester, edit: true, scale: 2);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  });

  group('trang chi tiết và xóa sự kiện lặp', () {
    testWidgets('chi tiết theo lần xảy ra: hiện ngày 2/11', (tester) async {
      await open(tester);
      expect(find.textContaining('2/11'), findsWidgets);
    });

    testWidgets('hộp thoại xóa có ba lựa chọn phạm vi và dải các lần kế tiếp', (tester) async {
      await open(tester);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Xóa sự kiện lặp lại?'), findsOneWidget);
      expect(find.byKey(const Key('scope-this')), findsOneWidget);
      expect(find.byKey(const Key('delete-strip')), findsOneWidget);
    });

    testWidgets('Chỉ sự kiện này: thêm EXDATE, chuỗi còn', (tester) async {
      final h = await open(tester);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await settle(tester);
      final s = h.data.eventById('ser')!;
      expect(s.exdates.map((d) => d.toUtc()), [_nov2]);
      expect(h.location, '/');
    });

    for (final (key, expectRule) in [(null, 'FREQ=WEEKLY;COUNT=8'), ('scope-future', 'FREQ=WEEKLY;COUNT=8'), ('scope-all', 'FREQ=WEEKLY;COUNT=8')]) {
      testWidgets('xóa ${key ?? 'chỉ lần này'} rồi bấm Hoàn tác: chuỗi trở lại đủ (luật $expectRule, không ngoại lệ)', (tester) async {
        final h = await open(tester);
        await tester.tap(find.text('Xóa').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        if (key != null) await tapKey(tester, key);
        await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
        await settle(tester);
        expect(find.text('Hoàn tác'), findsOneWidget, reason: 'xóa lặp theo phạm vi cũng có Hoàn tác');
        await tester.tap(find.text('Hoàn tác'));
        await settle(tester);
        final s = h.data.eventById('ser')!;
        expect(s.rrule, expectRule);
        expect(s.exdates, isEmpty);
      });
    }

    testWidgets('Từ lần này trở đi: cắt chuỗi; Tất cả: xóa chuỗi', (tester) async {
      final h = await open(tester);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-future');
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await settle(tester);
      expect(h.data.eventById('ser')!.rrule, 'FREQ=WEEKLY;COUNT=2');

      final h2 = await open(tester);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'scope-all');
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await settle(tester);
      expect(h2.data.eventById('ser'), isNull);
    });

    testWidgets('dải các lần kế tiếp: chỉ lần này gạch đúng một thẻ; từ đây trở đi gạch tất cả', (tester) async {
      await open(tester);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      int struck() => tester.widgetList<Text>(find.descendant(of: find.byKey(const Key('delete-strip')), matching: find.byType(Text))).where((t) => t.style?.decoration == TextDecoration.lineThrough).length;
      expect(struck(), 2, reason: 'một thẻ = hai dòng chữ (thứ, ngày)');
      await tapKey(tester, 'scope-future');
      expect(struck(), 12);
      await tapKey(tester, 'scope-this');
      expect(struck(), 2);
    });

    testWidgets('xóa sự kiện lặp: thông báo đã xóa nhưng không có Hoàn tác', (tester) async {
      await open(tester);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await settle(tester);
      expect(find.text('Đã xóa “Họp tuần”'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
    });

    for (final dark in [false, true]) {
      testWidgets('golden hộp thoại xóa sự kiện lặp ${dark ? 'tối' : 'sáng'}', (tester) async {
        await open(tester, dark: dark);
        await tester.tap(find.text('Xóa').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 400)); // chờ hộp thoại hiện đủ (không chụp giữa chừng hiệu ứng)
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_scope_delete_${dark ? 'dark' : 'light'}.png'));
      });
    }

    testWidgets('chữ 200% không tràn ở hộp thoại xóa sự kiện lặp', (tester) async {
      await open(tester, scale: 2);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  });
}

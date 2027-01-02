import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Repo implements CalendarRepository {
  _Repo(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async => d;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) async => e;
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}

final _today = DateTime(2026, 10, 26, 10, 40);

class Harness {
  Harness(this.router, this.container);
  final GoRouter router;
  final ProviderContainer container;
  String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;
}

/// Mở `/calendar/event/<id>` (hoặc `/edit`) trên một ngăn xếp có trang gốc để pop/push chạy như thật.
Future<Harness> open(
  WidgetTester tester,
  String id, {
  bool edit = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool dark = false,
  double scale = 1,
  CalendarRepository? repo,
  DateTime? now,
  ReminderPermission permission = ReminderPermission.granted,
  bool remindersAvailable = true,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Center(child: Text('Trang lịch')))),
    GoRoute(path: '/calendar', builder: (_, _) => const Scaffold(body: Center(child: Text('Trang lịch')))),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => CalendarEventPage(eventId: s.pathParameters['id']!), routes: [
      GoRoute(path: 'edit', builder: (_, s) => CalendarEventEditPage(eventId: s.pathParameters['id']!)),
    ]),
  ]);
  addTearDown(router.dispose);
  late ProviderContainer container;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(), // mỗi lần mở là một cây mới (không giữ provider của lần trước)
    overrides: [
      calendarRepositoryProvider.overrideWithValue(repo ?? FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => now ?? _today),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (remindersAvailable) reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(permission)) else ...[allowFakeRemindersProvider.overrideWithValue(false), reminderSchedulerProvider.overrideWithValue(null), reminderPermissionServiceProvider.overrideWithValue(null)],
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
  container.listen(membersProvider, (_, _) {}); // bản giả trễ bằng Timer: nạp sẵn để các sheet dùng được ngay
  await tester.pump(const Duration(milliseconds: 400));
  router.push('/calendar/event/$id');
  await tester.pump();
  await tester.pump();
  if (edit) {
    router.push('/calendar/event/$id/edit');
    await tester.pump();
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 100));
  return Harness(router, container);
}

CalendarEvent ny() => CalendarEvent.timed(id: 'ny1', title: 'Họp với New York', startUtc: DateTime.utc(2026, 10, 27, 14), endUtc: DateTime.utc(2026, 10, 27, 15, 30), tz: 'America/New_York', colorIndex: 2);

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  group('chi tiết sự kiện', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      testWidgets('golden chi tiết sự kiện có giờ (sắp diễn ra) $mode', (tester) async {
        await open(tester, 'e2', dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_detail_timed_$mode.png'));
      });
      testWidgets('golden chi tiết sự kiện cả ngày $mode', (tester) async {
        await open(tester, 'e5', dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_detail_allday_$mode.png'));
      });
      testWidgets('golden chi tiết khác múi giờ $mode', (tester) async {
        await open(tester, 'ny1', dark: dark, repo: _Repo([ny()]));
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_detail_zone_$mode.png'));
      });
      testWidgets('golden chi tiết người xem + ngoại tuyến $mode', (tester) async {
        await open(tester, 'e2', dark: dark, role: WorkspaceRole.viewer, offline: true);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_detail_viewer_$mode.png'));
      });
      testWidgets('golden không tìm thấy sự kiện $mode', (tester) async {
        await open(tester, 'khong-co', dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_detail_missing_$mode.png'));
      });
    }

    testWidgets('200% chữ không tràn: chi tiết, khác múi giờ, người xem, không tìm thấy', (tester) async {
      await open(tester, 'e2', scale: 2);
      expect(tester.takeException(), isNull);
      await open(tester, 'ny1', scale: 2, repo: _Repo([ny()]));
      expect(tester.takeException(), isNull);
      await open(tester, 'e2', scale: 2, role: WorkspaceRole.viewer, offline: true);
      expect(tester.takeException(), isNull);
      await open(tester, 'khong-co', scale: 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('vùng chạm các nút ≥ 44dp', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, 'e2');
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons.length, greaterThan(3));
      for (final n in buttons) {
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
        expect(n.rect.width, greaterThanOrEqualTo(44), reason: n.label);
      }
      handle.dispose();
    });

    testWidgets('hiện tiêu đề, ngày, giờ, thời lượng, múi giờ người xem và đếm ngược', (tester) async {
      await open(tester, 'e2');
      expect(find.text('Khách hàng Nhật: demo'), findsOneWidget);
      expect(find.text('Thứ Hai, 26/10/2026'), findsOneWidget);
      expect(find.textContaining('14:00 – 15:00'), findsOneWidget);
      expect(find.textContaining('1 giờ'), findsWidgets);
      expect(find.textContaining('Giờ theo múi giờ của bạn · Asia/Ho_Chi_Minh'), findsOneWidget);
      expect(find.text('Bắt đầu sau 3 giờ 20 phút'), findsOneWidget);
      expect(find.text('Tím'), findsOneWidget);
    });

    testWidgets('đếm ngược: đang diễn ra và đã kết thúc', (tester) async {
      await open(tester, 'e1', now: DateTime(2026, 10, 26, 10, 0));
      expect(find.text('Đang diễn ra · còn 30 phút'), findsOneWidget);
      await open(tester, 'e1');
      expect(find.text('Đã kết thúc'), findsOneWidget);
    });

    testWidgets('sự kiện ngày khác không có đếm ngược; cả ngày hiện nhãn "Cả ngày"', (tester) async {
      await open(tester, 'e4');
      expect(find.textContaining('Bắt đầu sau'), findsNothing);
      await open(tester, 'e5');
      expect(find.text('Cả ngày'), findsOneWidget);
      expect(find.textContaining('Giờ theo múi giờ'), findsNothing);
    });

    testWidgets('sự kiện nhiều ngày hiện khoảng ngày', (tester) async {
      await open(tester, 'e8');
      expect(find.text('31/10/2026 – 1/11/2026'), findsOneWidget);
    });

    testWidgets('khác múi giờ: hiện múi giờ gốc và giờ gốc (09:00 – 10:30 New York = 21:00 – 22:30 Hà Nội)', (tester) async {
      await open(tester, 'ny1', repo: _Repo([ny()]));
      expect(find.textContaining('Múi giờ gốc: America/New_York'), findsOneWidget);
      expect(find.textContaining('10:00 – 11:30'), findsWidgets);
    });

    testWidgets('người sửa được thấy Sửa và Xóa; người xem thì không, có thông báo chỉ xem', (tester) async {
      await open(tester, 'e2');
      expect(find.text('Sửa'), findsOneWidget);
      expect(find.text('Xóa'), findsOneWidget);
      await open(tester, 'e2', role: WorkspaceRole.viewer);
      expect(find.text('Sửa'), findsNothing);
      expect(find.text('Xóa'), findsNothing);
      expect(find.text('Bạn chỉ xem được sự kiện này — không có lệnh Sửa hoặc Xóa.'), findsOneWidget);
    });

    testWidgets('không tìm thấy: có nút Quay lại về trang trước', (tester) async {
      final h = await open(tester, 'khong-co');
      expect(find.text('Chưa mở được sự kiện'), findsOneWidget);
      await tester.tap(find.text('Quay lại').last);
      await tester.pump();
      await tester.pump();
      expect(h.location, '/');
    });

    testWidgets('nút Sửa mở trang sửa', (tester) async {
      final h = await open(tester, 'e2');
      await tester.tap(find.text('Sửa').last);
      await tester.pump();
      await tester.pump();
      expect(h.location, '/calendar/event/e2/edit');
    });

    testWidgets('chia sẻ mở bảng Chia sẻ sự kiện (SCR-SHARE-EVENT)', (tester) async {
      await open(tester, 'e2');
      await tester.tap(find.bySemanticsLabel('Chia sẻ sự kiện'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('share-event-title')), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('xóa sự kiện', () {
    testWidgets('golden hộp thoại xóa sáng/tối', (tester) async {
      for (final dark in [false, true]) {
        await open(tester, 'e2', dark: dark);
        await tester.tap(find.text('Xóa').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_delete_${dark ? 'dark' : 'light'}.png'));
      }
    });

    testWidgets('xác nhận xóa: sự kiện biến mất, quay về trang trước, có Hoàn tác', (tester) async {
      final h = await open(tester, 'e2');
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Xóa sự kiện?'), findsOneWidget);
      expect(find.text('Khách hàng Nhật: demo · Thứ Hai, 26/10'), findsOneWidget);
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2'), isNull);
      expect(h.location, '/');
      expect(find.text('Đã xóa “Khách hàng Nhật: demo”'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsOneWidget);
    });

    testWidgets('Hoàn tác khôi phục đúng sự kiện (cùng id, giờ, màu)', (tester) async {
      final h = await open(tester, 'e2');
      final before = h.container.read(calendarProvider).value!.eventById('e2')!;
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      final after = h.container.read(calendarProvider).value!.eventById('e2')!;
      expect(after.title, before.title);
      expect(after.startUtc, before.startUtc);
      expect(after.endUtc, before.endUtc);
      expect(after.colorIndex, before.colorIndex);
      expect(h.container.read(calendarProvider).value!.events.where((e) => e.id == 'e2'), hasLength(1));
    });

    CalendarEvent withPeople({List<String> attendees = const [], String noteId = ''}) => CalendarEvent.timed(id: 'ev9', title: 'Họp nhóm', startUtc: DateTime.utc(2026, 10, 27, 8), endUtc: DateTime.utc(2026, 10, 27, 9), tz: 'Asia/Ho_Chi_Minh', attendees: attendees, noteId: noteId);

    testWidgets('hộp thoại xóa nói rõ hệ quả: người tham gia nhận thông báo hủy, ghi chú của sự kiện được giữ', (tester) async {
      await open(tester, 'ev9', repo: _Repo([withPeople(attendees: ['u1', 'u2', 'u3'], noteId: 'n1')]));
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('3 người tham gia sẽ nhận thông báo hủy.'), findsOneWidget);
      expect(find.text('Ghi chú của sự kiện vẫn được giữ lại.'), findsOneWidget);
    });

    testWidgets('1 người tham gia dùng câu đơn; không có người tham gia hay ghi chú thì không nói gì', (tester) async {
      await open(tester, 'ev9', repo: _Repo([withPeople(attendees: ['u1'])]));
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('1 người tham gia sẽ nhận thông báo hủy.'), findsOneWidget);
      expect(find.text('Ghi chú của sự kiện vẫn được giữ lại.'), findsNothing);
      await open(tester, 'ev9', repo: _Repo([withPeople()]));
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('nhận thông báo hủy'), findsNothing);
    });

    testWidgets('Hủy giữ nguyên sự kiện', (tester) async {
      final h = await open(tester, 'e2');
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2'), isNotNull);
      expect(h.location, '/calendar/event/e2');
    });

    testWidgets('repository lỗi: hộp thoại ở lại, hiện lỗi, sự kiện được hoàn lại', (tester) async {
      final repo = FakeCalendarRepository(FakeCalendarScenario.normal, true);
      final h = await open(tester, 'e2', repo: repo);
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Không xóa được sự kiện'), findsOneWidget);
      expect(find.text('Xóa sự kiện?'), findsOneWidget);
      expect(h.container.read(calendarProvider).value!.eventById('e2'), isNotNull);
    });
  });

  group('sửa sự kiện', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      testWidgets('golden sửa sự kiện có giờ $mode', (tester) async {
        await open(tester, 'e2', edit: true, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_edit_timed_$mode.png'));
      });
      testWidgets('golden sửa sự kiện cả ngày $mode', (tester) async {
        await open(tester, 'e5', edit: true, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_edit_allday_$mode.png'));
      });
      testWidgets('golden sửa lỗi giờ kết thúc + ngoại tuyến $mode', (tester) async {
        await open(tester, 'e2', edit: true, dark: dark, offline: true);
        await tester.enterText(find.byType(TextField), '');
        await tester.tap(find.text('Lưu sự kiện'));
        await tester.pump();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_edit_error_$mode.png'));
      });
      testWidgets('golden sửa người xem $mode', (tester) async {
        await open(tester, 'e2', edit: true, dark: dark, role: WorkspaceRole.viewer);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/event_edit_viewer_$mode.png'));
      });
    }

    testWidgets('200% chữ không tràn khi sửa', (tester) async {
      await open(tester, 'e2', edit: true, scale: 2);
      expect(tester.takeException(), isNull);
      await open(tester, 'e5', edit: true, scale: 2, offline: true);
      expect(tester.takeException(), isNull);
      await open(tester, 'e2', edit: true, scale: 2, role: WorkspaceRole.viewer);
      expect(tester.takeException(), isNull);
    });

    testWidgets('vùng chạm ≥ 44dp khi sửa', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, 'e2', edit: true);
      // Màn Sửa nay dài hơn một màn hình; khung cao để mọi nút nằm trọn trong vùng nhìn (nút bị cắt bởi vùng cuộn có ô ngữ nghĩa thấp hơn thật).
      await tester.binding.setSurfaceSize(const Size(402, 1500));
      await tester.pump();
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons.length, greaterThan(6));
      for (final n in buttons) {
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
      }
      handle.dispose();
    });

    testWidgets('chạm Bắt đầu mở bảng chọn giờ bước 15 phút; chọn 16:30 thì dời cả khoảng giữ độ dài 1 giờ', (tester) async {
      await open(tester, 'e2', edit: true);
      await tester.tap(find.text('14:00'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Bước 15 phút'), findsOneWidget);
      await tester.tap(find.byKey(const Key('hour-16')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('min-30')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('time-done')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('16:30'), findsOneWidget);
      expect(find.text('17:30'), findsOneWidget);
      expect(find.text('1 giờ'), findsOneWidget);
    });

    testWidgets('chạm Kết thúc mở sẵn tab Kết thúc; Hủy không đổi gì', (tester) async {
      await open(tester, 'e2', edit: true);
      await tester.tap(find.text('15:00'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('dur-90')), findsOneWidget);
      await tester.tap(find.byKey(const Key('time-cancel')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('14:00'), findsOneWidget);
      expect(find.text('15:00'), findsOneWidget);
    });

    testWidgets('dòng Màu hiện tên màu hiện tại; chạm mở bảng chọn màu, chọn Cam rồi Xong thì dòng đổi và lưu đúng màu', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      expect(find.byKey(const Key('edit-color-summary')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('edit-color-row')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('edit-color-row')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Màu sự kiện'), findsOneWidget);
      await tester.tap(find.byKey(const Key('color-4')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('color-done')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<Text>(find.byKey(const Key('edit-color-summary'))).data, 'Cam');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.colorIndex, 4);
    });

    testWidgets('điền sẵn tên, ngày, giờ theo múi giờ người xem, màu hiện tại', (tester) async {
      await open(tester, 'e2', edit: true);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Khách hàng Nhật: demo');
      expect(find.text('Thứ Hai, 26/10'), findsOneWidget);
      expect(find.text('14:00'), findsOneWidget);
      expect(find.text('15:00'), findsOneWidget);
      expect(find.text('1 giờ'), findsOneWidget);
    });

    testWidgets('đổi tên và màu rồi lưu: provider cập nhật, quay về, báo "Đã lưu thay đổi"', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.enterText(find.byType(TextField), '  Demo khách Nhật  ');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('edit-color-row')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('edit-color-row')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('color-4')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('color-done')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e2')!;
      expect(e.title, 'Demo khách Nhật');
      expect(e.colorIndex, 4);
      expect(h.location, '/calendar/event/e2');
      expect(find.text('Đã lưu thay đổi'), findsOneWidget);
      expect(find.text('Demo khách Nhật'), findsOneWidget, reason: 'trang chi tiết hiện bản mới');
    });

    testWidgets('dòng Lặp lại: sự kiện không lặp hiện "Không lặp"; chọn Hằng ngày rồi lưu ghi luật vào sự kiện', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      expect(tester.widget<Text>(find.byKey(const Key('edit-repeat-summary'))).data, 'Không lặp');
      await tester.tap(find.byKey(const Key('edit-repeat-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repeat-opt-daily')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('repeat-done')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-repeat-summary'))).data, 'Mỗi ngày');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e2')!;
      expect(e.rrule, 'FREQ=DAILY');
    });

    testWidgets('dòng Lặp lại: Hủy trong sheet không đổi gì (không lưu luật)', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.byKey(const Key('edit-repeat-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repeat-opt-weekly')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('repeat-cancel')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-repeat-summary'))).data, 'Không lặp');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.isRecurring, isFalse);
    });

    for (final raw in ['FREQ=DAILY;COUNT=200', 'FREQ=WEEKLY;BYDAY=MO;UNTIL=20261231T165959Z', 'FREQ=MONTHLY;BYDAY=2TU']) {
      testWidgets('dòng Lặp lại: mở sheet rồi bấm Xong không đụng gì thì giữ nguyên chuỗi luật gốc ($raw)', (tester) async {
        final rec = CalendarEvent.timed(id: 'rec', title: 'Họp', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: 'Asia/Ho_Chi_Minh', rrule: raw);
        final repo = FakeCalendarRepository();
        await tester.runAsync(() => repo.createEvent(rec));
        final h = await open(tester, 'rec', edit: true, repo: repo);
        await tester.tap(find.byKey(const Key('edit-repeat-summary')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('repeat-done')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lưu sự kiện'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('scope-all')));
        await tester.tap(find.byKey(const Key('scope-save')));
        await tester.pumpAndSettle();
        expect(h.container.read(calendarProvider).value!.eventById('rec')!.rrule, raw);
      });
    }

    testWidgets('dòng Lặp lại: đặt về Không lặp xóa luật và các lần bị loại của sự kiện lặp', (tester) async {
      final rec = CalendarEvent.timed(id: 'rec', title: 'Họp tuần', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY;BYDAY=MO', exdates: [DateTime.utc(2026, 11, 2, 2)]);
      final repo = FakeCalendarRepository();
        await tester.runAsync(() => repo.createEvent(rec));
        final h = await open(tester, 'rec', edit: true, repo: repo);
      expect(tester.widget<Text>(find.byKey(const Key('edit-repeat-summary'))).data, 'Mỗi Thứ Hai');
      await tester.tap(find.byKey(const Key('edit-repeat-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repeat-opt-none')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('repeat-done')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('scope-all')));
      await tester.tap(find.byKey(const Key('scope-save')));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('rec')!;
      expect(e.rrule, isNull);
      expect(e.exdates, isEmpty);
    });

    testWidgets('dòng Địa điểm / Người tham gia / Múi giờ: tóm tắt ban đầu', (tester) async {
      await open(tester, 'e2', edit: true);
      expect(tester.widget<Text>(find.byKey(const Key('edit-location-summary'))).data, 'Chưa có');
      expect(tester.widget<Text>(find.byKey(const Key('edit-attendees-summary'))).data, 'Chưa mời ai');
      expect(tester.widget<Text>(find.byKey(const Key('edit-tz-summary'))).data, 'Hà Nội');
    });

    testWidgets('đặt địa điểm qua sheet rồi lưu', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.byKey(const Key('edit-location-summary')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('loc-field')), '  Phòng Sen · 3F ');
      await tester.pump();
      await tester.tap(find.byKey(const Key('loc-done')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-location-summary'))).data, 'Phòng Sen · 3F');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.location, 'Phòng Sen · 3F');
    });

    testWidgets('mời người tham gia (chỉ thành viên) qua sheet rồi lưu', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.byKey(const Key('edit-attendees-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('inv-row-u3')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('inv-row-u2')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('inv-done')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-attendees-summary'))).data, '3 người');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.attendees, ['u1', 'u3', 'u2']);
    });

    testWidgets('người tham gia không còn là thành viên bị loại khi lưu', (tester) async {
      final ev = CalendarEvent.timed(id: 'g', title: 'Họp', startUtc: DateTime.utc(2026, 11, 2, 2), endUtc: DateTime.utc(2026, 11, 2, 3), tz: 'Asia/Ho_Chi_Minh', attendees: const ['u1', 'ghost', 'u2']);
      final repo = FakeCalendarRepository();
      await tester.runAsync(() => repo.createEvent(ev));
      final h = await open(tester, 'g', edit: true, repo: repo);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('g')!.attendees, ['u1', 'u2']);
    });

    testWidgets('đổi múi giờ sự kiện qua sheet: giữ nguyên thời điểm, lưu múi giờ mới', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      final before = h.container.read(calendarProvider).value!.eventById('e2')!;
      await tester.tap(find.byKey(const Key('edit-tz-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tz-row-Asia/Tokyo')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('tz-done')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-tz-summary'))).data, 'Tokyo');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e2')!;
      expect(e.tz, 'Asia/Tokyo');
      expect(e.startUtc, before.startUtc);
      expect(e.endUtc, before.endUtc);
    });

    testWidgets('dòng Lời nhắc: "Không nhắc" ban đầu; chọn qua sheet rồi lưu', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      expect(tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data, 'Không nhắc');
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-chip-60')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rm-chip-10')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rm-done')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data, '10 phút, 1 giờ');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.reminders, [10, 60]);
    });

    testWidgets('chọn lời nhắc khi CHƯA có quyền thông báo: hiện màn giải thích; "Để sau" vẫn giữ lời nhắc đã chọn', (tester) async {
      final h = await open(tester, 'e2', edit: true, permission: ReminderPermission.notDetermined);
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-chip-10')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rm-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notif-primer')), findsOneWidget);
      await tester.tap(find.byKey(const Key('notif-primer-later')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data, '10 phút');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.reminders, [10]);
    });

    testWidgets('lời nhắc chưa khả dụng (không có bộ lập lịch thật ở release): dòng ghi rõ "Chưa khả dụng" và không mở sheet', (tester) async {
      await open(tester, 'e2', edit: true, remindersAvailable: false);
      expect(tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data, 'Chưa khả dụng');
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rm-done')), findsNothing);
      expect(find.byKey(const Key('rm-close')), findsNothing);
    });

    testWidgets('đã có quyền, hoặc bỏ hết lời nhắc: không hiện màn giải thích', (tester) async {
      await open(tester, 'e2', edit: true);
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-chip-10')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rm-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notif-primer')), findsNothing);
      await open(tester, 'e5', edit: true, permission: ReminderPermission.notDetermined);
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notif-primer')), findsNothing, reason: 'danh sách rỗng: không cần quyền');
    });

    testWidgets('sự kiện cả ngày: xem trước giờ nhắc tính từ 09:00 giờ người xem', (tester) async {
      await open(tester, 'e5', edit: true);
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-chip-0')));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const Key('rm-fire-0')), matching: find.textContaining('09:00')), findsOneWidget);
    });

    testWidgets('dòng Lời nhắc có cả ở sự kiện cả ngày; Hủy trong sheet không đổi gì', (tester) async {
      final h = await open(tester, 'e5', edit: true);
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-chip-0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rm-cancel')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('edit-reminders-summary'))).data, 'Không nhắc');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e5')!.reminders, isEmpty);
    });

    testWidgets('sửa lời nhắc của sự kiện lặp đi qua hộp thoại phạm vi (Tất cả) và được lưu', (tester) async {
      final rec = CalendarEvent.timed(id: 'rec', title: 'Họp', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY;COUNT=6');
      final repo = FakeCalendarRepository();
      await tester.runAsync(() => repo.createEvent(rec));
      final h = await open(tester, 'rec', edit: true, repo: repo);
      await tester.tap(find.byKey(const Key('edit-reminders-summary')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rm-chip-30')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rm-done')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('scope-all')));
      await tester.tap(find.byKey(const Key('scope-save')));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('rec')!.reminders, [30]);
    });

    testWidgets('sự kiện cả ngày và sự kiện lặp không có dòng Múi giờ', (tester) async {
      await open(tester, 'e5', edit: true);
      expect(find.byKey(const Key('edit-tz-summary')), findsNothing);
      final rec = CalendarEvent.timed(id: 'rec', title: 'Họp', startUtc: DateTime.utc(2026, 10, 26, 2), endUtc: DateTime.utc(2026, 10, 26, 3), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY');
      final repo = FakeCalendarRepository();
      await tester.runAsync(() => repo.createEvent(rec));
      await open(tester, 'rec', edit: true, repo: repo);
      expect(find.byKey(const Key('edit-tz-summary')), findsNothing);
    });

    testWidgets('đổi địa điểm làm form "có thay đổi chưa lưu" (thoát phải hỏi)', (tester) async {
      await open(tester, 'e2', edit: true);
      await tester.tap(find.byKey(const Key('edit-location-summary')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('loc-field')), 'Phòng Hoa');
      await tester.pump();
      await tester.tap(find.byKey(const Key('loc-done')));
      await tester.pumpAndSettle();
      await Navigator.of(tester.element(find.byType(TextField))).maybePop();
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    });

    testWidgets('người chỉ xem mở được sheet nhưng ở chế độ khóa', (tester) async {
      await open(tester, 'e2', edit: true, role: WorkspaceRole.viewer);
      await tester.tap(find.byKey(const Key('edit-location-summary')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('loc-close')), findsOneWidget);
      expect(find.byKey(const Key('loc-done')), findsNothing);
    });

    testWidgets('bật Cả ngày rồi lưu: thành sự kiện cả ngày một ngày (ngày thuần)', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.text('Cả ngày'));
      await tester.pump();
      expect(find.text('Bắt đầu'), findsNothing);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e2')!;
      expect(e.allDay, isTrue);
      expect(e.startDate, DateTime.utc(2026, 10, 26));
      expect(e.endDate, DateTime.utc(2026, 10, 26));
    });

    testWidgets('sự kiện cả ngày nhiều ngày giữ độ dài khi lưu', (tester) async {
      final h = await open(tester, 'e8', edit: true);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e8')!;
      expect(e.startDate, DateTime.utc(2026, 10, 31));
      expect(e.endDate, DateTime.utc(2026, 11, 1));
    });

    testWidgets('tắt Cả ngày của sự kiện cả ngày: mặc định 09:00 – 10:00 và lưu thành sự kiện có giờ', (tester) async {
      final h = await open(tester, 'e5', edit: true);
      await tester.tap(find.text('Cả ngày'));
      await tester.pump();
      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e5')!;
      expect(e.allDay, isFalse);
      expect(e.startIn('Asia/Ho_Chi_Minh').hour, 9);
      expect(e.endIn('Asia/Ho_Chi_Minh').hour, 10);
    });

    testWidgets('tên rỗng: báo lỗi, không lưu, ở lại trang', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pump();
      expect(find.text('Nhập tên sự kiện trước khi lưu.'), findsOneWidget);
      expect(h.location, '/calendar/event/e2/edit');
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.title, 'Khách hàng Nhật: demo');
    });

    testWidgets('chọn giờ kết thúc trước giờ bắt đầu: bảng giờ báo lỗi và khóa Xong; hủy thì giữ nguyên 15:00', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.text('15:00'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('hour-13')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Giờ kết thúc phải sau giờ bắt đầu.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('time-done')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('time-done')), findsOneWidget, reason: 'Xong bị khóa nên bảng vẫn mở');
      await tester.tap(find.byKey(const Key('time-cancel')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.endIn('Asia/Ho_Chi_Minh').hour, 15);
    });

    testWidgets('dời giờ bắt đầu giữ nguyên độ dài (14:00–15:00 → 16:00 thì kết thúc 17:00)', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.text('14:00'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('hour-16')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('time-done')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('17:00'), findsOneWidget);
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      final e = h.container.read(calendarProvider).value!.eventById('e2')!;
      expect(e.startIn('Asia/Ho_Chi_Minh').hour, 16);
      expect(e.endIn('Asia/Ho_Chi_Minh').hour, 17);
    });

    testWidgets('lưu lỗi: ở lại trang, hiện lỗi, dữ liệu cũ được giữ', (tester) async {
      final repo = FakeCalendarRepository(FakeCalendarScenario.normal, true);
      final h = await open(tester, 'e2', edit: true, repo: repo);
      await tester.enterText(find.byType(TextField), 'Tên mới');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Không lưu được sự kiện'), findsOneWidget);
      expect(h.location, '/calendar/event/e2/edit');
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.title, 'Khách hàng Nhật: demo');
    });

    testWidgets('lưu khi ngoại tuyến: báo "Đã lưu trên máy"', (tester) async {
      await open(tester, 'e2', edit: true, offline: true);
      await tester.enterText(find.byType(TextField), 'Tên mới');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu trên máy — sẽ đồng bộ khi có mạng'), findsOneWidget);
    });

    testWidgets('đóng khi chưa sửa gì: thoát ngay, không hỏi', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.tap(find.bySemanticsLabel('Đóng'));
      await tester.pumpAndSettle();
      expect(h.location, '/calendar/event/e2');
      expect(find.text('Bỏ thay đổi?'), findsNothing);
    });

    testWidgets('đóng khi đã sửa: hỏi; "Tiếp tục sửa" ở lại, "Bỏ thay đổi" thoát và không lưu', (tester) async {
      final h = await open(tester, 'e2', edit: true);
      await tester.enterText(find.byType(TextField), 'Đã sửa dở');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi?'), findsOneWidget);
      await tester.tap(find.text('Tiếp tục sửa'));
      await tester.pumpAndSettle();
      expect(h.location, '/calendar/event/e2/edit');
      await tester.tap(find.bySemanticsLabel('Đóng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bỏ thay đổi'));
      await tester.pumpAndSettle();
      expect(h.location, '/calendar/event/e2');
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.title, 'Khách hàng Nhật: demo');
    });

    testWidgets('người khác vừa sửa: hiện hộp thoại xung đột; "Giữ bản của tôi" ghi đè có chủ ý', (tester) async {
      final repo = FakeCalendarRepository();
      final h = await open(tester, 'e2', edit: true, repo: repo);
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh');
      await tester.enterText(find.byType(TextField), 'Bản của tôi');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(find.text('Sự kiện đã được sửa ở nơi khác'), findsOneWidget);
      expect(find.textContaining('Bản mới có tên “Bản của Linh”'), findsOneWidget);
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.title, 'Bản của tôi');
      expect(h.location, '/calendar/event/e2');
      expect(find.text('Đã lưu thay đổi'), findsOneWidget);
    });

    testWidgets('xung đột: "Dùng bản mới" bỏ thay đổi của tôi và hiện bản mới', (tester) async {
      final repo = FakeCalendarRepository();
      final h = await open(tester, 'e2', edit: true, repo: repo);
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh');
      await tester.enterText(find.byType(TextField), 'Bản của tôi');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dùng bản mới'));
      await tester.pumpAndSettle();
      expect(h.location, '/calendar/event/e2');
      expect(find.text('Bản của Linh'), findsOneWidget);
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.title, 'Bản của Linh');
    });

    testWidgets('xung đột: "Để sau" ở lại trang sửa, nội dung đang gõ còn nguyên, lưu lại vẫn hỏi', (tester) async {
      final repo = FakeCalendarRepository();
      final h = await open(tester, 'e2', edit: true, repo: repo);
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh');
      await tester.enterText(find.byType(TextField), 'Bản của tôi');
      await tester.pump();
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(h.location, '/calendar/event/e2/edit');
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Bản của tôi');
      await tester.tap(find.text('Lưu sự kiện'));
      await tester.pumpAndSettle();
      expect(find.text('Sự kiện đã được sửa ở nơi khác'), findsOneWidget);
    });

    testWidgets('xóa khi người khác vừa sửa: cảnh báo, chưa xóa; "Vẫn xóa" mới xóa bản mới', (tester) async {
      final repo = FakeCalendarRepository();
      final h = await open(tester, 'e2', repo: repo);
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh');
      await tester.tap(find.text('Xóa').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.widgetWithText(GestureDetector, 'Xóa').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Sự kiện vừa được sửa ở nơi khác (“Bản của Linh”)'), findsOneWidget);
      expect(h.container.read(calendarProvider).value!.eventById('e2')!.title, 'Bản của Linh');
      await tester.tap(find.text('Vẫn xóa'));
      await tester.pumpAndSettle();
      expect(h.container.read(calendarProvider).value!.eventById('e2'), isNull);
      expect(find.text('Đã xóa “Bản của Linh”'), findsOneWidget);
    });

    testWidgets('người xem: ô bị khóa, có thông báo, không có nút Lưu', (tester) async {
      await open(tester, 'e2', edit: true, role: WorkspaceRole.viewer);
      expect(find.text('Bạn chỉ có quyền xem lịch nên các ô bên dưới bị khóa.'), findsOneWidget);
      expect(find.text('Lưu sự kiện'), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });

    testWidgets('sự kiện không còn: trang sửa báo không mở được', (tester) async {
      await open(tester, 'khong-co', edit: true);
      expect(find.text('Chưa mở được sự kiện'), findsOneWidget);
    });
  });
}

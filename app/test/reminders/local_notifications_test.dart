import 'dart:async';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/local_notifications.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
final now = DateTime.utc(2026, 11, 20, 8);

CalendarEvent ev(String id, {String title = 'Họp tuần', DateTime? start, String tz = vn, List<int> reminders = const [10], String? rrule}) => CalendarEvent.timed(
      id: id,
      title: title,
      startUtc: start ?? DateTime.utc(2026, 11, 21, 2),
      endUtc: (start ?? DateTime.utc(2026, 11, 21, 2)).add(const Duration(hours: 1)),
      tz: tz,
      reminders: reminders,
      rrule: rrule,
    );

Reminder rem(String eventId, {String title = 'Họp'}) => Reminder(eventId: eventId, title: title, occurrenceStartUtc: DateTime.utc(2026, 11, 21, 2), fireAtUtc: DateTime.utc(2026, 11, 21, 1, 50), minutesBefore: 10);

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q149 (R0): nhắc hẹn cục bộ thật cho bản release: lên lịch qua cổng thông báo, quyền OS, chạm thông báo mở đúng màn.
void main() {
  group('notificationIdOf', () {
    test('ổn định, dương 31 bit và khác nhau cho id khác nhau', () {
      final a = notificationIdOf('e1@1@10@abc'), b = notificationIdOf('e1@1@60@abc');
      expect(a, notificationIdOf('e1@1@10@abc'));
      expect(a, isNot(b));
      for (final id in [a, b, notificationIdOf(''), notificationIdOf('Họp 会議')]) {
        expect(id, inInclusiveRange(0, 0x7fffffff));
      }
    });
  });

  group('routeForReminder / routeForPayload', () {
    test('sự kiện mở /calendar/event/:id (mã hóa ký tự lạ); việc có hạn mở lịch ngày', () {
      expect(routeForReminder(rem('e1')), '/calendar/event/e1');
      expect(routeForReminder(rem('a b/c')), '/calendar/event/a%20b%2Fc');
      expect(routeForReminder(rem('task:t9')), '/calendar/day');
    });
    test('chỉ chấp nhận đường dẫn nội bộ đã biết; payload lạ, rỗng, đường dẫn ngoài bị bỏ', () {
      expect(routeForPayload(encodePayload(rem('e1'))), '/calendar/event/e1');
      expect(routeForPayload(encodePayload(rem('task:t9'))), '/calendar/day');
      expect(routeForPayload(null), isNull);
      expect(routeForPayload(''), isNull);
      expect(routeForPayload('khong-phai-json'), isNull);
      expect(routeForPayload('{"rid":"x","route":"https://evil.example/x"}'), isNull);
      expect(routeForPayload('{"rid":"x","route":"/settings/workspace/delete"}'), isNull);
      expect(routeForPayload('{"rid":"x","route":"/calendar/event/../../settings"}'), isNull);
    });
  });

  group('LocalNotificationScheduler (cổng thông báo giả)', () {
    late FakeNotificationsGateway gw;
    late LocalNotificationScheduler sched;
    setUp(() {
      gw = FakeNotificationsGateway();
      sched = LocalNotificationScheduler(gw);
    });

    test('schedule: đúng id số, giờ UTC, chỉ tiêu đề (không có nội dung), payload mang id và đường dẫn', () async {
      final r = rem('e1', title: 'Họp kế hoạch');
      await sched.schedule(r);
      final s = gw.scheduled.single;
      expect(s.id, notificationIdOf(r.id));
      expect(s.title, 'Họp kế hoạch');
      expect(s.body, isNull);
      expect(s.fireAtUtc, DateTime.utc(2026, 11, 21, 1, 50));
      expect(s.fireAtUtc.isUtc, isTrue);
      expect(routeForPayload(s.payload), '/calendar/event/e1');
      expect(await sched.pendingIds(), {r.id});
    });

    test('pendingIds đọc id lần nhắc từ payload; bỏ qua thông báo không do ta lên lịch (payload rỗng/lạ)', () async {
      await sched.schedule(rem('e1'));
      gw.addForeign(id: 77, payload: null);
      gw.addForeign(id: 78, payload: 'rác');
      expect(await sched.pendingIds(), {rem('e1').id});
    });

    test('cancel hủy đúng thông báo theo id số', () async {
      final r = rem('e1');
      await sched.schedule(r);
      await sched.cancel(r.id);
      expect(gw.scheduled, isEmpty);
      expect(gw.cancelledIds, [notificationIdOf(r.id)]);
    });

    test('lên lịch lại cùng lần nhắc thì thay thế, không nhân đôi', () async {
      await sched.schedule(rem('e1'));
      await sched.schedule(rem('e1'));
      expect(gw.scheduled, hasLength(1));
    });
  });

  group('với ReminderCoordinator (luồng đầy đủ qua cổng giả)', () {
    late FakeNotificationsGateway gw;
    late ReminderCoordinator coord;
    setUp(() {
      gw = FakeNotificationsGateway(enabled: true);
      final perm = LocalNotificationPermissionService(gw, store: MemoryAskedStore());
      coord = ReminderCoordinator(scheduler: LocalNotificationScheduler(gw), gate: ReminderPermissionGate(perm));
    });

    test('tạo sự kiện có nhắc: đúng một lịch ở giờ UTC đúng, kể cả múi giờ khác múi giờ máy (Tokyo 09:00 − 10 phút)', () async {
      final tokyo = ev('t', start: DateTime.utc(2026, 11, 21, 0), tz: 'Asia/Tokyo');
      await coord.sync([tokyo], now: now, viewerTz: vn);
      expect(gw.scheduled, hasLength(1));
      expect(gw.scheduled.single.fireAtUtc, DateTime.utc(2026, 11, 20, 23, 50));
    });

    test('sửa giờ thay lịch cũ bằng lịch mới; xóa sự kiện hủy lịch', () async {
      await coord.sync([ev('a')], now: now, viewerTz: vn);
      final old = gw.scheduled.single.fireAtUtc;
      await coord.sync([ev('a', start: DateTime.utc(2026, 11, 22, 2))], now: now, viewerTz: vn);
      expect(gw.scheduled, hasLength(1));
      expect(gw.scheduled.single.fireAtUtc, isNot(old));
      await coord.sync(const [], now: now, viewerTz: vn);
      expect(gw.scheduled, isEmpty);
    });

    test('sự kiện lặp lên lịch nhiều lần kế tiếp trong giới hạn', () async {
      await coord.sync([ev('w', rrule: 'FREQ=WEEKLY;COUNT=4')], now: now, viewerTz: vn);
      expect(gw.scheduled.length, inInclusiveRange(2, 4));
      expect({for (final s in gw.scheduled) s.fireAtUtc}.length, gw.scheduled.length, reason: 'mỗi lần một giờ khác nhau');
    });

    test('thông báo chứa tiêu đề sự kiện, không có nội dung nào khác', () async {
      await coord.sync([ev('a', title: 'Họp kín')], now: now, viewerTz: vn);
      expect(gw.scheduled.single.title, 'Họp kín');
      expect(gw.scheduled.single.body, isNull);
    });
  });

  group('LocalNotificationPermissionService', () {
    test('đang bật → đã cấp; chưa bật và chưa hỏi → chưa quyết định; chưa bật nhưng đã hỏi → bị từ chối', () async {
      final store = MemoryAskedStore();
      final gw = FakeNotificationsGateway(enabled: false);
      final s = LocalNotificationPermissionService(gw, store: store);
      expect(await s.status(), ReminderPermission.notDetermined);
      store.markAsked();
      expect(await s.status(), ReminderPermission.denied);
      gw.enabled = true;
      expect(await s.status(), ReminderPermission.granted);
    });
    test('request: ghi nhớ đã hỏi; được cấp → granted, từ chối → denied', () async {
      final store = MemoryAskedStore();
      final gw = FakeNotificationsGateway(enabled: false)..grantOnRequest = false;
      final s = LocalNotificationPermissionService(gw, store: store);
      expect(await s.request(), ReminderPermission.denied);
      expect(store.wasAsked(), isTrue);
      gw.grantOnRequest = true;
      expect(await s.request(), ReminderPermission.granted);
    });
    test('openSettings gọi cổng', () async {
      final gw = FakeNotificationsGateway();
      await LocalNotificationPermissionService(gw, store: MemoryAskedStore()).openSettings();
      expect(gw.openSettingsCalls, 1);
    });
    test('từ chối quyền: không lên lịch gì và gate báo cần xử lý', () async {
      final gw = FakeNotificationsGateway(enabled: false);
      final perm = LocalNotificationPermissionService(gw, store: MemoryAskedStore());
      final c = ReminderCoordinator(scheduler: LocalNotificationScheduler(gw), gate: ReminderPermissionGate(perm));
      expect(await c.sync([ev('a')], now: now, viewerTz: vn), isNull);
      expect(gw.scheduled, isEmpty);
      expect(await c.permission(), GateOutcome.showPrimer);
      gw.grantOnRequest = false;
      expect(await c.requestAfterPrimer(), GateOutcome.declined);
    });
  });

  group('providers', () {
    ProviderContainer make({required bool release, FakeNotificationsGateway? gw}) {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(release), if (gw != null) notificationsGatewayProvider.overrideWithValue(gw)]);
      addTearDown(c.dispose);
      return c;
    }

    test('release: bộ lập lịch và dịch vụ quyền là bản thật (không null, không phải bản giả); coordinator khả dụng', () {
      final c = make(release: true, gw: FakeNotificationsGateway());
      expect(c.read(reminderSchedulerProvider), isA<LocalNotificationScheduler>());
      expect(c.read(reminderPermissionServiceProvider), isA<LocalNotificationPermissionService>());
      expect(c.read(remindersAvailableProvider), isTrue);
    });
    test('debug/test: vẫn là bản giả như trước', () {
      final c = make(release: false);
      expect(c.read(reminderSchedulerProvider), isA<FakeReminderScheduler>());
      expect(c.read(reminderSchedulerProvider), isNot(isA<LocalNotificationScheduler>()));
    });
  });

  group('chạm thông báo mở đúng màn (deep link)', () {
    Future<(ProviderContainer, FakeNotificationsGateway)> boot(WidgetTester tester, {String? launch}) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final gw = FakeNotificationsGateway()..launch = launch;
      await tester.pumpWidget(ProviderScope(
        overrides: [releaseModeProvider.overrideWithValue(true), notificationsGatewayProvider.overrideWithValue(gw), currentRoleProvider.overrideWith(_Owner.new), sessionProvider.overrideWith(_S.new)],
        child: const BestNoteApp(),
      ));
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      return (ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))), gw);
    }

    String loc(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

    testWidgets('chạm khi app đang chạy: mở /calendar/event/:id', (tester) async {
      final (c, gw) = await boot(tester);
      gw.tap(encodePayload(rem('e1')));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(loc(c), '/calendar/event/e1');
    });
    testWidgets('app mở từ thông báo (khởi động nguội): vào đúng màn một lần', (tester) async {
      final (c, _) = await boot(tester, launch: encodePayload(rem('e2')));
      expect(loc(c), '/calendar/event/e2');
    });
    testWidgets('payload lạ bị bỏ, không đổi màn', (tester) async {
      final (c, gw) = await boot(tester);
      final before = loc(c);
      gw.tap('{"rid":"x","route":"https://evil.example"}');
      await tester.pump(const Duration(milliseconds: 300));
      expect(loc(c), before);
    });
  });
}

class _S extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

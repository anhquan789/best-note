import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/event_reminders.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/settle_until.dart';

const vn = 'Asia/Ho_Chi_Minh';
final now = DateTime.utc(2026, 11, 20, 8);

CalendarEvent ev(String id, {List<int> reminders = const [10], int day = 21}) => CalendarEvent.timed(id: id, title: 'Họp $id', startUtc: DateTime.utc(2026, 11, day, 2), endUtc: DateTime.utc(2026, 11, day, 3), tz: vn, reminders: reminders);

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  group('ReminderCoordinator', () {
    late FakeReminderScheduler scheduler;
    ReminderCoordinator make(ReminderPermission p) {
      scheduler = FakeReminderScheduler();
      return ReminderCoordinator(scheduler: scheduler, gate: ReminderPermissionGate(FakeReminderPermissionService(p)));
    }

    test('đã cấp quyền: lập lịch đúng kế hoạch theo lời nhắc của từng sự kiện', () async {
      final c = make(ReminderPermission.granted);
      final r = await c.sync([ev('a', reminders: [10, 60]), ev('b', reminders: const [])], now: now, viewerTz: vn);
      expect((r!.scheduled, r.cancelled), (2, 0));
      expect(scheduler.scheduledReminders.map((x) => (x.eventId, x.minutesBefore)).toSet(), {('a', 10), ('a', 60)});
    });

    test('chạy lại với cùng dữ liệu không làm gì (idempotent)', () async {
      final c = make(ReminderPermission.granted);
      await c.sync([ev('a')], now: now, viewerTz: vn);
      final r = await c.sync([ev('a')], now: now, viewerTz: vn);
      expect((r!.scheduled, r.cancelled), (0, 0));
    });

    test('đổi giờ/đổi số phút/xóa sự kiện: hủy bản cũ và lập bản mới', () async {
      final c = make(ReminderPermission.granted);
      await c.sync([ev('a'), ev('b')], now: now, viewerTz: vn);
      final r1 = await c.sync([ev('a', day: 22), ev('b')], now: now, viewerTz: vn);
      expect((r1!.scheduled, r1.cancelled), (1, 1));
      final r2 = await c.sync([ev('b')], now: now, viewerTz: vn);
      expect((r2!.scheduled, r2.cancelled), (0, 1));
      expect(scheduler.scheduledReminders.map((x) => x.eventId), ['b']);
    });

    test('chưa cấp / bị từ chối / từ chối vĩnh viễn: trả null và không chạm bộ lập lịch', () async {
      for (final p in [ReminderPermission.notDetermined, ReminderPermission.denied, ReminderPermission.permanentlyDenied]) {
        final c = make(p);
        expect(await c.sync([ev('a')], now: now, viewerTz: vn), isNull, reason: '$p');
        expect(scheduler.log, isEmpty, reason: '$p');
      }
    });

    test('hai lần đồng bộ chồng nhau: không xen kẽ, kết quả cuối khớp danh sách MỚI NHẤT, lần bị thay thế trả null', () async {
      final c = make(ReminderPermission.granted);
      final f1 = c.sync([ev('a')], now: now, viewerTz: vn);
      final f2 = c.sync([ev('b')], now: now, viewerTz: vn);
      final f3 = c.sync([ev('c')], now: now, viewerTz: vn);
      final r = await Future.wait([f1, f2, f3]);
      expect(scheduler.scheduledReminders.map((x) => x.eventId), ['c']);
      expect(r[1], isNull, reason: 'bị lần sau thay thế');
      expect(r[2], isNotNull);
    });

    test('một lần đồng bộ đang chạy dở thì lần sau xếp hàng chờ (không bao giờ có hai thao tác chạy song song trên bộ lập lịch)', () async {
      final slow = _SlowScheduler();
      final c = ReminderCoordinator(scheduler: slow, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)));
      final f1 = c.sync([ev('a'), ev('b')], now: now, viewerTz: vn);
      await settleUntil(() => slow.active > 0, atLeast: const Duration(milliseconds: 15)); // lần 1 đã chạy dở
      final f2 = c.sync([ev('c')], now: now, viewerTz: vn);
      await Future.wait([f1, f2]);
      expect(slow.maxActive, 1);
      expect(slow.scheduledReminders.map((x) => x.eventId), ['c']);
    });

    test('lỗi một lần nhắc không chặn các lần khác và được báo trong kết quả', () async {
      final c = make(ReminderPermission.granted);
      final bad = ev('a');
      scheduler.failScheduleFor.add(planEventReminders([bad], now: now, viewerTz: vn).single.id);
      final r = await c.sync([bad, ev('b')], now: now, viewerTz: vn);
      expect(r!.failed.length, 1);
      expect(scheduler.scheduledReminders.map((x) => x.eventId), ['b']);
    });

    test('luồng xin quyền: kiểm tra, xin sau primer, mở Cài đặt', () async {
      final service = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
      final c = ReminderCoordinator(scheduler: FakeReminderScheduler(), gate: ReminderPermissionGate(service));
      expect(await c.permission(), GateOutcome.showPrimer);
      expect(await c.requestAfterPrimer(), GateOutcome.granted);
      expect(await c.permission(), GateOutcome.granted);
      final denied = FakeReminderPermissionService(ReminderPermission.permanentlyDenied, afterSettings: ReminderPermission.granted);
      final c2 = ReminderCoordinator(scheduler: FakeReminderScheduler(), gate: ReminderPermissionGate(denied));
      expect(await c2.permission(), GateOutcome.openSettings);
      expect(await c2.openSettings(), GateOutcome.granted);
    });
  });

  group('đồng bộ tự động theo lịch', () {
    late FakeReminderScheduler scheduler;
    late FakeCalendarRepository repo;

    ProviderContainer make(ReminderPermission p) {
      scheduler = FakeReminderScheduler();
      repo = FakeCalendarRepository(FakeCalendarScenario.empty);
      final c = ProviderContainer(overrides: [
        calendarRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 15)),
        currentRoleProvider.overrideWith(_Role.new),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(p)),
      ]);
      addTearDown(c.dispose);
      c.listen(calendarProvider, (_, _) {});
      c.listen(reminderAutoSyncProvider, (_, _) {});
      return c;
    }

    Future<void> settle([bool Function()? done]) => settleUntil(done ?? () => true, atLeast: const Duration(milliseconds: 600));

    test('tạo/sửa/xóa sự kiện cập nhật lịch nhắc của hệ điều hành', () async {
      final c = make(ReminderPermission.granted);
      await c.read(calendarProvider.future);
      final n = c.read(calendarProvider.notifier);
      final saved = await n.createTimed(title: 'Họp', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: vn, reminders: const [10]);
      await settle(() => scheduler.scheduledReminders.length == 1 && scheduler.scheduledReminders.single.eventId == saved.id);
      expect(scheduler.scheduledReminders.single.eventId, saved.id);
      await n.edit(c.read(calendarProvider).value!.eventById(saved.id)!.copyWith(reminders: const [10, 60]));
      await settle(() => scheduler.scheduledReminders.length == 2);
      expect(scheduler.scheduledReminders.length, 2);
      await n.delete(saved.id);
      await settle(() => scheduler.scheduledReminders.isEmpty);
      expect(scheduler.scheduledReminders, isEmpty);
    });

    test('chưa cấp quyền: không lập lịch gì', () async {
      final c = make(ReminderPermission.denied);
      await c.read(calendarProvider.future);
      await c.read(calendarProvider.notifier).createTimed(title: 'Họp', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: vn, reminders: const [10]);
      await settle();
      expect(scheduler.log, isEmpty);
    });
  });
}

class _SlowScheduler extends FakeReminderScheduler {
  int active = 0, maxActive = 0;

  Future<void> _op(Future<void> Function() body) async {
    active++;
    if (active > maxActive) maxActive = active;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await body();
    active--;
  }

  @override
  Future<void> schedule(Reminder r) => _op(() => super.schedule(r));

  @override
  Future<void> cancel(String id) => _op(() => super.cancel(id));
}


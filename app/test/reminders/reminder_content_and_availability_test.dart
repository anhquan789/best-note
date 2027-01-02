import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';

const vn = 'Asia/Ho_Chi_Minh';
final now = DateTime.utc(2026, 11, 20, 8);

CalendarEvent ev(String id, {String title = 'Họp', List<int> reminders = const [10]}) => CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: vn, reminders: reminders);

Reminder rem(String title) => Reminder(eventId: 'e1', title: title, occurrenceStartUtc: DateTime.utc(2026, 11, 21, 2), fireAtUtc: DateTime.utc(2026, 11, 21, 1, 50), minutesBefore: 10);

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  group('id lần nhắc theo nội dung (đổi tên mà giữ giờ vẫn phải lập lại thông báo)', () {
    test('cùng nội dung → cùng id (ổn định); khác tiêu đề (kể cả Unicode/emoji, hoa-thường) → id khác; id vẫn bắt đầu bằng sự kiện, giờ, số phút', () {
      expect(rem('Họp').id, rem('Họp').id);
      final ids = {rem('Họp').id, rem('Họp tuần').id, rem('họp').id, rem('会議').id, rem('Họp 😀').id, rem('Họp 😃').id, rem('').id};
      expect(ids.length, 7);
      expect(rem('Họp').id, startsWith('e1@${DateTime.utc(2026, 11, 21, 2).millisecondsSinceEpoch}@10@'));
    });

    test('dấu vân tay phân biệt thứ tự ký tự (không phải tổng) và luôn đủ 8 ký tự hex', () {
      expect(contentFingerprint('ab') == contentFingerprint('ba'), isFalse);
      expect(contentFingerprint('Họp tuần') == contentFingerprint('tuần Họp'), isFalse);
      expect(contentFingerprint('f8'), '0d226273', reason: 'giá trị bắt đầu bằng 0 vẫn được đệm đủ 8 ký tự');
      expect(contentFingerprint(''), '811c9dc5');
    });

    test('đổi tên sự kiện, giữ nguyên giờ: thông báo cũ bị hủy, thông báo mới mang tên mới được lập', () async {
      final s = FakeReminderScheduler();
      final c = ReminderCoordinator(scheduler: s, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)));
      await c.sync([ev('a', title: 'Họp cũ')], now: now, viewerTz: vn);
      final r = await c.sync([ev('a', title: 'Họp mới')], now: now, viewerTz: vn);
      expect((r!.scheduled, r.cancelled), (1, 1));
      expect(s.scheduledReminders.single.title, 'Họp mới');
    });

    test('chạy lại cùng danh sách: không làm gì', () async {
      final s = FakeReminderScheduler();
      final c = ReminderCoordinator(scheduler: s, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)));
      await c.sync([ev('a'), ev('b')], now: now, viewerTz: vn);
      s.log.clear();
      final r = await c.sync([ev('a'), ev('b')], now: now, viewerTz: vn);
      expect((r!.scheduled, r.cancelled), (0, 0));
      expect(s.log, isEmpty);
    });

    test('đổi lời nhắc của MỘT sự kiện chỉ ảnh hưởng thông báo của sự kiện đó', () async {
      final s = FakeReminderScheduler();
      final c = ReminderCoordinator(scheduler: s, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)));
      await c.sync([ev('a', reminders: [10]), ev('b', reminders: [10])], now: now, viewerTz: vn);
      s.log.clear();
      await c.sync([ev('a', reminders: [10, 60]), ev('b', reminders: [10])], now: now, viewerTz: vn);
      expect(s.log.length, 1);
      expect(s.log.single, startsWith('schedule a@'));
      await c.sync([ev('a', reminders: [60]), ev('b', reminders: [10])], now: now, viewerTz: vn);
      expect(s.log.skip(1).every((l) => l.contains('a@')), isTrue, reason: 'không đụng tới b');
    });
  });

  group('bản release không âm thầm dùng bản giả', () {
    test('mặc định chỉ cho phép bản giả khi không phải release', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(allowFakeRemindersProvider), !kReleaseMode);
    });

    test('release (kReleaseMode = true) thì không cho phép bản giả', () {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true), notificationsGatewayProvider.overrideWithValue(FakeNotificationsGateway())]);
      addTearDown(c.dispose);
      expect(c.read(allowFakeRemindersProvider), isFalse);
      expect(c.read(remindersAvailableProvider), isTrue); // đã có bản thật (Q149)
      final d = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false)]);
      addTearDown(d.dispose);
      expect(d.read(allowFakeRemindersProvider), isTrue);
    });

    test('không cho phép bản giả và không có dịch vụ nào được cấp: không có bộ điều phối, lời nhắc "chưa khả dụng"', () {
      final c = ProviderContainer(overrides: [
        allowFakeRemindersProvider.overrideWithValue(false),
        reminderSchedulerProvider.overrideWithValue(null),
        reminderPermissionServiceProvider.overrideWithValue(null),
      ]);
      addTearDown(c.dispose);
      expect(c.read(remindersAvailableProvider), isFalse);
      expect(c.read(reminderCoordinatorProvider), isNull);
      expect(c.read(reminderSchedulerProvider), isNull);
      expect(c.read(reminderPermissionServiceProvider), isNull);
    });

    test('cho phép bản giả (debug/test): có bộ điều phối và khả dụng', () {
      final c = ProviderContainer(overrides: [allowFakeRemindersProvider.overrideWithValue(true)]);
      addTearDown(c.dispose);
      expect(c.read(remindersAvailableProvider), isTrue);
      expect(c.read(reminderCoordinatorProvider), isNotNull);
    });

    test('một dịch vụ thật được cấp vào thì dùng được dù không cho phép bản giả', () {
      final c = ProviderContainer(overrides: [
        allowFakeRemindersProvider.overrideWithValue(false),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        reminderPermissionServiceProvider.overrideWithValue(FakeReminderPermissionService(ReminderPermission.granted)),
      ]);
      addTearDown(c.dispose);
      expect(c.read(remindersAvailableProvider), isTrue);
      expect(c.read(reminderCoordinatorProvider), isNotNull);
    });

    test('tự đồng bộ không làm gì (và không lỗi) khi lời nhắc chưa khả dụng', () async {
      final repo = FakeCalendarRepository(FakeCalendarScenario.empty);
      final c = ProviderContainer(overrides: [
        allowFakeRemindersProvider.overrideWithValue(false),
        reminderSchedulerProvider.overrideWithValue(null),
        reminderPermissionServiceProvider.overrideWithValue(null),
        calendarRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 20, 15)),
        currentRoleProvider.overrideWith(_Role.new),
      ]);
      addTearDown(c.dispose);
      c.listen(calendarProvider, (_, _) {});
      c.listen(reminderAutoSyncProvider, (_, _) {});
      await c.read(calendarProvider.future);
      await c.read(calendarProvider.notifier).createTimed(title: 'Họp', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: vn, reminders: const [10]);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(c.read(remindersAvailableProvider), isFalse);
    });
  });
}

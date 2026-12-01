import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

Reminder r(String id, {int hours = 1}) => Reminder(eventId: id.split('@').first, title: 'T $id', occurrenceStartUtc: DateTime.utc(2026, 11, 21, hours), fireAtUtc: DateTime.utc(2026, 11, 21, hours).subtract(const Duration(minutes: 10)), minutesBefore: 10, idOverride: id);

void main() {
  late FakeReminderScheduler s;
  setUp(() => s = FakeReminderScheduler());

  test('lần đầu: lập lịch đủ mọi lần nhắc cần có', () async {
    final res = await syncReminders(s, [r('a@1'), r('b@1'), r('c@1')]);
    expect(res.scheduled, 3);
    expect(res.cancelled, 0);
    expect(await s.pendingIds(), {'a@1', 'b@1', 'c@1'});
  });

  test('chạy lại với cùng danh sách: không làm gì (không lập lịch trùng)', () async {
    final want = [r('a@1'), r('b@1')];
    await syncReminders(s, want);
    s.log.clear();
    final res = await syncReminders(s, want);
    expect((res.scheduled, res.cancelled), (0, 0));
    expect(s.log, isEmpty);
  });

  test('sửa giờ sự kiện (id đổi): hủy lần nhắc cũ và lập lần nhắc mới', () async {
    await syncReminders(s, [r('a@1'), r('b@1')]);
    final res = await syncReminders(s, [r('a@2'), r('b@1')]);
    expect((res.scheduled, res.cancelled), (1, 1));
    expect(await s.pendingIds(), {'a@2', 'b@1'});
  });

  test('xóa sự kiện hoặc loại một lần khỏi chuỗi: lần nhắc tương ứng bị hủy', () async {
    await syncReminders(s, [r('a@1'), r('a@2'), r('b@1')]);
    final res = await syncReminders(s, [r('a@1'), r('b@1')]);
    expect(res.cancelled, 1);
    expect(await s.pendingIds(), {'a@1', 'b@1'});
    await syncReminders(s, const []);
    expect(await s.pendingIds(), isEmpty);
  });

  test('lần nhắc còn sót từ phiên chạy trước (không còn trong danh sách mong muốn) bị hủy', () async {
    await s.schedule(r('cu@1'));
    final res = await syncReminders(s, [r('a@1')]);
    expect(res.cancelled, 1);
    expect(await s.pendingIds(), {'a@1'});
  });

  test('hủy trước, lập lịch sau (giải phóng chỗ cho giới hạn thông báo của hệ điều hành)', () async {
    await syncReminders(s, [r('a@1')]);
    s.log.clear();
    await syncReminders(s, [r('b@1')]);
    expect(s.log, ['cancel a@1', 'schedule b@1']);
  });

  test('một lần lập lịch lỗi không chặn các lần khác; lần sau tự thử lại', () async {
    s.failScheduleFor.add('b@1');
    final res = await syncReminders(s, [r('a@1'), r('b@1'), r('c@1')]);
    expect(res.scheduled, 2);
    expect(res.failed, ['b@1']);
    expect(await s.pendingIds(), {'a@1', 'c@1'});
    s.failScheduleFor.clear();
    final again = await syncReminders(s, [r('a@1'), r('b@1'), r('c@1')]);
    expect(again.scheduled, 1);
    expect(again.failed, isEmpty);
    expect(await s.pendingIds(), {'a@1', 'b@1', 'c@1'});
  });

  test('hủy lỗi: báo lỗi, không sập, lần sau thử hủy lại', () async {
    await syncReminders(s, [r('a@1')]);
    s.failCancelFor.add('a@1');
    final res = await syncReminders(s, const []);
    expect(res.failed, ['a@1']);
    s.failCancelFor.clear();
    await syncReminders(s, const []);
    expect(await s.pendingIds(), isEmpty);
  });

  test('đầu-cuối với tính toán: đổi giờ sự kiện lặp thì chỉ các lần nhắc bị ảnh hưởng đổi', () async {
    final now = DateTime.utc(2026, 11, 20, 8);
    CalendarEvent ev(DateTime start) => CalendarEvent.timed(id: 'w', title: 'Họp', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=DAILY;COUNT=3');
    await syncReminders(s, planReminders([ev(DateTime.utc(2026, 11, 21, 2))], minutesBefore: 10, now: now, viewerTz: 'Asia/Ho_Chi_Minh'));
    expect((await s.pendingIds()).length, 3);
    expect([for (final x in s.scheduledReminders) x.fireAtUtc]..sort(), [DateTime.utc(2026, 11, 21, 1, 50), DateTime.utc(2026, 11, 22, 1, 50), DateTime.utc(2026, 11, 23, 1, 50)]);
    final res = await syncReminders(s, planReminders([ev(DateTime.utc(2026, 11, 21, 3))], minutesBefore: 10, now: now, viewerTz: 'Asia/Ho_Chi_Minh'));
    expect((res.scheduled, res.cancelled), (3, 3));
    final gone = await syncReminders(s, planReminders(const [], minutesBefore: 10, now: now, viewerTz: 'Asia/Ho_Chi_Minh'));
    expect(gone.cancelled, 3);
  });
}

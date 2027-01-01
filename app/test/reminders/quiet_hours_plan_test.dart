import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/reminders/quiet_hours_plan.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
const ny = 'America/New_York';

DateTime vnAt(int d, int h, [int m = 0]) => utcFromWall(DateTime(2026, 12, d, h, m), vn);
Reminder rem(DateTime fire, DateTime start, {int minutes = 10, String id = 'e'}) => Reminder(eventId: id, title: 't', occurrenceStartUtc: start, fireAtUtc: fire, minutesBefore: minutes);
const q = QuietHours(); // 22:00–07:00

/// Giờ yên lặng theo thiết kế gốc (prototype notif-settings.html, Q407): nhắc vẫn đến đúng giờ, chỉ im lặng; không dời, không bỏ.
void main() {
  Reminder one(Reminder r, QuietHours quiet, {String zone = vn}) => applyQuietHours([r], quiet, viewerTz: zone).single;

  void expectSilent(Reminder r, bool silent, {QuietHours quiet = q, String zone = vn}) {
    final out = one(r, quiet, zone: zone);
    expect((out.fireAtUtc, out.silent), (r.fireAtUtc, silent), reason: '${r.fireAtUtc} $zone');
  }

  group('applyQuietHours (giờ Việt Nam, không có giờ mùa hè)', () {
    test('ngoài giờ yên lặng: kêu như thường', () {
      expectSilent(rem(vnAt(10, 7, 50), vnAt(10, 8)), false);
      expectSilent(rem(vnAt(10, 11, 50), vnAt(10, 12)), false);
    });
    test('mốc đầu 22:00 thì im lặng, mốc cuối 07:00 thì kêu (nửa mở)', () {
      expectSilent(rem(vnAt(10, 22), vnAt(11, 9)), true);
      expectSilent(rem(vnAt(10, 7), vnAt(10, 8)), false);
    });
    test('qua nửa đêm, và sự kiện bắt đầu ngay trong giờ yên lặng: vẫn nhắc đúng giờ, im lặng', () {
      expectSilent(rem(vnAt(10, 23, 30), vnAt(11, 9)), true);
      expectSilent(rem(vnAt(10, 6, 20), vnAt(10, 6, 30)), true);
      expectSilent(rem(vnAt(10, 22, 30), vnAt(10, 23)), true);
    });
    test('khoảng trong ngày và theo nửa giờ', () {
      const lunch = QuietHours(start: 13, end: 14), late = QuietHours(start: 22.5, end: 6.5);
      expectSilent(rem(vnAt(10, 13, 30), vnAt(10, 15)), true, quiet: lunch);
      expectSilent(rem(vnAt(10, 22, 15), vnAt(10, 23)), false, quiet: late);
      expectSilent(rem(vnAt(10, 5), vnAt(10, 8)), true, quiet: late);
    });
    test('tắt giờ yên lặng hay đầu trùng cuối: không nhắc nào im lặng', () {
      expectSilent(rem(vnAt(10, 23), vnAt(11, 9)), false, quiet: const QuietHours(enabled: false));
      expectSilent(rem(vnAt(10, 5), vnAt(10, 9)), false, quiet: const QuietHours(start: 5, end: 5));
    });
    test('giữ số lượng và thứ tự, không đổi danh sách gốc, chạy hai lần cho cùng kết quả', () {
      final input = [rem(vnAt(10, 6), vnAt(10, 9), id: 'a'), rem(vnAt(10, 7, 30), vnAt(10, 8), id: 'b')];
      final once = applyQuietHours(input, q, viewerTz: vn);
      expect(once.map((r) => (r.eventId, r.silent)), [('a', true), ('b', false)]);
      expect(once.first.id, isNot(input.first.id), reason: 'bộ lập lịch chỉ so id');
      expect(once.last.id, input.last.id);
      expect(input.map((r) => r.silent), [false, false]);
      expect(applyQuietHours(once, q, viewerTz: vn).map((r) => r.id), once.map((r) => r.id));
      expect(applyQuietHours(const [], q, viewerTz: vn), isEmpty);
    });
  });

  group('giờ mùa hè (New York)', () {
    const night = QuietHours(start: 1, end: 3);

    test('chuyển sang giờ mùa hè 08/03/2026: 01:30 im lặng, 03:30 (sau bước nhảy) thì kêu', () {
      final start = DateTime.utc(2026, 3, 8, 9);
      expectSilent(rem(DateTime.utc(2026, 3, 8, 6, 30), start), true, quiet: night, zone: ny);
      expectSilent(rem(DateTime.utc(2026, 3, 8, 7, 30), start), false, quiet: night, zone: ny);
    });
    test('quay về giờ chuẩn 01/11/2026: cả hai lần 01:30 đều im lặng', () {
      final start = DateTime.utc(2026, 11, 1, 9);
      expectSilent(rem(DateTime.utc(2026, 11, 1, 5, 30), start), true, quiet: night, zone: ny);
      expectSilent(rem(DateTime.utc(2026, 11, 1, 6, 30), start), true, quiet: night, zone: ny);
    });
  });

  group('tính chất bất biến trên nhiều múi giờ và mọi mốc 15 phút quanh các ngày đổi giờ', () {
    final zones = {vn: DateTime.utc(2026, 12, 9), ny: DateTime.utc(2026, 3, 7), 'Europe/London': DateTime.utc(2026, 3, 28), 'Australia/Sydney': DateTime.utc(2026, 4, 3), 'Europe/London#2': DateTime.utc(2026, 10, 24)};
    for (final e in zones.entries) {
      final zone = e.key.split('#').first;
      test('$zone từ ${e.value.toIso8601String().substring(0, 10)}', () {
        for (final quiet in const [QuietHours(), QuietHours(start: 1, end: 3), QuietHours(start: 22.5, end: 6.5), QuietHours(start: 13, end: 14)]) {
          for (var i = 0; i < 4 * 24 * 3; i++) {
            final fire = e.value.add(Duration(minutes: 15 * i));
            expectSilent(rem(fire, fire.add(const Duration(minutes: 30))), quiet.contains(wallTime(fire, zone)), quiet: quiet, zone: zone);
          }
        }
      });
    }
  });

  group('applyNotificationPrefs', () {
    test('loại "lời nhắc" tắt: không lời nhắc nào, dù ngoài giờ yên lặng', () {
      final r = rem(vnAt(10, 12), vnAt(10, 13));
      expect(applyNotificationPrefs([r], const NotificationPrefs().withKind(NotifyKind.reminder, false), viewerTz: vn), isEmpty);
    });
    test('loại khác tắt không ảnh hưởng lời nhắc; bật thì áp giờ yên lặng', () {
      final r = rem(vnAt(10, 6), vnAt(10, 9), minutes: 180);
      final prefs = const NotificationPrefs().withKind(NotifyKind.mention, false);
      expect(applyNotificationPrefs([r], prefs, viewerTz: vn).single.silent, isTrue);
    });
  });

  group('planAllReminders áp lựa chọn thông báo', () {
    CalendarEvent ev(DateTime start) => CalendarEvent.timed(id: 'e1', title: 'Họp sáng', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: vn, reminders: const [60]);
    final now = vnAt(9, 12);

    test('không truyền lựa chọn: như cũ (có lời nhắc lúc 06:30)', () {
      final p = planAllReminders([ev(vnAt(10, 7, 30))], const [], now: now, viewerTz: vn);
      expect(p.single.fireAtUtc, vnAt(10, 6, 30));
    });
    test('có lựa chọn mặc định: lời nhắc 06:30 giữ giờ và im lặng', () {
      final p = planAllReminders([ev(vnAt(10, 7, 30))], const [], now: now, viewerTz: vn, prefs: const NotificationPrefs());
      expect((p.single.fireAtUtc, p.single.silent), (vnAt(10, 6, 30), true));
    });
    test('tắt loại lời nhắc: kế hoạch rỗng', () {
      final p = planAllReminders([ev(vnAt(10, 7, 30))], const [], now: now, viewerTz: vn, prefs: const NotificationPrefs().withKind(NotifyKind.reminder, false));
      expect(p, isEmpty);
    });
  });
}

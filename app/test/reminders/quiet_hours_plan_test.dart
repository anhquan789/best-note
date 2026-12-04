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

/// Lời nhắc không bao giờ rơi vào giờ yên lặng: dời tới hết giờ yên lặng nếu vẫn kịp trước sự kiện, không thì bỏ.
void main() {
  group('applyQuietHours (giờ Việt Nam, không có giờ mùa hè)', () {
    test('ngoài giờ yên lặng: giữ nguyên', () {
      final r = rem(vnAt(10, 7, 50), vnAt(10, 8));
      expect(applyQuietHours([r], q, viewerTz: vn).single.fireAtUtc, r.fireAtUtc);
      final noon = rem(vnAt(10, 11, 50), vnAt(10, 12));
      expect(applyQuietHours([noon], q, viewerTz: vn).single.fireAtUtc, noon.fireAtUtc);
    });
    test('đúng 07:00 là hết giờ yên lặng (nửa mở): giữ nguyên; 22:00 thì còn trong giờ yên lặng', () {
      final seven = rem(vnAt(10, 7), vnAt(10, 8));
      expect(applyQuietHours([seven], q, viewerTz: vn).single.fireAtUtc, seven.fireAtUtc);
      final ten = rem(vnAt(10, 22), vnAt(11, 9));
      expect(applyQuietHours([ten], q, viewerTz: vn).single.fireAtUtc, vnAt(11, 7));
    });
    test('nhắc lúc 06:30 cho sự kiện 07:30: dời tới 07:00', () {
      final r = rem(vnAt(10, 6, 30), vnAt(10, 7, 30), minutes: 60);
      final out = applyQuietHours([r], q, viewerTz: vn).single;
      expect(out.fireAtUtc, vnAt(10, 7));
      expect(out.id, r.id, reason: 'id theo sự kiện/lần xảy ra/số phút nên không đổi');
    });
    test('dời qua nửa đêm: nhắc 23:30 ngày 10 cho sự kiện 09:00 ngày 11 → 07:00 ngày 11', () {
      final r = rem(vnAt(10, 23, 30), vnAt(11, 9), minutes: 570);
      expect(applyQuietHours([r], q, viewerTz: vn).single.fireAtUtc, vnAt(11, 7));
    });
    test('sự kiện bắt đầu ngay trong giờ yên lặng (06:30): bỏ lời nhắc, không nhắc vào giờ ngủ', () {
      expect(applyQuietHours([rem(vnAt(10, 6, 20), vnAt(10, 6, 30))], q, viewerTz: vn), isEmpty);
      expect(applyQuietHours([rem(vnAt(10, 22, 30), vnAt(10, 23))], q, viewerTz: vn), isEmpty);
    });
    test('dời tới đúng lúc sự kiện bắt đầu (07:00) vẫn kịp: giữ', () {
      final r = rem(vnAt(10, 6, 30), vnAt(10, 7), minutes: 30);
      expect(applyQuietHours([r], q, viewerTz: vn).single.fireAtUtc, vnAt(10, 7));
    });
    test('tắt giờ yên lặng hoặc bắt đầu = kết thúc: không đổi gì', () {
      final r = rem(vnAt(10, 3), vnAt(10, 4));
      expect(applyQuietHours([r], const QuietHours(enabled: false), viewerTz: vn).single.fireAtUtc, r.fireAtUtc);
      expect(applyQuietHours([r], const QuietHours(start: 5, end: 5), viewerTz: vn).single.fireAtUtc, r.fireAtUtc);
    });
    test('khoảng yên lặng trong ngày (13:00–14:00) và theo nửa giờ (22:30–06:30)', () {
      const lunch = QuietHours(start: 13, end: 14);
      expect(applyQuietHours([rem(vnAt(10, 13, 30), vnAt(10, 15))], lunch, viewerTz: vn).single.fireAtUtc, vnAt(10, 14));
      const late = QuietHours(start: 22.5, end: 6.5);
      expect(applyQuietHours([rem(vnAt(10, 22, 15), vnAt(10, 23))], late, viewerTz: vn).single.fireAtUtc, vnAt(10, 22, 15));
      expect(applyQuietHours([rem(vnAt(10, 5), vnAt(10, 8))], late, viewerTz: vn).single.fireAtUtc, vnAt(10, 6, 30));
    });
    test('kết quả sắp theo giờ nhắc; danh sách rỗng thì rỗng; không đổi danh sách gốc', () {
      final a = rem(vnAt(10, 6), vnAt(10, 9), minutes: 180, id: 'a'); // → 07:00
      final b = rem(vnAt(10, 7, 30), vnAt(10, 8), id: 'b');
      final input = [a, b];
      final out = applyQuietHours(input, q, viewerTz: vn);
      expect(out.map((r) => r.eventId), ['a', 'b']);
      expect(out.map((r) => r.fireAtUtc), [vnAt(10, 7), vnAt(10, 7, 30)]);
      expect(input.map((r) => r.fireAtUtc), [vnAt(10, 6), vnAt(10, 7, 30)]);
      expect(applyQuietHours(const [], q, viewerTz: vn), isEmpty);
    });
    test('chạy hai lần cho cùng kết quả (idempotent)', () {
      final r = [rem(vnAt(10, 6), vnAt(10, 9), minutes: 180), rem(vnAt(10, 23), vnAt(11, 9), minutes: 600)];
      final once = applyQuietHours(r, q, viewerTz: vn);
      expect(applyQuietHours(once, q, viewerTz: vn).map((x) => x.fireAtUtc), once.map((x) => x.fireAtUtc));
    });
  });

  group('giờ mùa hè (New York)', () {
    const night = QuietHours(start: 1, end: 3);
    DateTime nyAt(int mo, int d, int h, [int m = 0]) => utcFromWall(DateTime(2026, mo, d, h, m), ny);

    test('chuyển sang giờ mùa hè 08/03/2026: 01:30 (giờ chuẩn) dời tới 03:00 giờ mùa hè = 07:00 UTC', () {
      final fire = DateTime.utc(2026, 3, 8, 6, 30); // 01:30 EST
      final start = DateTime.utc(2026, 3, 8, 7, 30); // 03:30 EDT
      final out = applyQuietHours([rem(fire, start, minutes: 60)], night, viewerTz: ny).single;
      expect(out.fireAtUtc, DateTime.utc(2026, 3, 8, 7));
      expect(wallTime(out.fireAtUtc, ny).hour, 3);
    });
    test('quay về giờ chuẩn 01/11/2026: cả hai lần 01:30 đều dời tới 03:00 giờ chuẩn = 08:00 UTC', () {
      final start = DateTime.utc(2026, 11, 1, 9);
      for (final fire in [DateTime.utc(2026, 11, 1, 5, 30), DateTime.utc(2026, 11, 1, 6, 30)]) {
        final out = applyQuietHours([rem(fire, start, minutes: 90)], night, viewerTz: ny).single;
        expect(out.fireAtUtc, DateTime.utc(2026, 11, 1, 8), reason: '$fire');
      }
    });
    test('khoảng yên lặng 02:00–03:00 trùng khoảng nhảy giờ: 01:59 EST vẫn ngoài, kết quả không rơi vào giờ yên lặng', () {
      const gap = QuietHours(start: 2, end: 3);
      final fire = DateTime.utc(2026, 3, 8, 6, 59); // 01:59 EST
      expect(applyQuietHours([rem(fire, DateTime.utc(2026, 3, 8, 9))], gap, viewerTz: ny).single.fireAtUtc, fire);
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
            for (final lead in const [0, 30, 120, 600]) {
              final start = fire.add(Duration(minutes: lead));
              final out = applyQuietHours([rem(fire, start, minutes: lead)], quiet, viewerTz: zone);
              if (out.isEmpty) continue;
              final r = out.single;
              expect(quiet.contains(wallTime(r.fireAtUtc, zone)), isFalse, reason: '$zone ${r.fireAtUtc} nằm trong giờ yên lặng ${quiet.start}-${quiet.end}');
              expect(r.fireAtUtc.isBefore(fire), isFalse, reason: 'không nhắc sớm hơn dự định');
              expect(r.fireAtUtc.isAfter(start), isFalse, reason: 'không nhắc sau khi sự kiện bắt đầu');
            }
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
      expect(applyNotificationPrefs([r], prefs, viewerTz: vn).single.fireAtUtc, vnAt(10, 7));
    });
  });

  group('planAllReminders áp lựa chọn thông báo', () {
    CalendarEvent ev(DateTime start) => CalendarEvent.timed(id: 'e1', title: 'Họp sáng', startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: vn, reminders: const [60]);
    final now = vnAt(9, 12);

    test('không truyền lựa chọn: như cũ (có lời nhắc lúc 06:30)', () {
      final p = planAllReminders([ev(vnAt(10, 7, 30))], const [], now: now, viewerTz: vn);
      expect(p.single.fireAtUtc, vnAt(10, 6, 30));
    });
    test('có lựa chọn mặc định: lời nhắc 06:30 dời tới 07:00', () {
      final p = planAllReminders([ev(vnAt(10, 7, 30))], const [], now: now, viewerTz: vn, prefs: const NotificationPrefs());
      expect(p.single.fireAtUtc, vnAt(10, 7));
    });
    test('tắt loại lời nhắc: kế hoạch rỗng', () {
      final p = planAllReminders([ev(vnAt(10, 7, 30))], const [], now: now, viewerTz: vn, prefs: const NotificationPrefs().withKind(NotifyKind.reminder, false));
      expect(p, isEmpty);
    });
  });
}

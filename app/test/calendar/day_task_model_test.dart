import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh', jp = 'Asia/Tokyo', ny = 'America/New_York', utc = 'UTC';

DayTask timed(DateTime wall, String zone) => DayTask.timed(id: 't', title: 'Nộp báo giá', dueUtc: utcFromWall(wall, zone), tz: zone);

void main() {
  group('việc chỉ có ngày (ngày thuần)', () {
    final t = DayTask.dated(id: 'd', title: 'x', dueDate: DateTime(2026, 10, 28, 23, 59));

    test('lưu dạng ngày UTC, bỏ giờ nhập vào', () {
      expect(t.dueDate, DateTime.utc(2026, 10, 28));
      expect(t.hasTime, isFalse);
    });

    test('mọi người xem thấy CÙNG một ngày dù ở múi giờ nào, và không có giờ', () {
      for (final z in [vn, jp, ny, utc, 'Pacific/Kiritimati', 'Pacific/Pago_Pago']) {
        expect(t.dayIn(z), DateTime(2026, 10, 28), reason: z);
        expect(t.minutesIn(z), isNull, reason: z);
      }
    });
  });

  group('việc có giờ (UTC + múi giờ)', () {
    // "Nộp báo giá 15:00" do người ở Việt Nam đặt.
    final t = timed(DateTime(2026, 10, 28, 15), vn);

    test('người xem UTC+7 thấy 15:00, UTC+9 thấy 17:00 cùng ngày', () {
      expect(t.minutesIn(vn), 15 * 60);
      expect(t.minutesIn(jp), 17 * 60);
      expect(t.dayIn(vn), DateTime(2026, 10, 28));
      expect(t.dayIn(jp), DateTime(2026, 10, 28));
    });

    test('đổi múi giờ qua nửa đêm: 23:00 Việt Nam là 01:00 ngày hôm sau ở Nhật và 12:00 cùng ngày ở New York (EDT)', () {
      final late = timed(DateTime(2026, 10, 28, 23), vn);
      expect(late.dayIn(vn), DateTime(2026, 10, 28));
      expect(late.dayIn(jp), DateTime(2026, 10, 29));
      expect(late.minutesIn(jp), 60);
      expect(late.dayIn(ny), DateTime(2026, 10, 28));
      expect(late.minutesIn(ny), 12 * 60);
    });

    test('lùi ngày: 03:00 Nhật ngày 29 là 01:00 Việt Nam... và 14:00 ngày 28 ở New York', () {
      final early = timed(DateTime(2026, 10, 29, 3), jp);
      expect(early.dayIn(jp), DateTime(2026, 10, 29));
      expect(early.dayIn(vn), DateTime(2026, 10, 29));
      expect(early.minutesIn(vn), 60);
      expect(early.dayIn(ny), DateTime(2026, 10, 28));
      expect(early.minutesIn(ny), 14 * 60);
    });

    test('chuyển giờ mùa hè New York: 09:00 ngày 8/3 (EDT) và ngày 7/3 (EST) cách Hà Nội khác nhau', () {
      final est = timed(DateTime(2026, 3, 7, 9), ny); // UTC−5 → 14:00 UTC
      final edt = timed(DateTime(2026, 3, 8, 9), ny); // UTC−4 → 13:00 UTC
      expect(est.dueUtc, DateTime.utc(2026, 3, 7, 14));
      expect(edt.dueUtc, DateTime.utc(2026, 3, 8, 13));
      expect(est.minutesIn(vn), 21 * 60);
      expect(edt.minutesIn(vn), 20 * 60);
      expect(edt.minutesIn(ny), 9 * 60, reason: 'giờ tường ở New York vẫn 09:00 dù đã chuyển giờ');
    });
  });

  group('đặt/bỏ giờ', () {
    test('đặt giờ cho việc chỉ có ngày: lấy ngày theo lịch của người đặt, tz = múi giờ người đặt', () {
      final d = DayTask.dated(id: 'd', title: 'x', dueDate: DateTime(2026, 10, 28));
      final t = d.withTime(15 * 60, vn);
      expect(t.hasTime, isTrue);
      expect(t.tz, vn);
      expect(t.dueUtc, DateTime.utc(2026, 10, 28, 8));
      expect(t.minutesIn(jp), 17 * 60);
    });

    test('đổi giờ việc có giờ: giữ ngày theo lịch của người đổi', () {
      // Người ở Nhật thấy việc ngày 29 01:00; đặt lại 09:00 thì ngày vẫn là 29 theo lịch của họ.
      final late = timed(DateTime(2026, 10, 28, 23), vn);
      final moved = late.withTime(9 * 60, jp);
      expect(moved.dayIn(jp), DateTime(2026, 10, 29));
      expect(moved.minutesIn(jp), 9 * 60);
      expect(moved.tz, jp);
    });

    test('bỏ giờ: thành ngày thuần theo lịch của người bỏ giờ (mọi người sau đó thấy cùng ngày)', () {
      final late = timed(DateTime(2026, 10, 28, 23), vn);
      final d = late.withoutTime(jp);
      expect(d.hasTime, isFalse);
      expect(d.dayIn(vn), DateTime(2026, 10, 29));
      expect(d.dayIn(ny), DateTime(2026, 10, 29));
    });

    test('copyWith giữ nguyên dạng và thời điểm, chỉ đổi tên/xong/revision', () {
      final t = timed(DateTime(2026, 10, 28, 15), vn).copyWith(title: 'Mới', done: true, revision: 3);
      expect(t.hasTime, isTrue);
      expect(t.dueUtc, DateTime.utc(2026, 10, 28, 8));
      expect((t.title, t.done, t.revision), ('Mới', true, 3));
    });
  });
}

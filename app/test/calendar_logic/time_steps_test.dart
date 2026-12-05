import 'package:best_note/data/calendar/time_steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('snapToStep', () {
    test('làm tròn về bội 15 gần nhất', () {
      expect(snapToStep(0), 0);
      expect(snapToStep(7), 0);
      expect(snapToStep(8), 15);
      expect(snapToStep(22), 15);
      expect(snapToStep(23), 30);
      expect(snapToStep(545), 540);
      expect(snapToStep(548), 555);
    });
    test('kẹp trong 00:00..23:45', () {
      expect(snapToStep(-5), 0);
      expect(snapToStep(1439), 1425);
      expect(snapToStep(1440), 1425);
      expect(snapToStep(5000), 1425);
    });
  });

  group('retimeStart', () {
    test('giữ nguyên độ dài khi dời giờ bắt đầu', () {
      expect(retimeStart(const DayRange(540, 600), 600), const DayRange(600, 660));
      expect(retimeStart(const DayRange(540, 630), 480), const DayRange(480, 570));
    });
    test('giờ kết thúc không vượt 24:00', () {
      expect(retimeStart(const DayRange(1380, 1440), 1410), const DayRange(1410, 1440));
    });
    test('khoảng đang không hợp lệ thì dùng độ dài tối thiểu 15 phút', () {
      expect(retimeStart(const DayRange(600, 540), 480), const DayRange(480, 495));
    });
    test('giờ bắt đầu được làm tròn 15 phút', () {
      expect(retimeStart(const DayRange(540, 600), 607), const DayRange(600, 660));
    });
  });

  group('retimeEnd', () {
    test('đặt giờ kết thúc, làm tròn 15 phút, tối thiểu 00:15', () {
      expect(retimeEnd(const DayRange(540, 600), 667), const DayRange(540, 660));
      expect(retimeEnd(const DayRange(0, 60), 0), const DayRange(0, 15));
    });
    test('cho phép không hợp lệ (kết thúc trước bắt đầu) để giao diện báo lỗi', () {
      final r = retimeEnd(const DayRange(600, 660), 540);
      expect(r.valid, isFalse);
      expect(r.start, 600);
    });
  });

  group('effectiveWallMinutes (khoảng nhảy giờ mùa hè)', () {
    final ny = DateTime(2026, 3, 8); // New York nhảy 02:00 → 03:00
    final berlin = DateTime(2026, 3, 29); // Berlin nhảy 02:00 → 03:00
    test('giờ rơi vào khoảng nhảy được đẩy tới sau khoảng nhảy', () {
      expect(effectiveWallMinutes(ny, 2 * 60 + 30, 'America/New_York'), 3 * 60 + 30);
      expect(effectiveWallMinutes(ny, 2 * 60, 'America/New_York'), 3 * 60);
      expect(effectiveWallMinutes(ny, 2 * 60 + 15, 'America/New_York'), 3 * 60 + 15);
      expect(effectiveWallMinutes(berlin, 2 * 60 + 45, 'Europe/Berlin'), 3 * 60 + 45);
    });
    test('giờ sát hai phía khoảng nhảy giữ nguyên', () {
      expect(effectiveWallMinutes(ny, 1 * 60 + 45, 'America/New_York'), 1 * 60 + 45);
      expect(effectiveWallMinutes(ny, 3 * 60, 'America/New_York'), 3 * 60);
    });
    test('ngày thường cùng múi giờ không đổi', () {
      expect(effectiveWallMinutes(DateTime(2026, 3, 9), 2 * 60 + 30, 'America/New_York'), 2 * 60 + 30);
    });
    test('múi giờ không có giờ mùa hè không bao giờ đổi', () {
      for (final m in [0, 150, 780, 1425]) {
        expect(effectiveWallMinutes(ny, m, 'Asia/Ho_Chi_Minh'), m);
      }
    });
    test('giờ xảy ra hai lần (đồng hồ lùi) giữ nguyên', () {
      expect(effectiveWallMinutes(DateTime(2026, 11, 1), 1 * 60 + 30, 'America/New_York'), 1 * 60 + 30);
    });
  });
}

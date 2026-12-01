import 'package:best_note/core/utils/drag_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('snapMinutes: làm tròn về bước 15 phút và kẹp trong ngày', () {
    // (đầu vào, kỳ vọng)
    final cases = <(int, int)>[(0, 0), (7, 0), (8, 15), (14, 15), (22, 15), (23, 30), (540, 540), (547, 540), (548, 555), (1425, 1425), (1432, 1425), (1433, 1440), (1439, 1440), (1440, 1440), (2000, 1440), (-5, 0), (-100, 0)];
    for (final (m, want) in cases) {
      test('$m → $want', () => expect(snapMinutes(m), want));
    }

    test('bước khác: 5 phút và 30 phút; bước không hợp lệ (<= 0) dùng 15', () {
      expect(snapMinutes(17, step: 5), 15);
      expect(snapMinutes(18, step: 5), 20);
      expect(snapMinutes(44, step: 30), 30);
      expect(snapMinutes(46, step: 30), 60);
      expect(snapMinutes(22, step: 0), 15);
      expect(snapMinutes(22, step: -3), 15);
    });
  });

  group('minutesFromDy: tọa độ dọc → phút trong ngày', () {
    test('lưới thường (64 điểm/giờ): các mốc chuẩn', () {
      expect(minutesFromDy(0, hourHeight: 64), 0);
      expect(minutesFromDy(64, hourHeight: 64), 60);
      expect(minutesFromDy(96, hourHeight: 64), 90);
      expect(minutesFromDy(70, hourHeight: 64), 60, reason: '65,6 phút gần 60 hơn 75');
      expect(minutesFromDy(72, hourHeight: 64), 75, reason: '67,5 phút: đúng nửa bước làm tròn lên');
    });

    test('lưới dày (56 điểm/giờ)', () {
      expect(minutesFromDy(56, hourHeight: 56), 60);
      expect(minutesFromDy(28, hourHeight: 56), 30);
    });

    test('kẹp hai đầu: trên đầu ngày là 0, quá cuối ngày là 1440', () {
      expect(minutesFromDy(-50, hourHeight: 64), 0);
      expect(minutesFromDy(24 * 64.0, hourHeight: 64), 1440);
      expect(minutesFromDy(24 * 64.0 + 500, hourHeight: 64), 1440);
    });

    test('chiều cao giờ không hợp lệ (<= 0) không chia cho 0: trả 0', () {
      expect(minutesFromDy(100, hourHeight: 0), 0);
      expect(minutesFromDy(100, hourHeight: -1), 0);
    });
  });

  group('moveRange: kéo cả sự kiện, giữ nguyên độ dài', () {
    test('kéo xuống 30 phút / lên 45 phút', () {
      expect(moveRange(540, 600, deltaDy: 32, hourHeight: 64), (570, 630));
      expect(moveRange(540, 600, deltaDy: -48, hourHeight: 64), (495, 555));
    });

    test('không vượt cuối ngày: sự kiện dừng sát 24:00, vẫn giữ độ dài', () {
      expect(moveRange(1320, 1380, deltaDy: 640, hourHeight: 64), (1380, 1440));
    });

    test('không vượt đầu ngày: dừng sát 00:00, vẫn giữ độ dài', () {
      expect(moveRange(60, 150, deltaDy: -640, hourHeight: 64), (0, 90));
    });

    test('sự kiện lệch lưới (9:07–10:07) được bám về lưới sau khi kéo', () {
      final r = moveRange(547, 607, deltaDy: 0, hourHeight: 64);
      expect(r.$1 % 15, 0);
      expect(r.$2 - r.$1, 60);
    });

    test('sự kiện dài hơn một ngày (dữ liệu lạ): kẹp trong ngày, không sập', () {
      final r = moveRange(0, 2000, deltaDy: 100, hourHeight: 64);
      expect((r.$1, r.$2), (0, 1440));
    });

    test('độ dài tối thiểu 15 phút kể cả khi đầu vào có độ dài 0', () {
      final r = moveRange(600, 600, deltaDy: 0, hourHeight: 64);
      expect(r.$2 - r.$1, 15);
    });
  });

  group('resizeEnd / resizeStart: kéo cạnh', () {
    test('kéo cạnh dưới: giãn và co, không nhỏ hơn 15 phút, không quá cuối ngày', () {
      expect(resizeEnd(540, 600, deltaDy: 32, hourHeight: 64), (540, 630));
      expect(resizeEnd(540, 600, deltaDy: -640, hourHeight: 64), (540, 555), reason: 'tối thiểu 15 phút');
      expect(resizeEnd(540, 600, deltaDy: 9999, hourHeight: 64), (540, 1440));
    });

    test('kéo cạnh trên: không vượt qua cạnh dưới (còn tối thiểu 15 phút), không trước 00:00', () {
      expect(resizeStart(540, 600, deltaDy: -32, hourHeight: 64), (510, 600));
      expect(resizeStart(540, 600, deltaDy: 640, hourHeight: 64), (585, 600));
      expect(resizeStart(540, 600, deltaDy: -9999, hourHeight: 64), (0, 600));
    });
  });

  group('createRange: kéo trên vùng trống để tạo sự kiện', () {
    test('kéo xuống: từ điểm bấm đến điểm thả, làm tròn 15 phút', () {
      expect(createRange(startDy: 576, endDy: 704, hourHeight: 64), (540, 660));
    });

    test('kéo ngược lên: tự đảo thứ tự đầu cuối', () {
      expect(createRange(startDy: 704, endDy: 576, hourHeight: 64), (540, 660));
    });

    test('chỉ chạm (hầu như không kéo): sự kiện dài 60 phút từ điểm chạm', () {
      expect(createRange(startDy: 576, endDy: 578, hourHeight: 64), (540, 600));
    });

    test('chạm sát cuối ngày: kẹp thành đoạn ngắn hơn 60 phút thay vì tràn sang ngày sau', () {
      expect(createRange(startDy: 23.5 * 64, endDy: 23.5 * 64, hourHeight: 64), (1410, 1440));
    });

    test('kéo rất ngắn nhưng vượt ngưỡng: tối thiểu 15 phút', () {
      final r = createRange(startDy: 576, endDy: 590, hourHeight: 64);
      expect(r.$2 - r.$1, greaterThanOrEqualTo(15));
    });

    test('kéo vượt ra ngoài lưới: kẹp trong ngày', () {
      final r = createRange(startDy: 100, endDy: 99999, hourHeight: 64);
      expect(r.$2, 1440);
      expect(r.$1, lessThan(r.$2));
    });
  });

  group('giờ mùa hè: giờ tường không tồn tại (khoảng nhảy) và giờ tường quy về thời điểm UTC', () {
    // New York 8/3/2026: 02:00 → 03:00 (không có 02:00–02:59). 1/11/2026: 02:00 lùi về 01:00 (01:00–01:59 xảy ra hai lần).
    final spring = DateTime(2026, 3, 8), fall = DateTime(2026, 11, 1), plain = DateTime(2026, 6, 10);
    const ny = 'America/New_York';

    test('isInGap: chỉ đúng với giờ tường rơi vào khoảng nhảy', () {
      expect(isInGap(spring, 105, ny), isFalse);
      expect(isInGap(spring, 120, ny), isTrue);
      expect(isInGap(spring, 150, ny), isTrue);
      expect(isInGap(spring, 165, ny), isTrue);
      expect(isInGap(spring, 180, ny), isFalse);
      expect(isInGap(plain, 150, ny), isFalse);
      expect(isInGap(spring, 150, 'Asia/Ho_Chi_Minh'), isFalse);
      expect(isInGap(fall, 90, ny), isFalse, reason: 'giờ mơ hồ tồn tại, không phải khoảng nhảy');
    });

    test('snapOutOfGap: kéo vào khoảng nhảy thì đẩy tới ngay sau khoảng nhảy (03:00); ngoài khoảng nhảy giữ nguyên', () {
      expect(snapOutOfGap(spring, 150, ny), 180);
      expect(snapOutOfGap(spring, 120, ny), 180);
      expect(snapOutOfGap(spring, 105, ny), 105);
      expect(snapOutOfGap(spring, 180, ny), 180);
      expect(snapOutOfGap(plain, 150, ny), 150);
    });

    test('wallToUtc: giờ tường → thời điểm UTC đúng cả hai phía khoảng nhảy', () {
      expect(wallToUtc(spring, 105, ny), DateTime.utc(2026, 3, 8, 6, 45), reason: '01:45 EST');
      expect(wallToUtc(spring, 180, ny), DateTime.utc(2026, 3, 8, 7), reason: '03:00 EDT');
      expect(wallToUtc(plain, 540, 'Asia/Ho_Chi_Minh'), DateTime.utc(2026, 6, 10, 2));
    });

    test('giờ mơ hồ khi lùi giờ: trả một thời điểm hợp lệ (không sập), cùng giờ tường', () {
      final u = wallToUtc(fall, 90, ny);
      final candidates = [DateTime.utc(2026, 11, 1, 5, 30), DateTime.utc(2026, 11, 1, 6, 30)];
      expect(candidates.any((c) => c.isAtSameMomentAs(u)), isTrue);
    });

    test('rangeToUtc: kéo sự kiện qua khoảng nhảy giữ ĐỘ DÀI THẬT hợp lý (đầu/cuối rơi vào khoảng nhảy được đẩy qua)', () {
      final (s, e) = rangeToUtc(spring, 90, 150, ny); // 01:30 → 02:30 (02:30 không tồn tại → 03:30)
      expect(s, DateTime.utc(2026, 3, 8, 6, 30));
      expect(e, DateTime.utc(2026, 3, 8, 7, 30));
    });
  });
}

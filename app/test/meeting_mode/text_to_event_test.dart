import 'package:best_note/data/meeting/text_to_event.dart';
import 'package:flutter_test/flutter_test.dart';

// Thứ Bảy 2026-12-05, 10:00 giờ địa phương.
final now = DateTime(2026, 12, 5, 10);
DateHit one(String s) {
  final r = parseDateHits(s, now);
  expect(r, hasLength(1), reason: s);
  return r.single;
}

void main() {
  group('tiếng Việt', () {
    test('"mai 9h" → ngày mai 09:00, một cụm, không mơ hồ', () {
      final h = one('Gặp khách mai 9h nhé');
      expect((h.day, h.minuteOfDay, h.ambiguous), (DateTime(2026, 12, 6), 540, false));
      expect(h.text, 'mai 9h');
      expect('Gặp khách mai 9h nhé'.substring(h.start, h.end), 'mai 9h');
    });
    test('"ngày mai 14:30", "mốt", "ngày kia", "hôm nay 20h"', () {
      expect(one('ngày mai 14:30').minuteOfDay, 870);
      expect(one('ngày mai 14:30').day, DateTime(2026, 12, 6));
      expect(one('mốt').day, DateTime(2026, 12, 7));
      expect(one('ngày kia').day, DateTime(2026, 12, 7));
      final h = one('hôm nay 20h');
      expect((h.day, h.minuteOfDay), (DateTime(2026, 12, 5), 1200));
    });
    test('thứ trong tuần là lần tới sau hôm nay; "tuần sau" tính từ thứ Hai của tuần sau; chủ nhật', () {
      expect(one('thứ hai').day, DateTime(2026, 12, 7));
      expect(one('thứ bảy').day, DateTime(2026, 12, 12), reason: 'hôm nay là thứ bảy nên lần tới là tuần sau');
      expect(one('chủ nhật').day, DateTime(2026, 12, 6));
      expect(one('thứ sáu tuần sau 9h').day, DateTime(2026, 12, 11));
      expect(one('tuần sau thứ sáu').day, DateTime(2026, 12, 11));
    });
    test('giờ có buổi: sáng/chiều/tối, "9 giờ", "9h30"', () {
      expect(one('mai 5h chiều').minuteOfDay, 1020);
      expect(one('mai sáng 9h').minuteOfDay, 540);
      expect(one('mai 9h tối').minuteOfDay, 1260);
      expect(one('mai 12h').minuteOfDay, 720);
      expect(one('mai 9 giờ').minuteOfDay, 540);
      expect(one('mai 9h30').minuteOfDay, 570);
    });
    test('giờ 1–6 không nói buổi → mơ hồ, hỏi lại hai lựa chọn; 7–12 coi là sáng, 13+ đúng giờ', () {
      final h = one('mai 5h');
      expect(h.ambiguous, isTrue);
      expect(h.askMinutes, [300, 1020]);
      expect(one('mai 7h').ambiguous, isFalse);
      expect(one('mai 15h').minuteOfDay, 900);
    });
    test('ngày dd/MM: năm nay; đã qua thì sang năm sau; ngày không có thật bị bỏ', () {
      expect(one('họp 15/12').day, DateTime(2026, 12, 15));
      expect(one('hạn 1/12').day, DateTime(2027, 12, 1));
      expect(parseDateHits('31/2', now), isEmpty);
      expect(one('15/12 lúc 9h').minuteOfDay, 540);
    });
    test('chỉ có giờ: hôm nay nếu còn phía trước, qua rồi thì ngày mai', () {
      expect(one('lúc 20h').day, DateTime(2026, 12, 5));
      expect(one('lúc 9h').day, DateTime(2026, 12, 6));
    });
    test('không nhận nhầm: tên riêng Hoa Mai, số lượng, chương', () {
      expect(parseDateHits('Gặp khách Hoa Mai', now), isEmpty);
      expect(parseDateHits('giá 5 triệu, chương 9, 12 người', now), isEmpty);
      expect(parseDateHits('', now), isEmpty);
    });
    test('nhiều cụm: theo thứ tự xuất hiện, không chồng nhau', () {
      final r = parseDateHits('mai 9h họp, thứ hai 14h chốt', now);
      expect(r.map((h) => h.day).toList(), [DateTime(2026, 12, 6), DateTime(2026, 12, 7)]);
      expect(r[0].end <= r[1].start, isTrue);
    });
  });

  group('tiếng Nhật', () {
    test('来週月曜 → thứ Hai tuần sau; có giờ 9時', () {
      expect(one('来週月曜').day, DateTime(2026, 12, 7));
      final h = one('来週月曜 9時に打ち合わせ');
      expect((h.day, h.minuteOfDay), (DateTime(2026, 12, 7), 540));
      expect(one('来週金曜日').day, DateTime(2026, 12, 11));
    });
    test('今日/明日/明後日 và 月曜 đứng một mình', () {
      expect(one('今日').day, DateTime(2026, 12, 5));
      expect(one('明日').day, DateTime(2026, 12, 6));
      expect(one('明後日').day, DateTime(2026, 12, 7));
      expect(one('月曜').day, DateTime(2026, 12, 7));
    });
    test('午後3時, 15時30分, 3時 (mơ hồ)', () {
      expect(one('明日 午後3時').minuteOfDay, 900);
      expect(one('明日 15時30分').minuteOfDay, 930);
      expect(one('明日 午前9時').minuteOfDay, 540);
      final h = one('明日 3時');
      expect(h.askMinutes, [180, 900]);
    });
  });

  group('múi giờ', () {
    test('hitStartUtc: 09:00 Việt Nam = 02:00Z; có chọn giờ khi mơ hồ', () {
      final h = one('mai 9h');
      expect(hitStartUtc(h, 'Asia/Ho_Chi_Minh'), DateTime.utc(2026, 12, 6, 2));
      final a = one('mai 5h');
      expect(hitStartUtc(a, 'Asia/Ho_Chi_Minh', minute: 1020), DateTime.utc(2026, 12, 6, 10));
      expect(hitStartUtc(h, 'Asia/Tokyo'), DateTime.utc(2026, 12, 6, 0));
    });
  });
}

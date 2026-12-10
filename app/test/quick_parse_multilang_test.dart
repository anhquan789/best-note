import 'package:best_note/core/utils/quick_parse.dart';
import 'package:best_note/data/meeting/text_to_event.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q62: câu nhập nhanh hiểu tiếng Việt, tiếng Anh, tiếng Nhật theo ngôn ngữ ứng dụng (ngày tương đối, giờ, thời lượng, lặp lại).
/// (câu, tên còn lại, dayOffset, weekday, giờ bắt đầu (phút), thời lượng (phút), rrule)
typedef _Case = (String, String, int?, int?, int?, int?, String?);

void main() {
  void table(QuickLang lang, List<_Case> cases) {
    for (final (input, title, day, wd, start, dur, rrule) in cases) {
      test('${lang.name}: "$input"', () {
        final p = parseQuick(input, lang: lang);
        expect((p.title, p.dayOffset, p.weekday, p.startMinutes, p.durationMinutes, p.rrule), (title, day, wd, start, dur, rrule));
      });
    }
  }

  group('bảng câu tiếng Việt', () {
    table(QuickLang.vi, [
      ('họp 3h chiều mai', 'họp', 1, null, 900, null, null),
      ('Review 9h sáng hôm nay', 'Review', 0, null, 540, null, null),
      ('Họp nhóm thứ Sáu 14h30', 'Họp nhóm', null, 5, 870, null, null),
      ('Đi chơi ngày kia', 'Đi chơi', 2, null, null, null, null),
      ('Họp 10h trong 2 tiếng', 'Họp', null, null, 600, 120, null),
      ('Gọi khách 15h mai 30 phút', 'Gọi khách', 1, null, 900, 30, null),
      ('Họp giao ban hàng tuần thứ Hai 9h', 'Họp giao ban', null, 1, 540, null, 'FREQ=WEEKLY;BYDAY=MO'),
      ('Tập gym hàng ngày 6h sáng', 'Tập gym', null, null, 360, null, 'FREQ=DAILY'),
      ('Báo cáo mỗi tháng', 'Báo cáo', null, null, null, null, 'FREQ=MONTHLY'),
      ('Họp mỗi thứ sáu 16h', 'Họp', null, 5, 960, null, 'FREQ=WEEKLY;BYDAY=FR'),
      ('Gặp Mai Linh', 'Gặp Mai Linh', null, null, null, null, null),
    ]);
  });

  group('bảng câu tiếng Anh', () {
    table(QuickLang.en, [
      ('Meeting tomorrow 3pm', 'Meeting', 1, null, 900, null, null),
      ('tomorrow 3pm meeting', 'meeting', 1, null, 900, null, null),
      ('Lunch with Sam Friday 12:30', 'Lunch with Sam', null, 5, 750, null, null),
      ('Standup today 9am', 'Standup', 0, null, 540, null, null),
      ('Dentist day after tomorrow 10am', 'Dentist', 2, null, 600, null, null),
      ('Design review for 2 hours tomorrow 2pm', 'Design review', 1, null, 840, 120, null),
      ('Call Mom for 30 minutes 18:00', 'Call Mom', null, null, 1080, 30, null),
      ('Team sync every Monday 10am', 'Team sync', null, 1, 600, null, 'FREQ=WEEKLY;BYDAY=MO'),
      ('Gym daily 7am', 'Gym', null, null, 420, null, 'FREQ=DAILY'),
      ('Pay rent monthly', 'Pay rent', null, null, null, null, 'FREQ=MONTHLY'),
      ('Report yearly', 'Report', null, null, null, null, 'FREQ=YEARLY'),
      ('Review 2 hours', 'Review 2 hours', null, null, null, null, null),
    ]);
  });

  group('bảng câu tiếng Nhật', () {
    table(QuickLang.ja, [
      ('明日15時 会議', '会議', 1, null, 900, null, null),
      ('今日9時 朝会', '朝会', 0, null, 540, null, null),
      ('金曜日 15時30分 ランチ', 'ランチ', null, 5, 930, null, null),
      ('明後日 10時 歯医者', '歯医者', 2, null, 600, null, null),
      ('会議 14時 2時間', '会議', null, null, 840, 120, null),
      ('電話 明日 30分間 17時', '電話', 1, null, 1020, 30, null),
      ('毎週月曜日 10時 定例', '定例', null, 1, 600, null, 'FREQ=WEEKLY;BYDAY=MO'),
      ('毎日 7時 ジョギング', 'ジョギング', null, null, 420, null, 'FREQ=DAILY'),
      ('毎月 報告', '報告', null, null, null, null, 'FREQ=MONTHLY'),
      ('毎年 誕生日', '誕生日', null, null, null, null, 'FREQ=YEARLY'),
      ('日曜日 11時 家族', '家族', null, 7, 660, null, null),
    ]);
  });

  group('ngôn ngữ ứng dụng quyết định từ khóa (câu mơ hồ giữ nguyên trong tên)', () {
    test('tiếng Anh không hiểu "ngày mai"/"明日" khi ứng dụng đang ở vi', () {
      expect(parseQuick('tomorrow 3pm meeting', lang: QuickLang.vi).dayOffset, isNull);
      expect(parseQuick('tomorrow 3pm meeting', lang: QuickLang.vi).title, contains('tomorrow'));
      expect(parseQuick('明日 15時 会議', lang: QuickLang.en).dayOffset, isNull);
      expect(parseQuick('họp ngày mai', lang: QuickLang.ja).dayOffset, isNull);
    });
    test('không chỉ định ngôn ngữ thì giữ hành vi cũ (hiểu cả ba)', () {
      expect(parseQuick('tomorrow meeting').dayOffset, 1);
      expect(parseQuick('họp mai').dayOffset, 1);
      expect(parseQuick('明日 会議').dayOffset, 1);
    });
    test('đổi Locale sang QuickLang; ngôn ngữ lạ thì không đoán (null)', () {
      expect(QuickLang.fromCode('vi'), QuickLang.vi);
      expect(QuickLang.fromCode('en'), QuickLang.en);
      expect(QuickLang.fromCode('ja'), QuickLang.ja);
      expect(QuickLang.fromCode('fr'), isNull);
    });
  });

  group('chữ thành sự kiện (ghi chú) tiếng Anh', () {
    final now = DateTime(2026, 11, 18, 10); // thứ Tư
    DateHit one(String t, {QuickLang? lang}) => parseDateHits(t, now, lang: lang).single;
    test('ngày tương đối kèm giờ', () {
      final h = one('Meet tomorrow 3pm');
      expect((h.day, h.minuteOfDay, h.text), (DateTime(2026, 11, 19), 900, 'tomorrow 3pm'));
    });
    test('"at" nối ngày với giờ', () {
      final h = one('Call today at 5pm');
      expect((h.day, h.minuteOfDay), (DateTime(2026, 11, 18), 1020));
    });
    test('next Monday và giờ', () {
      final h = one('Review next Monday 10am');
      expect((h.day, h.minuteOfDay), (DateTime(2026, 11, 23), 600));
    });
    test('thứ trong tuần kèm 12:30', () {
      final h = one('Lunch Friday 12:30');
      expect((h.day, h.minuteOfDay), (DateTime(2026, 11, 20), 750));
    });
    test('day after tomorrow', () => expect(one('Offsite day after tomorrow').day, DateTime(2026, 11, 20)));
    test('chỉ có giờ đã qua thì sang ngày mai', () {
      final h = one('Standup 9am');
      expect((h.day, h.minuteOfDay), (DateTime(2026, 11, 19), 540));
    });
    test('ngôn ngữ ứng dụng là vi thì không đọc từ khóa tiếng Anh', () {
      expect(parseDateHits('tomorrow 3pm', now, lang: QuickLang.vi), isEmpty);
      expect(parseDateHits('tomorrow 3pm', now, lang: QuickLang.en), hasLength(1));
    });
    test('tiếng Việt và Nhật không đổi', () {
      expect(one('Họp ngày mai 3 giờ chiều', lang: QuickLang.vi).minuteOfDay, 900);
      expect(one('明日 午後3時', lang: QuickLang.ja).minuteOfDay, 900);
    });
  });
}

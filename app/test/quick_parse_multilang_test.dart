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
  // Q66: ngày cụ thể, tuần sau, khoảng giờ. "Hôm nay" cố định = thứ Tư 18/11/2026.
  group('Q66: ngày cụ thể, tuần sau, khoảng giờ', () {
    final today = DateTime(2026, 11, 18);
    int off(int y, int m, int d) => DateTime(y, m, d).difference(today).inDays;
    QuickParse parse(String s, [QuickLang? lang]) => parseQuick(s, lang: lang, today: today);

    void dates(QuickLang lang, List<(String, String, int)> cases) {
      for (final (input, title, day) in cases) {
        test('${lang.name} ngày cụ thể: "$input"', () {
          final p = parse(input, lang);
          expect((p.title, p.dayOffset), (title, day));
        });
      }
    }

    dates(QuickLang.vi, [
      ('Họp 25/11', 'Họp', 7),
      ('Nộp báo cáo ngày 5 tháng 12', 'Nộp báo cáo', 17),
      ('15/12 gặp khách', 'gặp khách', off(2026, 12, 15)),
      ('10/11 họp lại', 'họp lại', off(2027, 11, 10)), // đã qua thì lấy năm sau
    ]);
    dates(QuickLang.en, [
      ('Dec 5 dentist', 'dentist', 17),
      ('Lunch Nov 25th', 'Lunch', 7),
      ('5 Dec offsite', 'offsite', 17),
      ('Review Jan 3', 'Review', off(2027, 1, 3)),
      ('12/25 party', 'party', off(2026, 12, 25)),
    ]);
    dates(QuickLang.ja, [
      ('12月5日 歯医者', '歯医者', 17),
      ('11月25日 会議', '会議', 7),
      ('1月3日 初詣', '初詣', off(2027, 1, 3)),
      ('10月1日 振り返り', '振り返り', off(2027, 10, 1)),
      ('12/25 パーティー', 'パーティー', off(2026, 12, 25)),
    ]);

    test('thứ tự ngày/tháng theo ngôn ngữ ứng dụng; không chỉ định ngôn ngữ thì câu mơ hồ không bị đoán', () {
      expect(parse('5/12 họp', QuickLang.vi).dayOffset, off(2026, 12, 5));
      expect(parse('5/12 họp', QuickLang.en).dayOffset, off(2027, 5, 12));
      final amb = parse('5/12 họp');
      expect((amb.title, amb.dayOffset), ('5/12 họp', null));
      expect(parse('25/12 họp').dayOffset, off(2026, 12, 25), reason: 'một vế > 12 thì rõ là ngày/tháng');
      expect(parse('12/25 họp').dayOffset, off(2026, 12, 25), reason: 'một vế > 12 thì rõ là tháng/ngày');
    });
    test('ngày không tồn tại và thiếu "hôm nay" thì không đoán', () {
      expect(parse('31/2 họp', QuickLang.vi).dayOffset, isNull);
      expect(parse('31/2 họp', QuickLang.vi).title, '31/2 họp');
      expect(parseQuick('Họp 25/11', lang: QuickLang.vi).dayOffset, isNull, reason: 'không biết hôm nay thì không tính được năm');
    });

    void weeks(QuickLang lang, List<(String, String, int?, int?, int, int?)> cases) {
      for (final (input, title, day, wd, wk, start) in cases) {
        test('${lang.name} tuần sau: "$input"', () {
          final p = parse(input, lang);
          expect((p.title, p.dayOffset, p.weekday, p.weekOffset, p.startMinutes), (title, day, wd, wk, start));
        });
      }
    }

    weeks(QuickLang.vi, [
      ('Họp tuần sau', 'Họp', 7, null, 0, null),
      ('Họp tuần tới', 'Họp', 7, null, 0, null),
      ('Họp thứ Hai tuần sau', 'Họp', null, 1, 1, null),
      ('Review tuần sau thứ Sáu 10h', 'Review', null, 5, 1, 600),
    ]);
    weeks(QuickLang.en, [
      ('Sync next week', 'Sync', 7, null, 0, null),
      ('Review next Monday', 'Review', null, 1, 1, null),
      ('Planning next week Tuesday 10am', 'Planning', null, 2, 1, 600),
      ('Report Friday', 'Report', null, 5, 0, null),
    ]);
    weeks(QuickLang.ja, [
      ('来週 会議', '会議', 7, null, 0, null),
      ('来週月曜日 10時 定例', '定例', null, 1, 1, 600),
      ('来週金曜日 ランチ', 'ランチ', null, 5, 1, null),
      ('金曜日 ランチ', 'ランチ', null, 5, 0, null),
    ]);

    void ranges(QuickLang lang, List<(String, String, int, int)> cases) {
      for (final (input, title, start, dur) in cases) {
        test('${lang.name} khoảng giờ: "$input"', () {
          final p = parse(input, lang);
          expect((p.title, p.startMinutes, p.durationMinutes), (title, start, dur));
        });
      }
    }

    ranges(QuickLang.vi, [
      ('Họp 14-15h', 'Họp', 840, 60),
      ('Workshop 9h-10h30', 'Workshop', 540, 90),
      ('Học 14:00-15:30', 'Học', 840, 90),
      ('Ăn trưa 11h-12h30', 'Ăn trưa', 660, 90),
    ]);
    ranges(QuickLang.en, [
      ('Meeting 2-3pm', 'Meeting', 840, 60),
      ('Call 2pm-3:30pm', 'Call', 840, 90),
      ('9-10am standup', 'standup', 540, 60),
      ('14:00-15:00 review', 'review', 840, 60),
      ('11-1pm lunch', 'lunch', 660, 120),
    ]);
    ranges(QuickLang.ja, [
      ('会議 14-15時', '会議', 840, 60),
      ('14時-15時30分 打合せ', '打合せ', 840, 90),
      ('9:30-10:30 朝会', '朝会', 570, 60),
      ('ランチ 12時〜13時', 'ランチ', 720, 60),
    ]);

    test('số có gạch ngang nhưng không có dấu hiệu giờ không phải khoảng giờ', () {
      for (final s in ['Chương 2-3 ôn tập', 'iPhone 14-15 so sánh', 'Trang 10-12']) {
        final p = parse(s, QuickLang.vi);
        expect((p.title, p.startMinutes, p.durationMinutes), (s, null, null), reason: s);
      }
    });
    test('thời lượng nói rõ thắng thời lượng suy ra từ khoảng giờ', () {
      expect(parse('Họp 14-15h trong 2 tiếng', QuickLang.vi).durationMinutes, 120);
    });
  });
}

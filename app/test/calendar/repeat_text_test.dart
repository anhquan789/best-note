import 'dart:ui';

import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/data/calendar/repeat_draft.dart';
import 'package:best_note/features/calendar/repeat_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final mon = DateTime.utc(2026, 11, 2);
  const vi = CalendarLabels(Locale('vi'));
  const en = CalendarLabels(Locale('en'));
  const ja = CalendarLabels(Locale('ja'));
  RepeatDraft none() => RepeatDraft.none(mon);
  RepeatDraft custom() => none().withOption(RepeatOption.custom); // 2 tuần, T2+T4

  test('không lặp', () {
    expect(repeatSentence(none(), vi), 'Không lặp');
    expect(repeatSentence(none(), en), 'Does not repeat');
    expect(repeatSentence(none(), ja), '繰り返しなし');
  });

  test('hằng ngày / hằng tuần / hằng tháng', () {
    expect(repeatSentence(none().withOption(RepeatOption.daily), vi), 'Mỗi ngày');
    expect(repeatSentence(none().withOption(RepeatOption.weekly), vi), 'Mỗi Thứ Hai');
    expect(repeatSentence(none().withOption(RepeatOption.monthly), vi), 'Mỗi tháng vào ngày 2');
    expect(repeatSentence(none().withOption(RepeatOption.daily), en), 'Every day');
    expect(repeatSentence(none().withOption(RepeatOption.weekly), en), 'Every Monday');
    expect(repeatSentence(none().withOption(RepeatOption.monthly), en), 'Every month on day 2');
    expect(repeatSentence(none().withOption(RepeatOption.daily), ja), '毎日');
    expect(repeatSentence(none().withOption(RepeatOption.weekly), ja), '毎週月曜日');
    expect(repeatSentence(none().withOption(RepeatOption.monthly), ja), '毎月2日');
  });

  test('tùy chỉnh: mỗi N ngày/tuần/tháng', () {
    expect(repeatSentence(custom(), vi), 'Mỗi 2 tuần vào Thứ Hai, Thứ Tư');
    expect(repeatSentence(custom(), en), 'Every 2 weeks on Monday, Wednesday');
    expect(repeatSentence(custom(), ja), '2週間ごとの月曜日・水曜日');
    expect(repeatSentence(custom().withUnit(RepeatUnit.daily).withInterval(3), vi), 'Mỗi 3 ngày');
    expect(repeatSentence(custom().withUnit(RepeatUnit.monthly).withInterval(2), vi), 'Mỗi 2 tháng vào ngày 2');
  });

  test('thứ trong tuần luôn sắp từ Thứ Hai tới Chủ Nhật, thứ 2..6 mỗi tuần = các ngày trong tuần', () {
    final x = custom().withInterval(1).toggleDay(7).toggleDay(5);
    expect(repeatSentence(x, vi), 'Mỗi Thứ Hai, Thứ Tư, Thứ Sáu, Chủ Nhật');
    final weekdays = custom().withInterval(1).toggleDay(2).toggleDay(4).toggleDay(5);
    expect(repeatSentence(weekdays, vi), 'Các ngày trong tuần');
    expect(repeatSentence(weekdays, en), 'Every weekday');
    expect(repeatSentence(weekdays, ja), '平日（月〜金）');
  });

  test('thứ 2..6 nhưng mỗi 2 tuần thì liệt kê từng thứ, không gọi là các ngày trong tuần', () {
    final x = custom().toggleDay(2).toggleDay(4).toggleDay(5); // interval 2
    expect(repeatSentence(x, vi), 'Mỗi 2 tuần vào Thứ Hai, Thứ Ba, Thứ Tư, Thứ Năm, Thứ Sáu');
  });

  test('kết thúc: đến ngày (bỏ năm khi cùng năm) và số lần', () {
    final w = none().withOption(RepeatOption.weekly);
    expect(repeatSentence(w.withEnd(RepeatEnd.date).withEndDate(DateTime.utc(2026, 12, 31)), vi), 'Mỗi Thứ Hai, đến 31/12');
    expect(repeatSentence(w.withEnd(RepeatEnd.date).withEndDate(DateTime.utc(2027, 3, 1)), vi), 'Mỗi Thứ Hai, đến 1/3/2027');
    expect(repeatSentence(w.withEnd(RepeatEnd.count).withCount(8), vi), 'Mỗi Thứ Hai, 8 lần');
    expect(repeatSentence(w.withEnd(RepeatEnd.count).withCount(8), en), 'Every Monday, 8 times');
    expect(repeatSentence(w.withEnd(RepeatEnd.date).withEndDate(DateTime.utc(2026, 12, 31)), en), 'Every Monday, until 12/31');
    expect(repeatSentence(w.withEnd(RepeatEnd.count).withCount(8), ja), '毎週月曜日、8回');
  });

  test('luật gốc chưa hiểu: câu trung tính, không sập', () {
    expect(repeatSentence(RepeatDraft.fromRule('FREQ=YEARLY', mon), vi), 'Lặp theo luật tùy chỉnh');
  });
}

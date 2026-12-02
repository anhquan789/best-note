import '../../core/utils/calendar_labels.dart';
import '../../data/calendar/repeat_draft.dart';

/// Câu mô tả luật lặp ("Mỗi 2 tuần vào Thứ Hai, Thứ Tư, đến 31/12").
/// TODO(i18n): chuyển sang ARB cùng bước i18n; hiện hỗ trợ vi/en/ja như prototype (`CAL.repText`).
String repeatSentence(RepeatDraft d, CalendarLabels labels) {
  final lang = switch (labels.locale.languageCode) {
    'en' => 'en',
    'ja' => 'ja',
    _ => 'vi',
  };
  String pick(String vi, String en, String ja) => switch (lang) {
        'en' => en,
        'ja' => ja,
        _ => vi,
      };
  if (d.isRaw) return pick('Lặp theo luật tùy chỉnh', 'Custom repeat rule', 'カスタムの繰り返し');
  if (d.option == RepeatOption.none) return pick('Không lặp', 'Does not repeat', '繰り返しなし');

  final RepeatUnit unit;
  final int n;
  final Set<int> days;
  switch (d.option) {
    case RepeatOption.daily:
      (unit, n, days) = (RepeatUnit.daily, 1, const {});
    case RepeatOption.weekly:
      (unit, n, days) = (RepeatUnit.weekly, 1, {d.startDay.weekday});
    case RepeatOption.monthly:
      (unit, n, days) = (RepeatUnit.monthly, 1, const {});
    case RepeatOption.custom || RepeatOption.none:
      (unit, n, days) = (d.unit, d.interval, d.days);
  }

  var out = '';
  switch (unit) {
    case RepeatUnit.daily:
      out = n > 1 ? pick('Mỗi $n ngày', 'Every $n days', '$n日ごと') : pick('Mỗi ngày', 'Every day', '毎日');
    case RepeatUnit.weekly:
      final sorted = ([...days]..sort());
      if (n == 1 && sorted.join(',') == '1,2,3,4,5') {
        out = pick('Các ngày trong tuần', 'Every weekday', '平日（月〜金）');
      } else {
        final names = sorted.map(labels.dowLong).join(lang == 'ja' ? '・' : ', ');
        out = n > 1 ? pick('Mỗi $n tuần vào $names', 'Every $n weeks on $names', '$n週間ごとの$names') : pick('Mỗi $names', 'Every $names', '毎週$names');
      }
    case RepeatUnit.monthly:
      final day = d.startDay.day;
      out = n > 1 ? pick('Mỗi $n tháng vào ngày $day', 'Every $n months on day $day', '$nか月ごと$day日') : pick('Mỗi tháng vào ngày $day', 'Every month on day $day', '毎月$day日');
  }

  switch (d.end) {
    case RepeatEnd.never:
      break;
    case RepeatEnd.date:
      final e = d.endDate;
      final x = e.year == d.startDay.year ? labels.dayMonth(e) : labels.fullDate(e);
      out += pick(', đến $x', ', until $x', '、$xまで');
    case RepeatEnd.count:
      out += pick(', ${d.count} lần', ', ${d.count} times', '、${d.count}回');
  }
  return out;
}

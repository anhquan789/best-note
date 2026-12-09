import 'dart:ui' show Locale;

import '../../core/utils/calendar_labels.dart';
import '../../data/calendar/repeat_draft.dart';
import '../../l10n/app_localizations.dart';

/// Câu mô tả luật lặp ("Mỗi 2 tuần vào Thứ Hai, Thứ Tư, đến 31/12").
/// Chữ lấy từ ARB (`rep*`) theo ngôn ngữ của [labels]; không cần BuildContext.
String repeatSentence(RepeatDraft d, CalendarLabels labels) {
  final l = lookupAppLocalizations(const ['vi', 'en', 'ja'].contains(labels.locale.languageCode) ? Locale(labels.locale.languageCode) : const Locale('vi'));
  if (d.isRaw) return l.repCustom;
  if (d.option == RepeatOption.none) return l.repNone;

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
      out = n > 1 ? l.repEveryNDays(n) : l.repEveryDay;
    case RepeatUnit.weekly:
      final sorted = ([...days]..sort());
      if (n == 1 && sorted.join(',') == '1,2,3,4,5') {
        out = l.repWeekdays;
      } else {
        final names = sorted.map(labels.dowLong).join(l.repListSep);
        out = n > 1 ? l.repEveryNWeeks(n, names) : l.repEveryWeek(names);
      }
    case RepeatUnit.monthly:
      final day = d.startDay.day;
      out = n > 1 ? l.repEveryNMonths(n, day) : l.repEveryMonth(day);
  }

  switch (d.end) {
    case RepeatEnd.never:
      break;
    case RepeatEnd.date:
      final e = d.endDate;
      final x = e.year == d.startDay.year ? labels.dayMonth(e) : labels.fullDate(e);
      out += l.repUntil(x);
    case RepeatEnd.count:
      out += l.repCount(d.count);
  }
  return out;
}

/// Ngôn ngữ của từ khóa trong câu nhập nhanh; lấy theo ngôn ngữ ứng dụng đang chọn. `null` ở các hàm phân tích = hiểu cả ba (hành vi cũ).
enum QuickLang {
  vi,
  en,
  ja;

  /// Mã ngôn ngữ ("vi", "en", "ja") sang [QuickLang]; ngôn ngữ khác thì null (không đoán).
  static QuickLang? fromCode(String code) => values.where((l) => l.name == code).firstOrNull;
}

/// Kết quả hiểu câu gõ tự nhiên khi tạo sự kiện nhanh ("Họp 3pm mai", "明日15時 会議").
class QuickParse {
  const QuickParse({required this.title, this.dayOffset, this.weekday, this.startMinutes, this.durationMinutes, this.rrule, this.weekOffset = 0});

  /// Phần còn lại sau khi bỏ cụm ngày/giờ.
  final String title;

  /// Số ngày so với hôm nay ("hôm nay" = 0, "mai" = 1, "mốt" = 2); null nếu không nói ngày hoặc nói thứ trong tuần.
  final int? dayOffset;

  /// Thứ trong tuần theo `DateTime.weekday` (1 = Thứ Hai … 7 = Chủ Nhật) khi người dùng nói "thứ Sáu", "Friday", "金曜日"; null nếu không.
  final int? weekday;

  /// Giờ bắt đầu tính bằng phút từ 00:00; null nếu không nói giờ.
  final int? startMinutes;

  /// Thời lượng (phút) khi người dùng nói rõ ("trong 2 tiếng", "for 30 minutes", "2時間"); null nếu không.
  final int? durationMinutes;

  /// Luật lặp RRULE khi nói "hàng tuần", "every Monday", "毎週月曜日" ...; null nếu không lặp.
  final String? rrule;

  /// 1 khi người dùng nói "tuần sau / next week / 来週" kèm một thứ trong tuần (thứ đó của tuần sau); 0 nếu không.
  final int weekOffset;

  bool get hasDay => dayOffset != null || weekday != null;
  bool get hasTime => startMinutes != null;
}

/// Ngày của lần xuất hiện kế tiếp của [weekday] kể từ [today] (hôm nay tính nếu trùng thứ).
int daysUntilWeekday(DateTime today, int weekday) => (weekday - today.weekday) % 7;

/// Một nhóm từ khóa ngày: (dayOffset, weekday, mẫu theo ngôn ngữ, phân biệt hoa thường). Mẫu dài trước mẫu ngắn.
typedef _DayEntry = (int?, int?, Map<QuickLang, String>, bool);

const _dayEntries = <_DayEntry>[
  (2, null, {QuickLang.vi: r'ngày\s+kia|ngày\s+mốt|\bmốt\b', QuickLang.en: r'\bday\s+after\s+tomorrow\b', QuickLang.ja: '明後日'}, false),
  (0, null, {QuickLang.vi: r'hôm\s+nay', QuickLang.en: r'\btoday\b', QuickLang.ja: '今日'}, false),
  (1, null, {QuickLang.vi: r'ngày\s+mai', QuickLang.en: r'\btomorrow\b', QuickLang.ja: '明日'}, false),
  // "mai" chỉ tính khi viết thường để không nuốt tên riêng ("Gặp Mai Linh").
  (1, null, {QuickLang.vi: r'\bmai\b'}, true),
  (null, 1, {QuickLang.vi: r'thứ\s+hai', QuickLang.en: r'\bmonday\b', QuickLang.ja: '月曜日?'}, false),
  (null, 2, {QuickLang.vi: r'thứ\s+ba\b', QuickLang.en: r'\btuesday\b', QuickLang.ja: '火曜日?'}, false),
  (null, 3, {QuickLang.vi: r'thứ\s+tư', QuickLang.en: r'\bwednesday\b', QuickLang.ja: '水曜日?'}, false),
  (null, 4, {QuickLang.vi: r'thứ\s+năm', QuickLang.en: r'\bthursday\b', QuickLang.ja: '木曜日?'}, false),
  (null, 5, {QuickLang.vi: r'thứ\s+sáu', QuickLang.en: r'\bfriday\b', QuickLang.ja: '金曜日?'}, false),
  (null, 6, {QuickLang.vi: r'thứ\s+bảy', QuickLang.en: r'\bsaturday\b', QuickLang.ja: '土曜日?'}, false),
  (null, 7, {QuickLang.vi: r'chủ\s+nhật', QuickLang.en: r'\bsunday\b', QuickLang.ja: '日曜日?'}, false),
];

final _dayCache = <QuickLang?, List<(RegExp, int?, int?)>>{};

List<(RegExp, int?, int?)> _dayWords(QuickLang? lang) => _dayCache.putIfAbsent(lang, () {
      final out = <(RegExp, int?, int?)>[];
      for (final (off, wd, pats, exact) in _dayEntries) {
        final alts = [for (final e in pats.entries) if (lang == null || e.key == lang) '(?:${e.value})'];
        if (alts.isEmpty) continue;
        out.add((RegExp(alts.join('|'), caseSensitive: exact), off, wd));
      }
      return out;
    });

bool _on(QuickLang? lang, QuickLang x) => lang == null || lang == x;

const _wdCode = {1: 'MO', 2: 'TU', 3: 'WE', 4: 'TH', 5: 'FR', 6: 'SA', 7: 'SU'};
const _viWd = {'hai': 1, 'ba': 2, 'tư': 3, 'năm': 4, 'sáu': 5, 'bảy': 6};
const _enWd = {'mon': 1, 'tues': 2, 'wednes': 3, 'thurs': 4, 'fri': 5, 'satur': 6, 'sun': 7};
const _jaWd = {'月': 1, '火': 2, '水': 3, '木': 4, '金': 5, '土': 6, '日': 7};
const _freq = {'ngày': 'DAILY', 'tuần': 'WEEKLY', 'tháng': 'MONTHLY', 'năm': 'YEARLY', 'day': 'DAILY', 'week': 'WEEKLY', 'month': 'MONTHLY', 'year': 'YEARLY', 'daily': 'DAILY', 'weekly': 'WEEKLY', 'monthly': 'MONTHLY', 'yearly': 'YEARLY', 'annually': 'YEARLY', '日': 'DAILY', '週': 'WEEKLY', '月': 'MONTHLY', '年': 'YEARLY'};

// Lặp theo thứ trong tuần ("mỗi thứ sáu", "every Friday", "毎週金曜日") đặt trước lặp chung ("hàng tuần", "daily", "毎週").
final _repeatWeekday = <(QuickLang, RegExp, int Function(Match))>[
  (QuickLang.vi, RegExp(r'(?:mỗi|hàng|hằng)\s+(?:thứ\s+(hai|ba|tư|năm|sáu|bảy)(?![\p{L}])|(chủ\s+nhật))', caseSensitive: false, unicode: true), (m) => m[2] != null ? 7 : _viWd[m[1]!.toLowerCase()]!),
  (QuickLang.en, RegExp(r'\bevery\s+(mon|tues|wednes|thurs|fri|satur|sun)day\b', caseSensitive: false), (m) => _enWd[m[1]!.toLowerCase()]!),
  (QuickLang.ja, RegExp('毎週([月火水木金土日])曜日?'), (m) => _jaWd[m[1]!]!),
];
final _repeatGeneric = <(QuickLang, RegExp)>[
  (QuickLang.vi, RegExp(r'(?:hàng|hằng|mỗi)\s+(ngày|tuần|tháng|năm)(?![\p{L}])', caseSensitive: false, unicode: true)),
  (QuickLang.en, RegExp(r'\bevery\s+(day|week|month|year)\b|\b(daily|weekly|monthly|yearly|annually)\b', caseSensitive: false)),
  (QuickLang.ja, RegExp('毎(日|週|月|年)')),
];

// Thời lượng chỉ tính khi có từ báo rõ ("trong 2 tiếng", "for 2 hours", "2時間"); "2 hours review" giữ nguyên trong tên.
final _durations = <(QuickLang, RegExp)>[
  (QuickLang.vi, RegExp(r'(?:trong\s+)?(\d{1,3})\s*(tiếng|phút)(?![\p{L}])', caseSensitive: false, unicode: true)),
  (QuickLang.en, RegExp(r'\bfor\s+(\d{1,3})\s*(hours?|hrs?|minutes?|mins?)(?![\p{L}])', caseSensitive: false, unicode: true)),
  (QuickLang.ja, RegExp(r'(\d{1,3})\s*(時間|分間)')),
];
bool _isHourUnit(String u) => u == 'tiếng' || u.startsWith('h') || u == '時間';

// 3pm, 3 pm, 3:30pm, 15h, 14h30, 12 giờ, 12 giờ 30, 15時, 15時30分, 15:00. Giờ phải có dấu hiệu (am/pm, h, giờ, 時, hoặc dấu hai chấm).
// Đơn vị Latin (h, am, pm) phải đứng riêng, không là phần đầu của một từ: "2 hours", "3 hotfix", "4 amazing", "3 pmo" không phải giờ.
final _timeRe = RegExp(
  r'(?<![\d/])(\d{1,2})\s*(?:(?::|h(?!\p{L})|giờ|時)\s*(\d{1,2})?\s*(?:分|phút)?\s*(am(?!\p{L})|pm(?!\p{L}))?|(am(?!\p{L})|pm(?!\p{L})))(?!\d)',
  caseSensitive: false,
  unicode: true,
);
// Buổi trong ngày đứng ngay sau giờ ("3 giờ chiều", "9h sáng"); đứng trước hoặc xa giờ thì là một phần của tên ("Ăn trưa").
final _periodRe = RegExp(r'^\s*(sáng|trưa|chiều|tối|đêm)(?![\p{L}])', caseSensitive: false, unicode: true);

const _monthNames = {'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, 'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12};
const _monthRe = r'(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)';
final _enMonthDay = RegExp('\\b$_monthRe\\.?\\s+(\\d{1,2})(?:st|nd|rd|th)?\\b', caseSensitive: false);
final _enDayMonth = RegExp('\\b(\\d{1,2})(?:st|nd|rd|th)?\\s+$_monthRe\\b', caseSensitive: false);
final _viDayMonth = RegExp(r'(?:ngày\s+)?(?<![\d/])(\d{1,2})\s+tháng\s+(\d{1,2})(?![\p{L}\d])', caseSensitive: false, unicode: true);
final _jaMonthDay = RegExp(r'(\d{1,2})月(\d{1,2})日');
final _numDate = RegExp(r'(?<![\d/])(\d{1,2})/(\d{1,2})(?![\d/])');

/// Số ngày từ [today] tới ngày [d]/[m] (năm nay, đã qua thì năm sau); null nếu ngày không tồn tại.
int? _daysTo(DateTime today, int m, int d) {
  DateTime? at(int y) {
    final x = DateTime(y, m, d);
    return x.month == m && x.day == d ? x : null;
  }
  var x = at(today.year);
  if (x != null && x.isBefore(DateTime(today.year, today.month, today.day))) x = at(today.year + 1);
  return x?.difference(DateTime(today.year, today.month, today.day)).inDays;
}

// Tuần sau: "tuần sau/tới", "next week", "next Monday", "来週".
final _nextWeek = <(QuickLang, RegExp)>[
  (QuickLang.vi, RegExp(r'tuần\s+(?:sau|tới)(?![\p{L}])', caseSensitive: false, unicode: true)),
  (QuickLang.en, RegExp(r'\bnext\s+week\b|\bnext\s+(?=(?:mon|tues|wednes|thurs|fri|satur|sun)day\b)', caseSensitive: false)),
  (QuickLang.ja, RegExp('来週')),
];

// Khoảng giờ cần dấu hiệu giờ (am/pm, h, giờ, 時 hoặc dấu hai chấm): "2-3pm", "14-15h", "9h-10h30", "14:00-15:30", "14時-15時30分".
const _half = r'(\d{1,2})(?::(\d{2}))?\s*(?:(am(?!\p{L})|pm(?!\p{L}))|(h(?!\p{L})|giờ|時)(?:\s*(\d{2})(?!\d)\s*分?)?)?';
final _rangeRe = RegExp('(?<![\\d/:])$_half\\s*[-–—~〜]\\s*$_half(?![\\d/:])', caseSensitive: false, unicode: true);

/// Hiểu câu gõ tự nhiên: tách ngày, giờ, phần tên còn lại. Không hiểu thì để nguyên toàn bộ làm tên.
/// [lang] là ngôn ngữ ứng dụng; chỉ từ khóa của ngôn ngữ đó được hiểu (null = cả ba). Từ khóa không thuộc ngôn ngữ đó ở lại trong tên để người dùng tự xử lý.
QuickParse parseQuick(String input, {QuickLang? lang, DateTime? today}) {
  var text = input;
  int? dayOffset, weekday, start, duration, rangeDuration;
  String? rrule;
  var nextWeek = false, weekOffset = 0;

  // Lặp lại trước (có thể mang theo thứ): "mỗi thứ sáu", "every Monday", "hàng tuần", "daily", "毎日".
  for (final (l, re, wdOf) in _repeatWeekday) {
    if (!_on(lang, l)) continue;
    final m = re.firstMatch(text);
    if (m == null) continue;
    weekday = wdOf(m);
    rrule = 'FREQ=WEEKLY;BYDAY=${_wdCode[weekday]}';
    text = text.replaceRange(m.start, m.end, ' ');
    break;
  }
  if (rrule == null) {
    for (final (l, re) in _repeatGeneric) {
      if (!_on(lang, l)) continue;
      final m = re.firstMatch(text);
      if (m == null) continue;
      rrule = 'FREQ=${_freq[(m[1] ?? m[2])!.toLowerCase()]}';
      text = text.replaceRange(m.start, m.end, ' ');
      break;
    }
  }

  // Khoảng giờ ("2-3pm", "14-15h"): giờ bắt đầu và thời lượng suy ra; làm trước giờ đơn để không bị đọc rời.
  for (final m in _rangeRe.allMatches(text)) {
    if (m[2] == null && m[3] == null && m[4] == null && m[7] == null && m[8] == null && m[9] == null) continue;
    final ap = (m[8] ?? m[3])?.toLowerCase();
    final ha = int.parse(m[1]!), hb = int.parse(m[6]!);
    final ma = int.parse(m[2] ?? m[5] ?? '0'), mb = int.parse(m[7] ?? m[10] ?? '0');
    if (ha > 24 || hb > 24 || ma > 59 || mb > 59) continue;
    int h24(int h) => ap == 'pm' && h < 12 ? h + 12 : (ap == 'am' && h == 12 ? 0 : h);
    final end = h24(hb) * 60 + mb;
    var begin = h24(ha) * 60 + ma;
    if (begin >= end && ap == 'pm') begin = ha * 60 + ma; // "11-1pm": 11 là buổi sáng
    if (begin >= end || end > 24 * 60) continue;
    start = begin;
    rangeDuration = end - begin;
    text = text.replaceRange(m.start, m.end, ' ');
    break;
  }

  // Thời lượng trước giờ để "2時間" không bị đọc là giờ.
  for (final (l, re) in _durations) {
    if (!_on(lang, l)) continue;
    final m = re.firstMatch(text);
    if (m == null) continue;
    final n = int.parse(m[1]!);
    final mins = _isHourUnit(m[2]!.toLowerCase()) ? n * 60 : n;
    if (n < 1 || mins > 1440) continue;
    duration = mins;
    text = text.replaceRange(m.start, m.end, ' ');
    break;
  }

  // Ngày cụ thể ("15/12", "5 tháng 12", "Dec 5", "12月5日"): cần [today] để biết năm; ngày không tồn tại hoặc nhập nhằng thì không đoán.
  if (today != null) {
    int? found;
    void take(Match m, int month, int day) {
      final n = _daysTo(today, month, day);
      if (n == null) return;
      found = n;
      text = text.replaceRange(m.start, m.end, ' ');
    }
    if (_on(lang, QuickLang.vi)) {
      final m = _viDayMonth.firstMatch(text);
      if (m != null) take(m, int.parse(m[2]!), int.parse(m[1]!));
    }
    if (found == null && _on(lang, QuickLang.en)) {
      final a = _enMonthDay.firstMatch(text);
      if (a != null) {
        take(a, _monthNames[a[1]!.toLowerCase().substring(0, 3)]!, int.parse(a[2]!));
      } else {
        final b = _enDayMonth.firstMatch(text);
        if (b != null) take(b, _monthNames[b[2]!.toLowerCase().substring(0, 3)]!, int.parse(b[1]!));
      }
    }
    if (found == null && _on(lang, QuickLang.ja)) {
      final m = _jaMonthDay.firstMatch(text);
      if (m != null) take(m, int.parse(m[1]!), int.parse(m[2]!));
    }
    if (found == null) {
      final m = _numDate.firstMatch(text);
      if (m != null) {
        final a = int.parse(m[1]!), b = int.parse(m[2]!);
        // vi: ngày/tháng; en và ja: tháng/ngày; chưa biết ngôn ngữ: chỉ khi một vế > 12 mới rõ.
        if (lang == QuickLang.vi) {
          take(m, b, a);
        } else if (lang == QuickLang.en || lang == QuickLang.ja) {
          take(m, a, b);
        } else if (a > 12 && b <= 12) {
          take(m, b, a);
        } else if (b > 12 && a <= 12) {
          take(m, a, b);
        }
      }
    }
    dayOffset = found;
  }

  for (final (l, re) in _nextWeek) {
    if (!_on(lang, l)) continue;
    final m = re.firstMatch(text);
    if (m == null) continue;
    nextWeek = true;
    text = text.replaceRange(m.start, m.end, ' ');
    break;
  }

  for (final (re, off, wd) in dayOffset != null ? const <(RegExp, int?, int?)>[] : _dayWords(lang)) {
    final m = re.firstMatch(text);
    if (m == null) continue;
    dayOffset = off;
    weekday = wd ?? weekday;
    text = text.replaceRange(m.start, m.end, ' ');
    break;
  }

  final m = start != null ? null : _timeRe.firstMatch(text);
  if (m != null) {
    var h = int.parse(m[1]!);
    final min = m[2] == null ? 0 : int.parse(m[2]!);
    final ap = (m[3] ?? m[4])?.toLowerCase();
    if (h <= 24 && min < 60 && !(h == 24 && min > 0)) {
      if (ap == 'pm' && h < 12) h += 12;
      if (ap == 'am' && h == 12) h = 0;
      var after = text.substring(m.end);
      // Buổi trong ngày ngay sau giờ: "3 chiều" → 15; "9 sáng" giữ nguyên.
      final p = _on(lang, QuickLang.vi) ? _periodRe.firstMatch(after) : null;
      if (p != null && ap == null) {
        final w = p[1]!.toLowerCase();
        if ((w == 'chiều' || w == 'tối') && h < 12) h += 12;
        if (w == 'đêm' && h == 12) h = 0;
        after = after.substring(p.end);
      }
      text = '${text.substring(0, m.start)} $after';
      start = (h % 24) * 60 + min;
    }
  }

  final title = text
      .replaceAll(RegExp(r'[(（]\s*[)）]'), ' ') // ngoặc rỗng sau khi bỏ "(3pm)"
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp(r'\s+([.,;:])'), (m) => m[1]!)
      .replaceAll(RegExp(r'^[\s,;:.\-–—]+|[\s,;:.\-–—]+$'), '')
      .trim();
  if (nextWeek) {
    if (weekday != null) {
      weekOffset = 1;
    } else {
      dayOffset ??= 7;
    }
  }
  if (rrule == 'FREQ=WEEKLY' && weekday != null) rrule = 'FREQ=WEEKLY;BYDAY=${_wdCode[weekday]}';
  return QuickParse(title: title, dayOffset: dayOffset, weekday: weekday, startMinutes: start, durationMinutes: duration ?? rangeDuration, rrule: rrule, weekOffset: weekOffset);
}

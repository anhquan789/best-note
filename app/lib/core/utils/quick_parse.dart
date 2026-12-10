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
  const QuickParse({required this.title, this.dayOffset, this.weekday, this.startMinutes, this.durationMinutes, this.rrule});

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

/// TODO(M4): chưa hiểu ngày cụ thể ("15/12", "12月5日", "Dec 5"), "tuần sau", "next Monday", khoảng giờ ("2-3pm");
/// ngày chỉ qua chip, "hôm nay/mai/mốt" hoặc thứ trong tuần.
/// Hiểu câu gõ tự nhiên: tách ngày, giờ, phần tên còn lại. Không hiểu thì để nguyên toàn bộ làm tên.
/// [lang] là ngôn ngữ ứng dụng; chỉ từ khóa của ngôn ngữ đó được hiểu (null = cả ba). Từ khóa không thuộc ngôn ngữ đó ở lại trong tên để người dùng tự xử lý.
QuickParse parseQuick(String input, {QuickLang? lang}) {
  var text = input;
  int? dayOffset, weekday, start, duration;
  String? rrule;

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

  for (final (re, off, wd) in _dayWords(lang)) {
    final m = re.firstMatch(text);
    if (m == null) continue;
    dayOffset = off;
    weekday = wd ?? weekday;
    text = text.replaceRange(m.start, m.end, ' ');
    break;
  }

  final m = _timeRe.firstMatch(text);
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
  if (rrule == 'FREQ=WEEKLY' && weekday != null) rrule = 'FREQ=WEEKLY;BYDAY=${_wdCode[weekday]}';
  return QuickParse(title: title, dayOffset: dayOffset, weekday: weekday, startMinutes: start, durationMinutes: duration, rrule: rrule);
}

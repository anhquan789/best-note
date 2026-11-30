/// Kết quả hiểu câu gõ tự nhiên khi tạo sự kiện nhanh ("Họp 3pm mai", "明日15時 会議").
class QuickParse {
  const QuickParse({required this.title, this.dayOffset, this.weekday, this.startMinutes});

  /// Phần còn lại sau khi bỏ cụm ngày/giờ.
  final String title;

  /// Số ngày so với hôm nay ("hôm nay" = 0, "mai" = 1, "mốt" = 2); null nếu không nói ngày hoặc nói thứ trong tuần.
  final int? dayOffset;

  /// Thứ trong tuần theo `DateTime.weekday` (1 = Thứ Hai … 7 = Chủ Nhật) khi người dùng nói "thứ Sáu", "Friday", "金曜日"; null nếu không.
  final int? weekday;

  /// Giờ bắt đầu tính bằng phút từ 00:00; null nếu không nói giờ.
  final int? startMinutes;

  bool get hasDay => dayOffset != null || weekday != null;
  bool get hasTime => startMinutes != null;
}

/// Ngày của lần xuất hiện kế tiếp của [weekday] kể từ [today] (hôm nay tính nếu trùng thứ).
int daysUntilWeekday(DateTime today, int weekday) => (weekday - today.weekday) % 7;

final _dayWords = <(RegExp, int?, int?)>[
  // (mẫu, dayOffset, weekday) — mẫu dài trước mẫu ngắn.
  (RegExp(r'(?:ngày\s+kia|ngày\s+mốt|\bmốt\b)', caseSensitive: false), 2, null),
  (RegExp(r'(?:hôm\s+nay|\btoday\b|今日)', caseSensitive: false), 0, null),
  (RegExp(r'(?:ngày\s+mai|\btomorrow\b|明日)', caseSensitive: false), 1, null),
  // "mai" chỉ tính khi viết thường để không nuốt tên riêng ("Gặp Mai Linh").
  (RegExp(r'\bmai\b'), 1, null),
  (RegExp(r'(?:thứ\s+hai|\bmonday\b|月曜日?)', caseSensitive: false), null, 1),
  (RegExp(r'(?:thứ\s+ba\b|\btuesday\b|火曜日?)', caseSensitive: false), null, 2),
  (RegExp(r'(?:thứ\s+tư|\bwednesday\b|水曜日?)', caseSensitive: false), null, 3),
  (RegExp(r'(?:thứ\s+năm|\bthursday\b|木曜日?)', caseSensitive: false), null, 4),
  (RegExp(r'(?:thứ\s+sáu|\bfriday\b|金曜日?)', caseSensitive: false), null, 5),
  (RegExp(r'(?:thứ\s+bảy|\bsaturday\b|土曜日?)', caseSensitive: false), null, 6),
  (RegExp(r'(?:chủ\s+nhật|\bsunday\b|日曜日?)', caseSensitive: false), null, 7),
];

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
QuickParse parseQuick(String input) {
  var text = input;
  int? dayOffset, weekday, start;

  for (final (re, off, wd) in _dayWords) {
    final m = re.firstMatch(text);
    if (m == null) continue;
    dayOffset = off;
    weekday = wd;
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
      final p = _periodRe.firstMatch(after);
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
  return QuickParse(title: title, dayOffset: dayOffset, weekday: weekday, startMinutes: start);
}

// Chữ thành sự kiện (SCR-NOTE-TOEVENT): nhận ra ngày giờ tiếng Việt/Nhật trong chữ. Chỉ chạy trên máy, logic thuần.
import '../../core/utils/zoned_time.dart';

class DateHit {
  const DateHit({required this.start, required this.end, required this.text, required this.day, this.minuteOfDay, this.askMinutes = const []});
  final int start, end;
  final String text;

  /// Ngày (00:00, giờ địa phương của người xem).
  final DateTime day;

  /// Phút trong ngày; null = chưa có giờ.
  final int? minuteOfDay;

  /// Khi mơ hồ (ví dụ "5h" sáng hay chiều): các lựa chọn để hỏi lại; rỗng = rõ.
  final List<int> askMinutes;
  bool get ambiguous => askMinutes.isNotEmpty;
}

class _Tok {
  _Tok(this.start, this.end, {this.day, this.minute, this.ask = const []});
  final int start, end;
  final DateTime? day;
  final int? minute;
  final List<int> ask;
  bool get isDate => day != null;
}

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime? _validDate(int y, int m, int d) {
  final x = DateTime(y, m, d);
  return x.year == y && x.month == m && x.day == d ? x : null;
}

const _viWeekday = {'hai': 1, 'ba': 2, 'tư': 3, 'năm': 4, 'sáu': 5, 'bảy': 6};
const _jaWeekday = {'月': 1, '火': 2, '水': 3, '木': 4, '金': 5, '土': 6, '日': 7};

DateTime _weekday(DateTime today, int target, bool nextWeek) {
  if (nextWeek) return today.add(Duration(days: (8 - today.weekday) + (target - 1)));
  var ahead = (target - today.weekday) % 7;
  if (ahead == 0) ahead = 7;
  return today.add(Duration(days: ahead));
}

/// Giờ từ số [h], phút [min] và buổi [period] (sáng/trưa/chiều/tối hoặc 午前/午後). Trả (phút trong ngày, các lựa chọn khi mơ hồ) hoặc null nếu không hợp lệ.
(int, List<int>)? _clock(int h, int min, String? period) {
  if (h > 23 || min > 59) return null;
  int m(int hh) => hh * 60 + min;
  switch (period) {
    case 'sáng' || '午前':
      return h > 12 ? null : (m(h == 12 ? 0 : h), const []);
    case 'trưa':
      return h > 12 ? null : (m(h == 12 ? 12 : h < 6 ? h + 12 : h), const []);
    case 'chiều' || 'tối' || '午後':
      return h > 12 ? null : (m(h == 12 ? (period == 'tối' ? 0 : 12) : h + 12), const []);
  }
  if (h >= 1 && h <= 6) return (m(h), [m(h), m(h + 12)]);
  return (m(h), const []);
}

final _viRel = RegExp(r'(?<![\p{L}])(ngày\s+mai|ngày\s+kia|hôm\s+nay|mai|mốt)(?![\p{L}])', unicode: true);
final _viWd = RegExp(r'(?<![\p{L}])(?:(tuần\s+sau)\s+)?(?:thứ\s+(hai|ba|tư|năm|sáu|bảy)|thứ\s+([2-7])|(chủ\s+nhật))(?:\s+(tuần\s+sau))?(?![\p{L}])', unicode: true);
final _dm = RegExp(r'(?<![\d/])(\d{1,2})/(\d{1,2})(?![\d/])');
final _viTime = RegExp(r'(?<![\p{L}\d:])(?:(sáng|trưa|chiều|tối)\s*)?(\d{1,2})(?:h(\d{2})?|\s*giờ(?:\s*(\d{2})(?!\d))?)(?:\s*(sáng|trưa|chiều|tối)(?![\p{L}]))?(?![\p{L}])', unicode: true);
final _hhmm = RegExp(r'(?<![\p{L}\d:])(\d{1,2}):(\d{2})(?![\d:])', unicode: true);
final _jaRel = RegExp(r'明後日|明日|今日');
final _jaWd = RegExp(r'(来週)?([月火水木金土日])曜日?');
final _jaTime = RegExp(r'(午前|午後)?(\d{1,2})時(?:(\d{1,2})分)?');

final _fillerGap = RegExp(r'^[\s,、]*(?:lúc|vào|に)?[\s,、]*$');
final _spaceGap = RegExp(r'^\s*$');

/// [now] là giờ địa phương hiện tại của người xem.
List<DateHit> parseDateHits(String text, DateTime now) {
  if (text.isEmpty) return const [];
  final today = _dayOnly(now);
  final toks = <_Tok>[];

  for (final m in _viRel.allMatches(text)) {
    final w = m.group(1)!.replaceAll(RegExp(r'\s+'), ' ');
    final add = switch (w) { 'hôm nay' => 0, 'ngày mai' || 'mai' => 1, _ => 2 };
    toks.add(_Tok(m.start, m.end, day: today.add(Duration(days: add))));
  }
  for (final m in _viWd.allMatches(text)) {
    final target = m.group(4) != null ? 7 : m.group(2) != null ? _viWeekday[m.group(2)]! : int.parse(m.group(3)!) - 1;
    toks.add(_Tok(m.start, m.end, day: _weekday(today, target, m.group(1) != null || m.group(5) != null)));
  }
  for (final m in _dm.allMatches(text)) {
    final mo = int.parse(m.group(2)!), d = int.parse(m.group(1)!);
    var x = _validDate(today.year, mo, d);
    if (x != null && x.isBefore(today)) x = _validDate(today.year + 1, mo, d);
    if (x != null) toks.add(_Tok(m.start, m.end, day: x));
  }
  for (final m in _jaRel.allMatches(text)) {
    final add = switch (m.group(0)) { '今日' => 0, '明日' => 1, _ => 2 };
    toks.add(_Tok(m.start, m.end, day: today.add(Duration(days: add))));
  }
  for (final m in _jaWd.allMatches(text)) {
    toks.add(_Tok(m.start, m.end, day: _weekday(today, _jaWeekday[m.group(2)]!, m.group(1) != null)));
  }

  void time(Match m, int h, int min, String? period) {
    final c = _clock(h, min, period);
    if (c != null) toks.add(_Tok(m.start, m.end, minute: c.$1, ask: c.$2));
  }

  for (final m in _viTime.allMatches(text)) {
    time(m, int.parse(m.group(2)!), int.parse(m.group(3) ?? m.group(4) ?? '0'), m.group(1) ?? m.group(5));
  }
  for (final m in _hhmm.allMatches(text)) {
    time(m, int.parse(m.group(1)!), int.parse(m.group(2)!), null);
  }
  for (final m in _jaTime.allMatches(text)) {
    time(m, int.parse(m.group(2)!), int.parse(m.group(3) ?? '0'), m.group(1));
  }

  toks.sort((a, b) => a.start.compareTo(b.start));
  // Bỏ cụm chồng lên cụm trước.
  final clean = <_Tok>[];
  for (final t in toks) {
    if (clean.isNotEmpty && t.start < clean.last.end) continue;
    clean.add(t);
  }

  final hits = <DateHit>[];
  for (var i = 0; i < clean.length; i++) {
    final a = clean[i];
    final b = i + 1 < clean.length ? clean[i + 1] : null;
    if (a.isDate && b != null && !b.isDate && _fillerGap.hasMatch(text.substring(a.end, b.start))) {
      hits.add(DateHit(start: a.start, end: b.end, text: text.substring(a.start, b.end), day: a.day!, minuteOfDay: b.ask.isEmpty ? b.minute : null, askMinutes: b.ask));
      i++;
    } else if (!a.isDate && b != null && b.isDate && _spaceGap.hasMatch(text.substring(a.end, b.start))) {
      hits.add(DateHit(start: a.start, end: b.end, text: text.substring(a.start, b.end), day: b.day!, minuteOfDay: a.ask.isEmpty ? a.minute : null, askMinutes: a.ask));
      i++;
    } else if (a.isDate) {
      hits.add(DateHit(start: a.start, end: a.end, text: text.substring(a.start, a.end), day: a.day!));
    } else {
      // Chỉ có giờ: hôm nay nếu còn phía trước, qua rồi thì ngày mai.
      final ref = a.ask.isEmpty ? a.minute! : a.ask.last;
      final day = ref > now.hour * 60 + now.minute ? today : today.add(const Duration(days: 1));
      hits.add(DateHit(start: a.start, end: a.end, text: text.substring(a.start, a.end), day: day, minuteOfDay: a.ask.isEmpty ? a.minute : null, askMinutes: a.ask));
    }
  }
  return hits;
}

/// Đổi ngày + [minute] (mặc định giờ trong hit; chưa có giờ thì 00:00) sang UTC theo múi giờ [tz].
DateTime hitStartUtc(DateHit hit, String tz, {int? minute}) {
  final min = minute ?? hit.minuteOfDay ?? 0;
  return utcFromWall(DateTime(hit.day.year, hit.day.month, hit.day.day, min ~/ 60, min % 60), tz);
}

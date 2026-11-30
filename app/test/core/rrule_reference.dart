import 'dart:math';

/// Bản tham chiếu VIẾT ĐƠN GIẢN (duyệt từng ngày, kiểm từng ngày có khớp luật không) dùng để so với bộ tính RRULE thật.
/// Cố ý khác hẳn cách làm của bản thật (bản thật đi theo từng chu kỳ): hai cách độc lập cùng ra kết quả mới đáng tin.
class RefSpec {
  RefSpec({required this.freq, this.interval = 1, this.byDay = const [], this.byMonthDay = const [], this.byMonth = const [], this.wkst = DateTime.monday, this.count, this.untilDay});
  final String freq; // DAILY, WEEKLY, MONTHLY, YEARLY
  final int interval;

  /// (thứ 1..7, thứ tự hoặc null)
  final List<(int, int?)> byDay;
  final List<int> byMonthDay, byMonth;
  final int wkst;
  final int? count;

  /// Ngày UNTIL (bao gồm) so theo ngày của giờ tường; null = không.
  final DateTime? untilDay;

  static const _names = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

  String toRule() {
    final p = <String>['FREQ=$freq'];
    if (interval != 1) p.add('INTERVAL=$interval');
    if (byMonth.isNotEmpty) p.add('BYMONTH=${byMonth.join(',')}');
    if (byMonthDay.isNotEmpty) p.add('BYMONTHDAY=${byMonthDay.join(',')}');
    if (byDay.isNotEmpty) p.add('BYDAY=${byDay.map((d) => '${d.$2 ?? ''}${_names[d.$1 - 1]}').join(',')}');
    if (wkst != DateTime.monday) p.add('WKST=${_names[wkst - 1]}');
    if (count != null) p.add('COUNT=$count');
    if (untilDay != null) p.add('UNTIL=${untilDay!.year.toString().padLeft(4, '0')}${untilDay!.month.toString().padLeft(2, '0')}${untilDay!.day.toString().padLeft(2, '0')}');
    return p.join(';');
  }
}

DateTime _d(DateTime x) => DateTime.utc(x.year, x.month, x.day);
int _days(DateTime a, DateTime b) => _d(b).difference(_d(a)).inDays;
int _monthLen(int y, int m) => DateTime.utc(y, m + 1, 0).day;

bool _nthWeekdayInMonth(DateTime d, int weekday, int n) {
  if (d.weekday != weekday) return false;
  if (n > 0) return (d.day - 1) ~/ 7 + 1 == n;
  return (_monthLen(d.year, d.month) - d.day) ~/ 7 + 1 == -n;
}

bool _nthWeekdayInYear(DateTime d, int weekday, int n) {
  if (d.weekday != weekday) return false;
  final doy = _days(DateTime.utc(d.year, 1, 1), d); // 0-based
  final daysInYear = _days(DateTime.utc(d.year, 1, 1), DateTime.utc(d.year + 1, 1, 1));
  if (n > 0) return doy ~/ 7 + 1 == n;
  return (daysInYear - 1 - doy) ~/ 7 + 1 == -n;
}

DateTime _weekStart(DateTime d, int wkst) => _d(d).subtract(Duration(days: (d.weekday - wkst + 7) % 7));

bool _monthDayMatches(DateTime d, List<int> list) => list.any((v) => v > 0 ? d.day == v : d.day == _monthLen(d.year, d.month) + 1 + v);

/// Mọi ngày khớp luật từ [start] đến [end] (bao gồm), CHƯA áp COUNT.
bool matches(RefSpec s, DateTime start, DateTime d) {
  if (d.isBefore(_d(start))) return false;
  switch (s.freq) {
    case 'DAILY':
      if (_days(start, d) % s.interval != 0) return false;
      return s.byDay.isEmpty || s.byDay.any((b) => b.$1 == d.weekday);
    case 'WEEKLY':
      final w = _days(_weekStart(start, s.wkst), _weekStart(d, s.wkst)) ~/ 7;
      if (w % s.interval != 0) return false;
      final want = s.byDay.isEmpty ? [(start.weekday, null)] : s.byDay;
      return want.any((b) => b.$1 == d.weekday);
    case 'MONTHLY':
      final m = (d.year - start.year) * 12 + d.month - start.month;
      if (m % s.interval != 0) return false;
      final hasMd = s.byMonthDay.isNotEmpty, hasBd = s.byDay.isNotEmpty;
      if (!hasMd && !hasBd) return d.day == start.day;
      if (hasMd && !_monthDayMatches(d, s.byMonthDay)) return false;
      if (hasBd && !s.byDay.any((b) => b.$2 == null ? b.$1 == d.weekday : _nthWeekdayInMonth(d, b.$1, b.$2!))) return false;
      return true;
    case 'YEARLY':
      if ((d.year - start.year) % s.interval != 0) return false;
      final months = s.byMonth.isEmpty ? [start.month] : s.byMonth;
      final hasMd = s.byMonthDay.isNotEmpty, hasBd = s.byDay.isNotEmpty;
      if (!hasBd && !hasMd) return months.contains(d.month) && d.day == start.day;
      if (hasBd && s.byMonth.isEmpty) {
        // thứ tự tính theo cả năm
        return s.byDay.any((b) => b.$2 == null ? b.$1 == d.weekday : _nthWeekdayInYear(d, b.$1, b.$2!));
      }
      if (!months.contains(d.month)) return false;
      if (hasMd && !_monthDayMatches(d, s.byMonthDay)) return false;
      if (hasBd && !s.byDay.any((b) => b.$2 == null ? b.$1 == d.weekday : _nthWeekdayInMonth(d, b.$1, b.$2!))) return false;
      return true;
  }
  throw StateError(s.freq);
}

/// Các NGÀY (ngày thuần UTC) xảy ra theo luật, theo thứ tự, áp COUNT và UNTIL, trong khoảng đến [endDay] (bao gồm).
List<DateTime> referenceDays(RefSpec s, DateTime start, DateTime endDay) {
  final out = <DateTime>[];
  var d = _d(start);
  final until = s.untilDay;
  while (!d.isAfter(endDay)) {
    if (until != null && d.isAfter(until)) break;
    if (matches(s, start, d)) {
      out.add(d);
      if (s.count != null && out.length >= s.count!) break;
    }
    d = d.add(const Duration(days: 1));
  }
  return out;
}

/// Sinh một luật ngẫu nhiên thuộc các dạng đã nêu trong tài liệu.
RefSpec randomSpec(Random r, DateTime start) {
  T pick<T>(List<T> l) => l[r.nextInt(l.length)];
  List<T> some<T>(List<T> l, int max) {
    final c = <T>{};
    final n = 1 + r.nextInt(max);
    while (c.length < n) {
      c.add(pick(l));
    }
    return c.toList();
  }

  final wkst = pick([DateTime.monday, DateTime.sunday, DateTime.saturday]);
  final int? count = r.nextInt(3) == 0 ? 1 + r.nextInt(25) : null;
  DateTime? until;
  if (count == null && r.nextInt(3) == 0) until = _d(start).add(Duration(days: 30 + r.nextInt(900)));
  final weekdays = [1, 2, 3, 4, 5, 6, 7];
  final ordinals = [1, 2, 3, 4, -1, -2];
  final monthDays = [for (var i = 1; i <= 31; i++) i, -1, -2, -3];
  switch (r.nextInt(4)) {
    case 0:
      return RefSpec(freq: 'DAILY', interval: 1 + r.nextInt(5), byDay: r.nextBool() ? [for (final w in some(weekdays, 4)) (w, null)] : [], count: count, untilDay: until);
    case 1:
      return RefSpec(freq: 'WEEKLY', interval: 1 + r.nextInt(3), byDay: r.nextInt(4) == 0 ? [] : [for (final w in some(weekdays, 4)) (w, null)], wkst: wkst, count: count, untilDay: until);
    case 2:
      switch (r.nextInt(4)) {
        case 0:
          return RefSpec(freq: 'MONTHLY', interval: 1 + r.nextInt(4), byMonthDay: some(monthDays, 3), count: count, untilDay: until);
        case 1:
          return RefSpec(freq: 'MONTHLY', interval: 1 + r.nextInt(4), byDay: [for (final w in some(weekdays, 2)) (w, pick(ordinals))], count: count, untilDay: until);
        case 2:
          return RefSpec(freq: 'MONTHLY', interval: 1 + r.nextInt(4), count: count, untilDay: until);
        default:
          return RefSpec(freq: 'MONTHLY', interval: 1 + r.nextInt(2), byDay: [for (final w in some(weekdays, 2)) (w, null)], byMonthDay: some([for (var i = 1; i <= 31; i++) i], 8), count: count, untilDay: until);
      }
    default:
      final months = some([for (var i = 1; i <= 12; i++) i], 4)..sort();
      switch (r.nextInt(4)) {
        case 0:
          return RefSpec(freq: 'YEARLY', interval: 1 + r.nextInt(3), byMonth: months, byMonthDay: some(monthDays, 2), count: count, untilDay: until);
        case 1:
          return RefSpec(freq: 'YEARLY', interval: 1 + r.nextInt(3), byMonth: months, byDay: [for (final w in some(weekdays, 2)) (w, pick(ordinals))], count: count, untilDay: until);
        case 2:
          return RefSpec(freq: 'YEARLY', interval: 1 + r.nextInt(3), count: count, untilDay: until);
        default:
          return RefSpec(freq: 'YEARLY', interval: 1 + r.nextInt(3), byMonth: months, count: count, untilDay: until);
      }
  }
}

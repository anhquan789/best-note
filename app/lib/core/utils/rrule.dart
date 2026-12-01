import 'zoned_time.dart';

/// Bộ tính luật lặp RFC 5545 (RRULE) cho sự kiện lịch. Logic thuần, không đọc đồng hồ hay ngẫu nhiên.
///
/// Phần được hỗ trợ: FREQ (DAILY, WEEKLY, MONTHLY, YEARLY), INTERVAL, COUNT, UNTIL (ngày hoặc UTC), BYDAY (có thứ tự như 1MO, -1FR),
/// BYMONTHDAY (kể cả số âm), BYMONTH, BYSETPOS, WKST, và EXDATE (truyền riêng). Phần chưa hỗ trợ (BYYEARDAY, BYWEEKNO, BYHOUR, ...) bị từ chối
/// bằng [FormatException] chứ không im lặng bỏ qua để không hiện sai lịch.
///
/// Quy ước (khớp python-dateutil, kiểm bằng bảng ví dụ RFC trong test):
/// - Chỉ sinh các ngày khớp luật; DTSTART chỉ là lần đầu nếu nó khớp luật. Ngày không tồn tại (31/4, 30/2, 29/2 năm thường) bị bỏ qua.
/// - COUNT đếm mọi lần xảy ra do luật sinh ra (kể cả lần sau đó bị EXDATE loại).
/// - Sự kiện có giờ lặp theo GIỜ TƯỜNG của múi giờ sự kiện nên giữ đúng giờ qua giờ mùa hè (mỗi lần đổi giờ tường sang UTC riêng);
///   giờ rơi vào khoảng nhảy được đẩy tới sau khoảng nhảy (xem `utcFromWall`).
enum RFreq { daily, weekly, monthly, yearly }

class ByDay {
  const ByDay(this.weekday, [this.ordinal]);

  /// DateTime.monday..sunday.
  final int weekday;

  /// Thứ tự trong tháng/năm (1, 2, -1 là cuối cùng...) hoặc null = mọi tuần.
  final int? ordinal;
}

const _dayCodes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

class RRule {
  RRule._({required this.freq, required this.interval, required this.byDay, required this.byMonthDay, required this.byMonth, required this.bySetPos, required this.wkst, this.count, this.until, this.untilIsDate = false});

  /// Đọc luật dạng `FREQ=WEEKLY;BYDAY=MO,WE` (có hoặc không có tiền tố `RRULE:`). Sai cú pháp hoặc phần chưa hỗ trợ → [FormatException].
  factory RRule.parse(String input) {
    var s = input.trim();
    if (s.toUpperCase().startsWith('RRULE:')) s = s.substring(6);
    if (s.isEmpty) throw const FormatException('Luật lặp rỗng');
    final parts = <String, String>{};
    for (final p in s.split(';')) {
      final i = p.indexOf('=');
      if (i <= 0 || i == p.length - 1) throw FormatException('Phần không hợp lệ: "$p"');
      final k = p.substring(0, i).toUpperCase();
      if (parts.containsKey(k)) throw FormatException('Trùng phần $k');
      parts[k] = p.substring(i + 1).toUpperCase();
    }
    const known = {'FREQ', 'INTERVAL', 'COUNT', 'UNTIL', 'BYDAY', 'BYMONTHDAY', 'BYMONTH', 'BYSETPOS', 'WKST'};
    for (final k in parts.keys) {
      if (!known.contains(k)) throw FormatException('Phần chưa hỗ trợ: $k');
    }
    final freqText = parts['FREQ'];
    if (freqText == null) throw const FormatException('Thiếu FREQ');
    final freq = switch (freqText) {
      'DAILY' => RFreq.daily,
      'WEEKLY' => RFreq.weekly,
      'MONTHLY' => RFreq.monthly,
      'YEARLY' => RFreq.yearly,
      _ => throw FormatException('FREQ chưa hỗ trợ: $freqText'),
    };
    int positive(String key, String v) {
      final n = int.tryParse(v);
      if (n == null || n < 1) throw FormatException('$key phải là số nguyên >= 1: $v');
      return n;
    }

    List<int> ints(String key, String v, int lo, int hi) {
      final out = <int>[];
      for (final x in v.split(',')) {
        final n = int.tryParse(x);
        if (n == null || n == 0 || n < lo || n > hi) throw FormatException('$key không hợp lệ: $x');
        out.add(n);
      }
      return out;
    }

    int weekday(String code) {
      final i = _dayCodes.indexOf(code);
      if (i < 0) throw FormatException('Thứ không hợp lệ: $code');
      return i + 1;
    }

    final interval = parts.containsKey('INTERVAL') ? positive('INTERVAL', parts['INTERVAL']!) : 1;
    final count = parts.containsKey('COUNT') ? positive('COUNT', parts['COUNT']!) : null;
    DateTime? until;
    var untilIsDate = false;
    if (parts.containsKey('UNTIL')) {
      final u = parts['UNTIL']!;
      final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})Z)?$').firstMatch(u);
      if (m == null) throw FormatException('UNTIL không hợp lệ: $u');
      final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
      if (m[4] == null) {
        until = DateTime.utc(y, mo, d);
        untilIsDate = true;
      } else {
        until = DateTime.utc(y, mo, d, int.parse(m[4]!), int.parse(m[5]!), int.parse(m[6]!));
      }
    }
    if (count != null && until != null) throw const FormatException('COUNT và UNTIL không được đi cùng nhau');

    final byDay = <ByDay>[];
    if (parts.containsKey('BYDAY')) {
      for (final x in parts['BYDAY']!.split(',')) {
        final m = RegExp(r'^([+-]?\d{1,2})?([A-Z]{2})$').firstMatch(x);
        if (m == null) throw FormatException('BYDAY không hợp lệ: $x');
        int? ord;
        if (m[1] != null) {
          ord = int.parse(m[1]!);
          if (ord == 0 || ord.abs() > 53) throw FormatException('Thứ tự trong BYDAY không hợp lệ: $x');
          if (freq != RFreq.monthly && freq != RFreq.yearly) throw FormatException('BYDAY có thứ tự chỉ dùng với MONTHLY/YEARLY: $x');
        }
        byDay.add(ByDay(weekday(m[2]!), ord));
      }
    }
    final wkst = parts.containsKey('WKST') ? weekday(parts['WKST']!) : DateTime.monday;
    return RRule._(
      freq: freq,
      interval: interval,
      count: count,
      until: until,
      untilIsDate: untilIsDate,
      byDay: byDay,
      byMonthDay: parts.containsKey('BYMONTHDAY') ? ints('BYMONTHDAY', parts['BYMONTHDAY']!, -31, 31) : const [],
      byMonth: parts.containsKey('BYMONTH') ? ints('BYMONTH', parts['BYMONTH']!, 1, 12) : const [],
      bySetPos: parts.containsKey('BYSETPOS') ? ints('BYSETPOS', parts['BYSETPOS']!, -366, 366) : const [],
      wkst: wkst,
    );
  }

  final RFreq freq;
  final int interval, wkst;
  final int? count;

  /// UTC. Với [untilIsDate] chỉ có năm/tháng/ngày có nghĩa.
  final DateTime? until;
  final bool untilIsDate;
  final List<ByDay> byDay;
  final List<int> byMonthDay, byMonth, bySetPos;

  /// Dạng chuẩn (thứ tự phần cố định) để lưu và so sánh.
  String toRfc() {
    String two(int n) => n.toString().padLeft(2, '0');
    final p = <String>['FREQ=${freq.name.toUpperCase()}'];
    if (interval != 1) p.add('INTERVAL=$interval');
    if (count != null) p.add('COUNT=$count');
    if (until != null) {
      final u = until!;
      final date = '${u.year.toString().padLeft(4, '0')}${two(u.month)}${two(u.day)}';
      p.add('UNTIL=${untilIsDate ? date : '${date}T${two(u.hour)}${two(u.minute)}${two(u.second)}Z'}');
    }
    if (byMonth.isNotEmpty) p.add('BYMONTH=${byMonth.join(',')}');
    if (byMonthDay.isNotEmpty) p.add('BYMONTHDAY=${byMonthDay.join(',')}');
    if (byDay.isNotEmpty) p.add('BYDAY=${byDay.map((d) => '${d.ordinal ?? ''}${_dayCodes[d.weekday - 1]}').join(',')}');
    if (bySetPos.isNotEmpty) p.add('BYSETPOS=${bySetPos.join(',')}');
    if (wkst != DateTime.monday) p.add('WKST=${_dayCodes[wkst - 1]}');
    return p.join(';');
  }
}

DateTime _plain(DateTime d) => DateTime.utc(d.year, d.month, d.day);
DateTime _addDays(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);
int _daysBetween(DateTime a, DateTime b) => _plain(b).difference(_plain(a)).inDays;
int _monthLen(int y, int m) => DateTime.utc(y, m + 1, 0).day;

/// Ngày [d] có nằm trong danh sách BYMONTHDAY (số âm đếm từ cuối tháng)?
bool _monthDayIn(DateTime d, List<int> list) => list.any((v) => v > 0 ? d.day == v : d.day == _monthLen(d.year, d.month) + 1 + v);

/// Ngày [d] có khớp BYDAY không; [ordinalScope] là phạm vi tính thứ tự: 'month', 'year'.
bool _byDayMatches(DateTime d, List<ByDay> list, {required bool yearScope}) {
  for (final b in list) {
    if (b.weekday != d.weekday) continue;
    final o = b.ordinal;
    if (o == null) return true;
    final int idx, total;
    if (yearScope) {
      final doy = _daysBetween(DateTime.utc(d.year, 1, 1), d);
      idx = doy ~/ 7 + 1;
      total = (_daysBetween(DateTime.utc(d.year, 1, 1), DateTime.utc(d.year + 1, 1, 1)) - 1 - doy) ~/ 7 + 1;
    } else {
      idx = (d.day - 1) ~/ 7 + 1;
      total = (_monthLen(d.year, d.month) - d.day) ~/ 7 + 1;
    }
    if (o > 0 ? idx == o : total == -o) return true;
  }
  return false;
}

List<DateTime> _applySetPos(List<DateTime> set, List<int> pos) {
  if (pos.isEmpty) return set;
  final out = <DateTime>{};
  for (final p in pos) {
    final i = p > 0 ? p - 1 : set.length + p;
    if (i >= 0 && i < set.length) out.add(set[i]);
  }
  return out.toList()..sort();
}

/// Ngày xảy ra (ngày thuần, tăng dần, đã áp COUNT; UNTIL dạng ngày) của luật [r] với ngày bắt đầu [start], dừng khi quá [endDate].
/// [hint]: ngày gần đầu cửa sổ; khi không có COUNT thì nhảy thẳng tới chu kỳ gần đó thay vì duyệt từ DTSTART.
Iterable<DateTime> _walk(RRule r, DateTime start, DateTime endDate, {DateTime? hint}) sync* {
  final startDay = _plain(start);
  final untilDay = (r.until != null && r.untilIsDate) ? _plain(r.until!) : null;
  var produced = 0;

  // Chu kỳ bắt đầu: nhảy tới gần cửa sổ khi không cần đếm COUNT.
  var p = 0;
  if (r.count == null && hint != null && hint.isAfter(startDay)) {
    switch (r.freq) {
      case RFreq.daily:
        p = _daysBetween(startDay, hint) ~/ r.interval - 1;
      case RFreq.weekly:
        p = _daysBetween(_weekStart(startDay, r.wkst), _weekStart(hint, r.wkst)) ~/ 7 ~/ r.interval - 1;
      case RFreq.monthly:
        p = ((hint.year - startDay.year) * 12 + hint.month - startDay.month) ~/ r.interval - 1;
      case RFreq.yearly:
        p = (hint.year - startDay.year) ~/ r.interval - 1;
    }
    if (p < 0) p = 0;
  }

  for (var guard = 0; guard < 2000000; guard++, p++) {
    final period = _periodDates(r, startDay, p);
    if (period.periodStart.isAfter(endDate)) return;
    for (final d in period.dates) {
      if (d.isBefore(startDay)) continue;
      if (untilDay != null && d.isAfter(untilDay)) return;
      if (d.isAfter(endDate)) return;
      yield d;
      produced++;
      if (r.count != null && produced >= r.count!) return;
    }
  }
}

DateTime _weekStart(DateTime d, int wkst) => _addDays(_plain(d), -((d.weekday - wkst + 7) % 7));

class _Period {
  _Period(this.periodStart, this.dates);
  final DateTime periodStart;
  final List<DateTime> dates;
}

/// Các ngày của chu kỳ thứ [p] (đã lọc theo BY*, đã áp BYSETPOS, tăng dần) và ngày đầu chu kỳ.
_Period _periodDates(RRule r, DateTime start, int p) {
  bool inMonths(DateTime d) => r.byMonth.isEmpty || r.byMonth.contains(d.month);
  switch (r.freq) {
    case RFreq.daily:
      final d = _addDays(start, p * r.interval);
      final ok = inMonths(d) && (r.byMonthDay.isEmpty || _monthDayIn(d, r.byMonthDay)) && (r.byDay.isEmpty || r.byDay.any((b) => b.weekday == d.weekday));
      return _Period(d, ok ? [d] : const []);
    case RFreq.weekly:
      final ws = _addDays(_weekStart(start, r.wkst), 7 * r.interval * p);
      final want = r.byDay.isEmpty ? [start.weekday] : [for (final b in r.byDay) b.weekday];
      final days = <DateTime>[];
      for (var i = 0; i < 7; i++) {
        final d = _addDays(ws, i);
        if (want.contains(d.weekday) && inMonths(d) && (r.byMonthDay.isEmpty || _monthDayIn(d, r.byMonthDay))) days.add(d);
      }
      return _Period(ws, _applySetPos(days, r.bySetPos));
    case RFreq.monthly:
      final total = start.year * 12 + start.month - 1 + p * r.interval;
      final y = total ~/ 12, m = total % 12 + 1;
      final first = DateTime.utc(y, m, 1);
      if (r.byMonth.isNotEmpty && !r.byMonth.contains(m)) return _Period(first, const []);
      final days = <DateTime>[];
      for (var day = 1; day <= _monthLen(y, m); day++) {
        final d = DateTime.utc(y, m, day);
        final hasMd = r.byMonthDay.isNotEmpty, hasBd = r.byDay.isNotEmpty;
        final bool ok;
        if (!hasMd && !hasBd) {
          ok = d.day == start.day;
        } else {
          ok = (!hasMd || _monthDayIn(d, r.byMonthDay)) && (!hasBd || _byDayMatches(d, r.byDay, yearScope: false));
        }
        if (ok) days.add(d);
      }
      return _Period(first, _applySetPos(days, r.bySetPos));
    case RFreq.yearly:
      final y = start.year + p * r.interval;
      final first = DateTime.utc(y, 1, 1);
      final hasMd = r.byMonthDay.isNotEmpty, hasBd = r.byDay.isNotEmpty;
      // BYDAY có thứ tự mà không có BYMONTH: thứ tự tính theo cả năm (ví dụ 20MO).
      final yearScope = hasBd && r.byMonth.isEmpty && !hasMd;
      final months = r.byMonth.isNotEmpty ? r.byMonth : ((hasMd || hasBd) ? [for (var i = 1; i <= 12; i++) i] : [start.month]);
      final days = <DateTime>[];
      for (final m in ([...months]..sort())) {
        for (var day = 1; day <= _monthLen(y, m); day++) {
          final d = DateTime.utc(y, m, day);
          final bool ok;
          if (!hasMd && !hasBd) {
            ok = d.day == start.day;
          } else {
            ok = (!hasMd || _monthDayIn(d, r.byMonthDay)) && (!hasBd || _byDayMatches(d, r.byDay, yearScope: yearScope));
          }
          if (ok) days.add(d);
        }
      }
      return _Period(first, _applySetPos(days, r.bySetPos));
  }
}

/// Các lần xảy ra của sự kiện CÓ GIỜ (thời điểm UTC bắt đầu) trong [fromUtc, toUtc), theo thứ tự.
/// [startUtc] là lần đầu (DTSTART), [tz] múi giờ IANA của sự kiện (lặp theo giờ tường của múi giờ này), [exdates] là các thời điểm UTC bắt đầu bị loại.
/// Tối đa [limit] lần trả về (các lần đầu trong cửa sổ).
List<DateTime> expandTimed(RRule rule, {required DateTime startUtc, required String tz, required DateTime fromUtc, required DateTime toUtc, List<DateTime> exdates = const [], int limit = 1000}) {
  final startWall = wallTime(startUtc, tz);
  final startDay = DateTime.utc(startWall.year, startWall.month, startWall.day);
  final endWall = wallTime(toUtc, tz);
  final endDate = DateTime.utc(endWall.year, endWall.month, endWall.day + 1);
  final fromWall = wallTime(fromUtc, tz);
  final hint = DateTime.utc(fromWall.year, fromWall.month, fromWall.day - 2);
  final ex = {for (final e in exdates) e.toUtc().millisecondsSinceEpoch};
  final out = <DateTime>[];
  for (final d in _walk(rule, startDay, endDate, hint: hint)) {
    final u = utcFromWall(DateTime(d.year, d.month, d.day, startWall.hour, startWall.minute, startWall.second), tz);
    if (rule.until != null && !rule.untilIsDate && u.isAfter(rule.until!)) break;
    if (!u.isBefore(toUtc)) break;
    if (u.isBefore(fromUtc)) continue;
    if (ex.contains(u.millisecondsSinceEpoch)) continue;
    out.add(u);
    if (out.length >= limit) break;
  }
  return out;
}

/// Các lần xảy ra của sự kiện CẢ NGÀY (ngày thuần UTC) trong [fromDay, toDay] (bao gồm hai đầu), theo thứ tự.
/// [exdates] là các ngày bị loại. UNTIL (dù có giờ) so theo ngày.
List<DateTime> expandDates(RRule rule, {required DateTime startDate, required DateTime fromDay, required DateTime toDay, List<DateTime> exdates = const [], int limit = 1000}) {
  final from = _plain(fromDay), to = _plain(toDay);
  final until = rule.until == null ? null : _plain(rule.until!);
  final ex = {for (final e in exdates) _plain(e).millisecondsSinceEpoch};
  final out = <DateTime>[];
  for (final d in _walk(rule, _plain(startDate), to, hint: _addDays(from, -2))) {
    if (until != null && d.isAfter(until)) break;
    if (d.isAfter(to)) break;
    if (d.isBefore(from)) continue;
    if (ex.contains(d.millisecondsSinceEpoch)) continue;
    out.add(d);
    if (out.length >= limit) break;
  }
  return out;
}

import '../../core/utils/rrule.dart';

enum RepeatOption { none, daily, weekly, monthly, custom }

enum RepeatUnit { daily, weekly, monthly }

enum RepeatEnd { never, date, count }

enum EndQuick { month1, month3, yearEnd }

const _codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

DateTime _plain(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Cộng [n] tháng, kẹp về cuối tháng (31/1 + 1 tháng = 28/2, không tràn sang tháng sau).
DateTime _addMonths(DateTime d, int n) {
  final first = DateTime.utc(d.year, d.month + n, 1);
  final last = DateTime.utc(first.year, first.month + 1, 0).day;
  return DateTime.utc(first.year, first.month, d.day > last ? last : d.day);
}

/// Trạng thái màn Lặp (CAL-REPEAT): chuyển qua lại với chuỗi RRULE, kẹp giá trị, xem trước các lần kế tiếp.
/// Bất biến: mọi thay đổi trả về bản mới.
class RepeatDraft {
  const RepeatDraft._({
    required this.startDay,
    required this.option,
    required this.unit,
    required this.interval,
    required this.days,
    required this.end,
    required this.endDate,
    required this.count,
    this.raw,
    this.dirty = false,
  });

  /// [startDay]: ngày của lần đầu (chỉ lấy năm/tháng/ngày).
  factory RepeatDraft.none(DateTime startDay) {
    final s = _plain(startDay);
    return RepeatDraft._(startDay: s, option: RepeatOption.none, unit: RepeatUnit.weekly, interval: 1, days: {s.weekday}, end: RepeatEnd.never, endDate: DateTime.utc(s.year, 12, 31), count: 10);
  }

  /// Suy ra từ luật đã lưu; luật không hỗ trợ giao diện (BYSETPOS, YEARLY…) được giữ nguyên tới khi người dùng chỉnh.
  factory RepeatDraft.fromRule(String? rrule, DateTime startDay) => RepeatDraft._parse(rrule, startDay)._loaded();

  factory RepeatDraft._parse(String? rrule, DateTime startDay) {
    final base = RepeatDraft.none(startDay);
    final text = (rrule ?? '').trim();
    if (text.isEmpty) return base;
    RepeatDraft rawDraft() => base._copy(raw: text, option: RepeatOption.custom);
    final RRule r;
    try {
      r = RRule.parse(text);
    } on FormatException {
      return rawDraft();
    }
    final wd = base.startDay.weekday;
    var x = base;
    switch (r.freq) {
      case RFreq.daily:
        if (r.byDay.isNotEmpty || r.byMonthDay.isNotEmpty || r.byMonth.isNotEmpty || r.bySetPos.isNotEmpty) return rawDraft();
        x = x._copy(unit: RepeatUnit.daily, interval: r.interval, option: r.interval == 1 ? RepeatOption.daily : RepeatOption.custom);
      case RFreq.weekly:
        if (r.byMonthDay.isNotEmpty || r.byMonth.isNotEmpty || r.bySetPos.isNotEmpty || r.byDay.any((d) => d.ordinal != null) || r.wkst != DateTime.monday) return rawDraft();
        final days = r.byDay.isEmpty ? {wd} : {for (final d in r.byDay) d.weekday};
        final quick = r.interval == 1 && days.length == 1 && days.first == wd;
        x = x._copy(unit: RepeatUnit.weekly, interval: r.interval, days: days, option: quick ? RepeatOption.weekly : RepeatOption.custom);
      case RFreq.monthly:
        if (r.byDay.isNotEmpty || r.byMonth.isNotEmpty || r.bySetPos.isNotEmpty || r.byMonthDay.length > 1) return rawDraft();
        if (r.byMonthDay.isNotEmpty && r.byMonthDay.first != base.startDay.day) return rawDraft();
        x = x._copy(unit: RepeatUnit.monthly, interval: r.interval, option: r.interval == 1 ? RepeatOption.monthly : RepeatOption.custom);
      case RFreq.yearly:
        return rawDraft();
    }
    if (r.count != null) {
      x = x._copy(end: RepeatEnd.count, count: r.count!.clamp(2, 99));
    } else if (r.until != null) {
      x = x._copy(end: RepeatEnd.date, endDate: _plain(r.until!));
    }
    return x;
  }

  final DateTime startDay;
  final RepeatOption option;
  final RepeatUnit unit;
  final int interval;
  final Set<int> days;
  final RepeatEnd end;
  final DateTime endDate;
  final int count;

  /// Luật gốc chưa hiểu được (giữ nguyên tới khi người dùng chỉnh).
  final String? raw;
  bool get isRaw => raw != null;

  /// true khi người dùng đã đổi gì đó sau khi nạp (để không ghi lại luật đã bị kẹp/chuẩn hóa khi mở rồi đóng).
  final bool dirty;

  RepeatDraft _loaded() => RepeatDraft._(startDay: startDay, option: option, unit: unit, interval: interval, days: days, end: end, endDate: endDate, count: count, raw: raw);

  RepeatDraft _copy({RepeatOption? option, RepeatUnit? unit, int? interval, Set<int>? days, RepeatEnd? end, DateTime? endDate, int? count, String? raw}) => RepeatDraft._(
        startDay: startDay,
        option: option ?? this.option,
        unit: unit ?? this.unit,
        interval: interval ?? this.interval,
        days: days ?? this.days,
        end: end ?? this.end,
        endDate: endDate ?? this.endDate,
        count: count ?? this.count,
        raw: raw,
        dirty: true,
      );

  RepeatDraft withOption(RepeatOption o) {
    if (o == RepeatOption.custom && interval == 1 && unit == RepeatUnit.weekly && days.length == 1) {
      final wd = startDay.weekday;
      return _copy(option: o, interval: 2, days: (wd == 1 || wd == 3) ? {1, 3} : {wd});
    }
    return _copy(option: o);
  }

  RepeatDraft withUnit(RepeatUnit u) => _copy(unit: u);
  RepeatDraft withInterval(int n) => _copy(interval: n.clamp(1, 30));

  RepeatDraft toggleDay(int weekday) {
    final next = {...days};
    if (!next.remove(weekday)) {
      next.add(weekday);
    } else if (next.isEmpty) {
      return this;
    }
    return _copy(days: next);
  }

  RepeatDraft withEnd(RepeatEnd e) => _copy(end: e);
  RepeatDraft withEndDate(DateTime d) {
    final p = _plain(d);
    return _copy(endDate: p.isBefore(startDay) ? startDay : p);
  }

  RepeatDraft withEndQuick(EndQuick q) => withEndDate(switch (q) {
        EndQuick.month1 => _addMonths(startDay, 1),
        EndQuick.month3 => _addMonths(startDay, 3),
        EndQuick.yearEnd => DateTime.utc(startDay.year, 12, 31),
      });

  RepeatDraft withCount(int n) => _copy(count: n.clamp(2, 99));

  /// Chuỗi RRULE chuẩn; null = không lặp.
  String? toRrule() {
    if (raw != null && option == RepeatOption.custom) return raw;
    if (option == RepeatOption.none) return null;
    final String freq;
    var n = 1;
    var byDay = <int>{};
    var byMonthDay = false;
    switch (option) {
      case RepeatOption.daily:
        freq = 'DAILY';
      case RepeatOption.weekly:
        freq = 'WEEKLY';
        byDay = {startDay.weekday};
      case RepeatOption.monthly:
        freq = 'MONTHLY';
        byMonthDay = true;
      case RepeatOption.custom:
        n = interval;
        switch (unit) {
          case RepeatUnit.daily:
            freq = 'DAILY';
          case RepeatUnit.weekly:
            freq = 'WEEKLY';
            byDay = days;
          case RepeatUnit.monthly:
            freq = 'MONTHLY';
            byMonthDay = true;
        }
      case RepeatOption.none:
        return null;
    }
    final p = ['FREQ=$freq'];
    if (n > 1) p.add('INTERVAL=$n');
    if (end == RepeatEnd.date) {
      final e = endDate;
      p.add('UNTIL=${e.year.toString().padLeft(4, '0')}${e.month.toString().padLeft(2, '0')}${e.day.toString().padLeft(2, '0')}');
    } else if (end == RepeatEnd.count) {
      p.add('COUNT=$count');
    }
    if (byMonthDay) p.add('BYMONTHDAY=${startDay.day}');
    if (byDay.isNotEmpty) p.add('BYDAY=${([...byDay]..sort()).map((d) => _codes[d - 1]).join(',')}');
    return RRule.parse(p.join(';')).toRfc();
  }

  /// Các ngày của [limit] lần kế tiếp (ngày thuần UTC).
  List<DateTime> nextOccurrences({int limit = 6}) {
    final rule = toRrule();
    if (rule == null) return [startDay];
    try {
      return expandDates(RRule.parse(rule), startDate: startDay, fromDay: startDay, toDay: DateTime.utc(startDay.year + 30, 12, 31), limit: limit);
    } on FormatException {
      return const [];
    }
  }
}

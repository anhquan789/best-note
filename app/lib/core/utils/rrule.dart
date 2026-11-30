// Khung khai báo (bước ĐỎ): cài đặt thật ở bước XANH.

enum RFreq { daily, weekly, monthly, yearly }

class ByDay {
  const ByDay(this.weekday, [this.ordinal]);

  /// DateTime.monday..sunday.
  final int weekday;
  final int? ordinal;
}

class RRule {
  RRule._({required this.freq, required this.interval, required this.byDay, required this.byMonthDay, required this.byMonth, required this.bySetPos, required this.wkst, this.count, this.until, this.untilIsDate = false});

  factory RRule.parse(String s) => throw UnimplementedError('RRule.parse');

  final RFreq freq;
  final int interval, wkst;
  final int? count;
  final DateTime? until;
  final bool untilIsDate;
  final List<ByDay> byDay;
  final List<int> byMonthDay, byMonth, bySetPos;

  String toRfc() => throw UnimplementedError('toRfc');
}

List<DateTime> expandTimed(RRule rule, {required DateTime startUtc, required String tz, required DateTime fromUtc, required DateTime toUtc, List<DateTime> exdates = const [], int limit = 1000}) => throw UnimplementedError('expandTimed');

List<DateTime> expandDates(RRule rule, {required DateTime startDate, required DateTime fromDay, required DateTime toDay, List<DateTime> exdates = const [], int limit = 1000}) => throw UnimplementedError('expandDates');

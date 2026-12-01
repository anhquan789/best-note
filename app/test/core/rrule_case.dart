/// Một ca của bảng ví dụ RFC 5545 (xem rrule_rfc_table.dart, sinh bằng python-dateutil).
class RRuleCase {
  const RRuleCase(this.name, this.dtstart, this.rrule, this.exdates, this.take, this.expected);
  final String name;

  /// Giờ tường tại America/New_York.
  final DateTime dtstart;
  final String rrule;
  final List<DateTime> exdates;
  final int take;
  final List<DateTime> expected;
}

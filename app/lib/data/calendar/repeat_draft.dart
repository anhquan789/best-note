enum RepeatOption { none, daily, weekly, monthly, custom }

enum RepeatUnit { daily, weekly, monthly }

enum RepeatEnd { never, date, count }

enum EndQuick { month1, month3, yearEnd }

/// Trạng thái màn Lặp (CAL-REPEAT): chuyển qua lại với chuỗi RRULE, kẹp giá trị, xem trước các lần kế tiếp.
/// Bất biến: mọi thay đổi trả về bản mới.
class RepeatDraft {
  const RepeatDraft._();

  /// [startDay]: ngày của lần đầu (chỉ lấy năm/tháng/ngày).
  factory RepeatDraft.none(DateTime startDay) => throw UnimplementedError();

  /// Suy ra từ luật đã lưu; luật không hỗ trợ giao diện (BYSETPOS, YEARLY…) được giữ nguyên tới khi người dùng chỉnh.
  factory RepeatDraft.fromRule(String? rrule, DateTime startDay) => throw UnimplementedError();

  DateTime get startDay => throw UnimplementedError();
  RepeatOption get option => throw UnimplementedError();
  RepeatUnit get unit => throw UnimplementedError();
  int get interval => throw UnimplementedError();
  Set<int> get days => throw UnimplementedError();
  RepeatEnd get end => throw UnimplementedError();
  DateTime get endDate => throw UnimplementedError();
  int get count => throw UnimplementedError();
  bool get isRaw => throw UnimplementedError();

  RepeatDraft withOption(RepeatOption o) => throw UnimplementedError();
  RepeatDraft withUnit(RepeatUnit u) => throw UnimplementedError();
  RepeatDraft withInterval(int n) => throw UnimplementedError();
  RepeatDraft toggleDay(int weekday) => throw UnimplementedError();
  RepeatDraft withEnd(RepeatEnd e) => throw UnimplementedError();
  RepeatDraft withEndDate(DateTime d) => throw UnimplementedError();
  RepeatDraft withEndQuick(EndQuick q) => throw UnimplementedError();
  RepeatDraft withCount(int n) => throw UnimplementedError();

  /// Chuỗi RRULE chuẩn; null = không lặp.
  String? toRrule() => throw UnimplementedError();

  /// Các ngày của [limit] lần kế tiếp (ngày thuần UTC).
  List<DateTime> nextOccurrences({int limit = 6}) => throw UnimplementedError();
}

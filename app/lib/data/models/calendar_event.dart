import '../../core/utils/zoned_time.dart';

/// Sự kiện lịch, hai dạng:
/// - Cả ngày ([CalendarEvent.allDay]): ngày thuần, không có giờ và không có múi giờ. [startDate] và
///   [endDate] đều là ngày **bao gồm** (sự kiện 1 ngày có startDate == endDate), lưu dạng `DateTime.utc(y, m, d)`
///   chỉ để mang năm/tháng/ngày. Mọi người xem thấy cùng một ngày dù ở múi giờ nào.
/// - Có giờ ([CalendarEvent.timed]): thời điểm UTC [startUtc] đến [endUtc] (loại trừ) kèm tên múi giờ IANA [tz]
///   của sự kiện; giờ hiển thị đổi theo múi giờ người xem.
class CalendarEvent {
  const CalendarEvent._({required this.id, required this.title, required this.colorIndex, required this.noteId, this.startDate, this.endDate, this.startUtc, this.endUtc, this.tz});

  factory CalendarEvent.allDay({required String id, required String title, required DateTime startDate, DateTime? endDate, int colorIndex = 0, String noteId = ''}) {
    DateTime plain(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final s = plain(startDate), e = plain(endDate ?? startDate);
    assert(!e.isBefore(s), 'endDate (bao gồm) không được trước startDate');
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, startDate: s, endDate: e.isBefore(s) ? s : e);
  }

  factory CalendarEvent.timed({required String id, required String title, required DateTime startUtc, required DateTime endUtc, required String tz, int colorIndex = 0, String noteId = ''}) {
    final s = startUtc.toUtc(), e = endUtc.toUtc();
    assert(!e.isBefore(s), 'endUtc không được trước startUtc');
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, startUtc: s, endUtc: e.isBefore(s) ? s : e, tz: tz);
  }

  final String id, title, noteId;
  final int colorIndex;
  final DateTime? startDate, endDate, startUtc, endUtc;
  final String? tz;

  bool get allDay => startDate != null;

  /// Giờ bắt đầu / kết thúc theo đồng hồ tường của múi giờ người xem [viewerTz]; chỉ dùng cho sự kiện có giờ.
  DateTime startIn(String viewerTz) => wallTime(startUtc!, viewerTz);
  DateTime endIn(String viewerTz) => wallTime(endUtc!, viewerTz);

  /// Ngày đầu của sự kiện theo người xem (cả ngày: ngày thuần).
  DateTime firstDayIn(String viewerTz) => allDay ? DateTime(startDate!.year, startDate!.month, startDate!.day) : _dayOf(startIn(viewerTz));

  /// Sự kiện có rơi vào ngày [day] (ngày trên lịch của người xem) không.
  /// Sự kiện có giờ tính theo [tz] của người xem: kết thúc đúng 00:00 không tính sang ngày kế.
  bool occursOn(DateTime day, {required String tz}) {
    if (allDay) {
      final d = DateTime.utc(day.year, day.month, day.day);
      return !d.isBefore(startDate!) && !d.isAfter(endDate!);
    }
    final d = _dayOf(day);
    final first = _dayOf(wallTime(startUtc!, tz));
    final lastInstant = endUtc!.isAfter(startUtc!) ? endUtc!.subtract(const Duration(seconds: 1)) : startUtc!;
    final last = _dayOf(wallTime(lastInstant, tz));
    return !d.isBefore(first) && !d.isAfter(last);
  }
}

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Dữ liệu đã tải về máy: sự kiện trong khoảng [from, to] (ngoài khoảng đó cần mạng, giống prototype ±2 tháng).
class CalendarData {
  const CalendarData({required this.events, required this.from, required this.to});
  final List<CalendarEvent> events;
  final DateTime from, to;

  bool loaded(DateTime day) => !DateTime(day.year, day.month, day.day).isBefore(from) && !DateTime(day.year, day.month, day.day).isAfter(to);

  /// Sự kiện của ngày [day] theo múi giờ người xem [tz]: cả ngày trước, rồi theo giờ bắt đầu.
  List<CalendarEvent> on(DateTime day, {required String tz}) {
    final list = events.where((e) => e.occursOn(day, tz: tz)).toList()
      ..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.allDay ? a.startDate!.compareTo(b.startDate!) : a.startUtc!.compareTo(b.startUtc!);
      });
    return list;
  }
}

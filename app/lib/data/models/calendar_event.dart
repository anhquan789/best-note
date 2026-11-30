import '../../core/utils/zoned_time.dart';

/// Sự kiện lịch, hai dạng:
/// - Cả ngày ([CalendarEvent.allDay]): ngày thuần, không có giờ và không có múi giờ. [startDate] và
///   [endDate] đều là ngày **bao gồm** (sự kiện 1 ngày có startDate == endDate), lưu dạng `DateTime.utc(y, m, d)`
///   chỉ để mang năm/tháng/ngày. Mọi người xem thấy cùng một ngày dù ở múi giờ nào.
/// - Có giờ ([CalendarEvent.timed]): thời điểm UTC [startUtc] đến [endUtc] (loại trừ) kèm tên múi giờ IANA [tz]
///   của sự kiện; giờ hiển thị đổi theo múi giờ người xem.
class CalendarEvent {
  const CalendarEvent._({required this.id, required this.title, required this.colorIndex, required this.noteId, this.revision = 0, this.startDate, this.endDate, this.startUtc, this.endUtc, this.tz, this.rrule, this.exdates = const []});

  factory CalendarEvent.allDay({required String id, required String title, required DateTime startDate, DateTime? endDate, int colorIndex = 0, String noteId = '', int revision = 0, String? rrule, List<DateTime> exdates = const []}) {
    DateTime plain(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final s = plain(startDate), e = plain(endDate ?? startDate);
    assert(!e.isBefore(s), 'endDate (bao gồm) không được trước startDate');
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, revision: revision, startDate: s, endDate: e.isBefore(s) ? s : e, rrule: rrule, exdates: exdates);
  }

  factory CalendarEvent.timed({required String id, required String title, required DateTime startUtc, required DateTime endUtc, required String tz, int colorIndex = 0, String noteId = '', int revision = 0, String? rrule, List<DateTime> exdates = const []}) {
    final s = startUtc.toUtc(), e = endUtc.toUtc();
    assert(!e.isBefore(s), 'endUtc không được trước startUtc');
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, revision: revision, startUtc: s, endUtc: e.isBefore(s) ? s : e, tz: tz, rrule: rrule, exdates: exdates);
  }

  final String id, title, noteId;
  final int colorIndex;

  /// Số phiên bản do máy chủ/kho cục bộ cấp (tăng mỗi lần ghi). Sửa/xóa kèm revision đã thấy; revision cũ là xung đột
  /// ([CalendarException.conflict]) chứ không ghi đè im lặng, như `NoteDocument.revision`. 0 = chưa từng được lưu.
  final int revision;
  final DateTime? startDate, endDate, startUtc, endUtc;
  final String? tz;

  /// Luật lặp RFC 5545 (khung khai báo, bước ĐỎ).
  final String? rrule;
  final List<DateTime> exdates;
  bool get isRecurring => throw UnimplementedError('isRecurring');
  bool get isOccurrence => throw UnimplementedError('isOccurrence');

  bool get allDay => startDate != null;

  /// Bản sao đổi tên, màu, ghi chú gắn hoặc revision (giữ nguyên dạng cả ngày/có giờ và thời gian).
  CalendarEvent copyWith({String? title, int? colorIndex, String? noteId, int? revision}) => allDay
      ? CalendarEvent.allDay(id: id, title: title ?? this.title, startDate: startDate!, endDate: endDate, colorIndex: colorIndex ?? this.colorIndex, noteId: noteId ?? this.noteId, revision: revision ?? this.revision, rrule: rrule, exdates: exdates)
      : CalendarEvent.timed(id: id, title: title ?? this.title, startUtc: startUtc!, endUtc: endUtc!, tz: tz!, colorIndex: colorIndex ?? this.colorIndex, noteId: noteId ?? this.noteId, revision: revision ?? this.revision, rrule: rrule, exdates: exdates);

  /// Giờ bắt đầu / kết thúc theo đồng hồ tường của múi giờ người xem [viewerTz]; chỉ dùng cho sự kiện có giờ.
  DateTime startIn(String viewerTz) => wallTime(startUtc!, viewerTz);
  DateTime endIn(String viewerTz) => wallTime(endUtc!, viewerTz);

  /// Ngày đầu của sự kiện theo người xem (cả ngày: ngày thuần).
  DateTime firstDayIn(String viewerTz) => allDay ? DateTime(startDate!.year, startDate!.month, startDate!.day) : _dayOf(startIn(viewerTz));

  /// Sự kiện có rơi vào ngày [day] (ngày trên lịch của người xem) không.
  /// Sự kiện có giờ tính theo [tz] của người xem: kết thúc đúng 00:00 không tính sang ngày kế.
  bool occursOn(DateTime day, {required String tz}) {
    final (first, last) = daySpan(tz);
    final d = _dayOf(day);
    return !d.isBefore(first) && !d.isAfter(last);
  }

  /// Ngày đầu và ngày cuối (bao gồm) mà sự kiện chiếm trên lịch của người xem [tz]. Cả ngày: ngày thuần, không phụ thuộc múi giờ.
  (DateTime, DateTime) daySpan(String tz) {
    if (allDay) return (DateTime(startDate!.year, startDate!.month, startDate!.day), DateTime(endDate!.year, endDate!.month, endDate!.day));
    final lastInstant = endUtc!.isAfter(startUtc!) ? endUtc!.subtract(const Duration(seconds: 1)) : startUtc!;
    return (_dayOf(wallTime(startUtc!, tz)), _dayOf(wallTime(lastInstant, tz)));
  }
}

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Dữ liệu đã tải về máy: sự kiện trong khoảng [from, to] (ngoài khoảng đó cần mạng, giống prototype ±2 tháng).
class CalendarData {
  const CalendarData({required this.events, required this.from, required this.to});
  final List<CalendarEvent> events;
  final DateTime from, to;

  CalendarEvent? eventById(String id) {
    for (final e in events) {
      if (e.id == id) return e;
    }
    return null;
  }

  CalendarData copyWith({List<CalendarEvent>? events}) => CalendarData(events: events ?? this.events, from: from, to: to);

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

/// Chỉ mục sự kiện theo ngày (múi giờ người xem) dựng một lần cho cả khoảng đã tải: tra một ngày là O(1) thay vì quét mọi sự kiện
/// và đổi múi giờ lại. Sự kiện dài chỉ được ghi trong khoảng [CalendarData.from, CalendarData.to]. Mỗi ngày: cả ngày trước, rồi theo giờ bắt đầu.
class EventIndex {
  EventIndex._(this._byDay);

  final Map<int, List<CalendarEvent>> _byDay;

  static int _key(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  factory EventIndex.build(CalendarData data, String tz, {int maxOccurrencesPerEvent = 1000}) {
    final by = <int, List<CalendarEvent>>{};
    final lo = _key(data.from), hi = _key(data.to);
    for (final e in data.events) {
      final (first, last) = e.daySpan(tz);
      for (var k = _key(first) < lo ? lo : _key(first); k <= hi && k <= _key(last); k++) {
        (by[k] ??= []).add(e);
      }
    }
    for (final l in by.values) {
      l.sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.allDay ? a.startDate!.compareTo(b.startDate!) : a.startUtc!.compareTo(b.startUtc!);
      });
    }
    return EventIndex._(by);
  }

  /// Sự kiện của ngày [day] (đã sắp xếp); rỗng nếu không có hoặc ngoài khoảng đã tải.
  List<CalendarEvent> on(DateTime day) => _byDay[_key(day)] ?? const [];
}

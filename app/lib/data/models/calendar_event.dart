import '../../core/utils/rrule.dart';
import '../../core/utils/zoned_time.dart';

/// Sự kiện lịch, hai dạng:
/// - Cả ngày ([CalendarEvent.allDay]): ngày thuần, không có giờ và không có múi giờ. [startDate] và
///   [endDate] đều là ngày **bao gồm** (sự kiện 1 ngày có startDate == endDate), lưu dạng `DateTime.utc(y, m, d)`
///   chỉ để mang năm/tháng/ngày. Mọi người xem thấy cùng một ngày dù ở múi giờ nào.
/// - Có giờ ([CalendarEvent.timed]): thời điểm UTC [startUtc] đến [endUtc] (loại trừ) kèm tên múi giờ IANA [tz]
///   của sự kiện; giờ hiển thị đổi theo múi giờ người xem.
class CalendarEvent {
  const CalendarEvent._({required this.id, required this.title, required this.colorIndex, required this.noteId, this.revision = 0, this.startDate, this.endDate, this.startUtc, this.endUtc, this.tz, this.rrule, this.exdates = const [], this.isOccurrence = false, this.location = '', this.attendees = const [], this.reminders = const []});

  factory CalendarEvent.allDay({required String id, required String title, required DateTime startDate, DateTime? endDate, int colorIndex = 0, String noteId = '', int revision = 0, String? rrule, List<DateTime> exdates = const [], String location = '', List<String> attendees = const [], List<int> reminders = const []}) {
    DateTime plain(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final s = plain(startDate), e = plain(endDate ?? startDate);
    assert(!e.isBefore(s), 'endDate (bao gồm) không được trước startDate');
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, revision: revision, startDate: s, endDate: e.isBefore(s) ? s : e, rrule: rrule, exdates: exdates, location: location, attendees: attendees, reminders: reminders);
  }

  factory CalendarEvent.timed({required String id, required String title, required DateTime startUtc, required DateTime endUtc, required String tz, int colorIndex = 0, String noteId = '', int revision = 0, String? rrule, List<DateTime> exdates = const [], String location = '', List<String> attendees = const [], List<int> reminders = const []}) {
    final s = startUtc.toUtc(), e = endUtc.toUtc();
    assert(!e.isBefore(s), 'endUtc không được trước startUtc');
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, revision: revision, startUtc: s, endUtc: e.isBefore(s) ? s : e, tz: tz, rrule: rrule, exdates: exdates, location: location, attendees: attendees, reminders: reminders);
  }

  final String id, title, noteId;
  final int colorIndex;

  /// Số phiên bản do máy chủ/kho cục bộ cấp (tăng mỗi lần ghi). Sửa/xóa kèm revision đã thấy; revision cũ là xung đột
  /// ([CalendarException.conflict]) chứ không ghi đè im lặng, như `NoteDocument.revision`. 0 = chưa từng được lưu.
  final int revision;
  final DateTime? startDate, endDate, startUtc, endUtc;
  final String? tz;

  /// Luật lặp RFC 5545 (`FREQ=WEEKLY;BYDAY=MO`); null = không lặp. Lặp theo giờ tường của [tz] (sự kiện có giờ) hoặc theo ngày (cả ngày).
  final String? rrule;

  /// Các lần bị loại khỏi chuỗi: có giờ = thời điểm UTC bắt đầu của lần đó; cả ngày = ngày thuần UTC.
  final List<DateTime> exdates;

  /// Địa điểm hoặc liên kết họp (rỗng = không có) và mã các thành viên được mời.
  final String location;
  final List<String> attendees;

  /// Nhắc trước N phút (mỗi phần tử một lời nhắc; rỗng = không nhắc).
  final List<int> reminders;

  /// true nếu đây là MỘT LẦN xảy ra do [EventIndex]/[CalendarData.on] trải ra từ sự kiện lặp (cùng [id] với sự kiện gốc, thời gian đã dịch).
  /// Sự kiện lấy từ kho (`eventById`) luôn là bản gốc (false).
  final bool isOccurrence;

  bool get isRecurring => (rrule ?? '').trim().isNotEmpty;

  CalendarEvent _occurrence(DateTime start) {
    if (allDay) {
      final s = DateTime.utc(start.year, start.month, start.day);
      final days = endDate!.difference(startDate!).inDays;
      return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, revision: revision, startDate: s, endDate: DateTime.utc(s.year, s.month, s.day + days), rrule: rrule, exdates: exdates, isOccurrence: true, location: location, attendees: attendees, reminders: reminders);
    }
    return CalendarEvent._(id: id, title: title, colorIndex: colorIndex, noteId: noteId, revision: revision, startUtc: start, endUtc: start.add(endUtc!.difference(startUtc!)), tz: tz, rrule: rrule, exdates: exdates, isOccurrence: true, location: location, attendees: attendees, reminders: reminders);
  }

  /// Các lần xảy ra chạm vào các ngày [fromDay]..[toDay] (bao gồm, lịch của người xem [viewerTz]); lần bắt đầu trước [fromDay] nhưng còn kéo dài vào
  /// khoảng cũng được lấy. Sự kiện không lặp (hoặc luật hỏng: không sập, chỉ coi như không lặp) trả về chính nó. Tối đa [limit] lần.
  List<CalendarEvent> occurrencesBetween(DateTime fromDay, DateTime toDay, {required String viewerTz, int limit = 1000}) {
    if (!isRecurring) return [this];
    final RRule rule;
    try {
      rule = RRule.parse(rrule!);
    } on FormatException {
      return [this];
    }
    if (allDay) {
      final span = endDate!.difference(startDate!).inDays;
      final from = DateTime.utc(fromDay.year, fromDay.month, fromDay.day - span);
      final to = DateTime.utc(toDay.year, toDay.month, toDay.day);
      return [for (final d in expandDates(rule, startDate: startDate!, fromDay: from, toDay: to, exdates: exdates, limit: limit)) _occurrence(d)];
    }
    final dur = endUtc!.difference(startUtc!);
    final from = utcFromWall(DateTime(fromDay.year, fromDay.month, fromDay.day), viewerTz).subtract(dur);
    final to = utcFromWall(DateTime(toDay.year, toDay.month, toDay.day + 1), viewerTz);
    return [for (final u in expandTimed(rule, startUtc: startUtc!, tz: tz!, fromUtc: from, toUtc: to, exdates: exdates, limit: limit)) _occurrence(u)];
  }

  /// Bản xem của MỘT lần xảy ra bắt đầu tại [start] (UTC; cả ngày: ngày thuần): thời gian đã dời, `isOccurrence` = true.
  CalendarEvent asOccurrence(DateTime start) => _occurrence(start);

  bool get allDay => startDate != null;

  /// Bản sao đổi tên, màu, ghi chú gắn hoặc revision (giữ nguyên dạng cả ngày/có giờ và thời gian).
  CalendarEvent copyWith({String? title, int? colorIndex, String? noteId, int? revision, String? location, List<String>? attendees, List<int>? reminders}) => allDay
      ? CalendarEvent.allDay(id: id, title: title ?? this.title, startDate: startDate!, endDate: endDate, colorIndex: colorIndex ?? this.colorIndex, noteId: noteId ?? this.noteId, revision: revision ?? this.revision, rrule: rrule, exdates: exdates, location: location ?? this.location, attendees: attendees ?? this.attendees, reminders: reminders ?? this.reminders)
      : CalendarEvent.timed(id: id, title: title ?? this.title, startUtc: startUtc!, endUtc: endUtc!, tz: tz!, colorIndex: colorIndex ?? this.colorIndex, noteId: noteId ?? this.noteId, revision: revision ?? this.revision, rrule: rrule, exdates: exdates, location: location ?? this.location, attendees: attendees ?? this.attendees, reminders: reminders ?? this.reminders);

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

/// Sự kiện đang nạp: khoảng nền [from, to] quanh hôm nay, cộng các khoảng đang xem ([more], Q299).
class CalendarData {
  const CalendarData({required this.events, required this.from, required this.to, this.more = const [], this.local = false});
  final List<CalendarEvent> events;
  final DateTime from, to;

  /// Khoảng nạp thêm ngoài khoảng nền (ngày đầu, ngày cuối, bao gồm), không chồng nhau và không chồng khoảng nền.
  final List<(DateTime, DateTime)> more;

  /// Đọc từ DB trong máy: ngày chưa nạp chỉ là đang đọc, không phải "cần mạng".
  final bool local;

  List<(DateTime, DateTime)> get ranges => [(from, to), ...more];

  CalendarEvent? eventById(String id) {
    for (final e in events) {
      if (e.id == id) return e;
    }
    return null;
  }

  CalendarData copyWith({List<CalendarEvent>? events, List<(DateTime, DateTime)>? more, bool? local}) => CalendarData(events: events ?? this.events, from: from, to: to, more: more ?? this.more, local: local ?? this.local);

  bool loaded(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return ranges.any((r) => !d.isBefore(r.$1) && !d.isAfter(r.$2));
  }

  /// MỌI ngày trong [first]..[last] đều đã nạp (hai đầu đã nạp chưa đủ: giữa khoảng nền và khoảng đang xem có thể còn hở).
  bool covers(DateTime first, DateTime last) {
    var d = _dayOf(first);
    final end = _dayOf(last);
    while (!d.isAfter(end)) {
      final hit = ranges.where((r) => !d.isBefore(r.$1) && !d.isAfter(r.$2)).firstOrNull;
      if (hit == null) return false;
      d = DateTime(hit.$2.year, hit.$2.month, hit.$2.day + 1);
    }
    return true;
  }

  /// Sự kiện của ngày [day] theo múi giờ người xem [tz]: cả ngày trước, rồi theo giờ bắt đầu.
  List<CalendarEvent> on(DateTime day, {required String tz}) {
    final list = [for (final e in events) ...e.occurrencesBetween(day, day, viewerTz: tz)].where((e) => e.occursOn(day, tz: tz)).toList()
      ..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.allDay ? a.startDate!.compareTo(b.startDate!) : a.startUtc!.compareTo(b.startUtc!);
      });
    return list;
  }
}

/// Chỉ mục sự kiện theo ngày (múi giờ người xem) dựng một lần cho cả khoảng đã tải: tra một ngày là O(1) thay vì quét mọi sự kiện
/// và đổi múi giờ lại. Sự kiện lặp được trải ra từng lần xảy ra trong khoảng đã tải (tối đa [maxOccurrencesPerEvent] lần mỗi sự kiện). Sự kiện dài chỉ được ghi trong khoảng [CalendarData.from, CalendarData.to]. Mỗi ngày: cả ngày trước, rồi theo giờ bắt đầu.
class EventIndex {
  EventIndex._(this._byDay);

  final Map<int, List<CalendarEvent>> _byDay;

  static int _key(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  factory EventIndex.build(CalendarData data, String tz, {int maxOccurrencesPerEvent = 1000}) {
    final by = <int, List<CalendarEvent>>{};
    for (final (from, to) in data.ranges) {
      final lo = _key(from), hi = _key(to);
      for (final base in data.events) {
        for (final e in base.occurrencesBetween(from, to, viewerTz: tz, limit: maxOccurrencesPerEvent)) {
          final (first, last) = e.daySpan(tz);
          for (var k = _key(first) < lo ? lo : _key(first); k <= hi && k <= _key(last); k++) {
            (by[k] ??= []).add(e);
          }
        }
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

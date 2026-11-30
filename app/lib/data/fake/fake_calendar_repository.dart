import 'dart:async';

import '../../core/utils/zoned_time.dart';
import '../models/calendar_event.dart';
import '../repositories/calendar_repository.dart';

enum FakeCalendarScenario { normal, empty, loading, error, noAccess }

/// Dữ liệu mẫu lấy theo prototype (sinh tương đối quanh "hôm nay"), chỉ dùng cho debug và test.
class FakeCalendarRepository implements CalendarRepository {
  FakeCalendarRepository([this.scenario = FakeCalendarScenario.normal, this.failSave = false]);
  final FakeCalendarScenario scenario;

  /// Giả lập lỗi khi lưu (để thử hoàn lại).
  bool failSave;
  final _created = <CalendarEvent>[];
  int _seq = 0;

  @override
  Future<CalendarData> load(DateTime around) async {
    if (scenario == FakeCalendarScenario.loading) return Completer<CalendarData>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (scenario == FakeCalendarScenario.error) throw const CalendarException('Chưa tải được lịch. Thử lại khi có mạng.');
    if (scenario == FakeCalendarScenario.noAccess) throw const CalendarException('Bạn chưa có quyền xem lịch của không gian này', noAccess: true);
    final today = DateTime(around.year, around.month, around.day);
    final from = DateTime(today.year, today.month - 2, 1), to = DateTime(today.year, today.month + 3, 0);
    if (scenario == FakeCalendarScenario.empty) return CalendarData(events: List.of(_created), from: from, to: to);
    const zone = 'Asia/Ho_Chi_Minh';
    DateTime at(int dayOffset, int h, [int m = 0]) => utcFromWall(DateTime(today.year, today.month, today.day + dayOffset, h, m), zone);
    CalendarEvent ev(String id, String title, int day, int h, int mins, int color, {bool allDay = false, int days = 1}) => allDay
        ? CalendarEvent.allDay(id: id, title: title, startDate: DateTime(today.year, today.month, today.day + day), endDate: DateTime(today.year, today.month, today.day + day + days - 1), colorIndex: color)
        : CalendarEvent.timed(id: id, title: title, startUtc: at(day, h), endUtc: at(day, h).add(Duration(minutes: mins)), tz: zone, colorIndex: color);
    return CalendarData(from: from, to: to, events: [
      ..._created,
      ev('e1', 'Họp kế hoạch quý 4', 0, 9, 90, 0),
      ev('e2', 'Khách hàng Nhật: demo', 0, 14, 60, 2),
      ev('e3', 'Báo cáo tuần', 0, 16, 30, 4),
      ev('e4', 'Retro sprint 12', 1, 10, 60, 1),
      ev('e5', 'Sinh nhật Linh', 2, 0, 0, 3, allDay: true),
      ev('e6', 'Họp nhóm thiết kế', 3, 9, 60, 0),
      ev('e7', 'Ăn trưa với đối tác', 3, 12, 90, 5),
      ev('e8', 'Hội thảo sản phẩm', 5, 0, 0, 6, allDay: true, days: 2),
      ev('e9', '1-1 với Hà', -1, 11, 30, 2),
      ev('e10', 'Nộp báo giá', -3, 17, 30, 4),
      ev('e11', 'Họp hằng tuần', 7, 9, 60, 0),
      ev('e12', 'Tiệc cuối năm', 40, 18, 180, 3),
    ]);
  }

  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    final saved = draft.allDay
        ? CalendarEvent.allDay(id: 'new${++_seq}', title: draft.title, startDate: draft.startDate!, endDate: draft.endDate, colorIndex: draft.colorIndex, noteId: draft.noteId)
        : CalendarEvent.timed(id: 'new${++_seq}', title: draft.title, startUtc: draft.startUtc!, endUtc: draft.endUtc!, tz: draft.tz!, colorIndex: draft.colorIndex, noteId: draft.noteId);
    _created.add(saved);
    return saved;
  }
}

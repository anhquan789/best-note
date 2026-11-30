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
  final _overrides = <String, CalendarEvent>{};
  final _deleted = <String>{};
  final _seededIds = <String>{};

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
    final seeded = <CalendarEvent>[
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
    ];
    _seededIds.addAll(seeded.map((e) => e.id));
    // Áp dụng sửa/xóa của phiên này lên dữ liệu mẫu, rồi thêm sự kiện đã tạo.
    return CalendarData(from: from, to: to, events: [..._created, for (final e in seeded) if (!_deleted.contains(e.id)) _overrides[e.id] ?? e]);
  }

  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    // Upsert theo id (idempotent): gọi lại cùng id thì thay bản cũ, không thêm bản thứ hai.
    final saved = draft;
    // Khôi phục một sự kiện mẫu đã xóa: ghi đè lại chính nó (không thêm bản thứ hai bên cạnh bản mẫu).
    if (_seededIds.contains(draft.id)) {
      _deleted.remove(draft.id);
      _overrides[draft.id] = saved;
      return saved;
    }
    _created
      ..removeWhere((e) => e.id == draft.id)
      ..add(saved);
    _deleted.remove(draft.id);
    return saved;
  }

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    final i = _created.indexWhere((e) => e.id == event.id);
    if (i >= 0) {
      _created[i] = event;
    } else {
      _overrides[event.id] = event;
    }
    _deleted.remove(event.id);
    return event;
  }

  @override
  Future<void> deleteEvent(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.');
    _created.removeWhere((e) => e.id == id);
    _overrides.remove(id);
    _deleted.add(id);
  }
}

import 'dart:async';

import '../../core/utils/zoned_time.dart';
import '../calendar/recurrence_edit.dart';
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
  final _seededById = <String, CalendarEvent>{};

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
        ? CalendarEvent.allDay(id: id, title: title, startDate: DateTime(today.year, today.month, today.day + day), endDate: DateTime(today.year, today.month, today.day + day + days - 1), colorIndex: color, revision: 1)
        : CalendarEvent.timed(id: id, title: title, startUtc: at(day, h), endUtc: at(day, h).add(Duration(minutes: mins)), tz: zone, colorIndex: color, revision: 1);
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
    for (final e in seeded) {
      _seededById[e.id] = e;
    }
    // Áp dụng sửa/xóa của phiên này lên dữ liệu mẫu, rồi thêm sự kiện đã tạo.
    return CalendarData(from: from, to: to, events: [..._created, for (final e in seeded) if (!_deleted.contains(e.id)) _overrides[e.id] ?? e]);
  }

  CalendarEvent? _current(String id) {
    if (_deleted.contains(id)) return null;
    for (final e in _created) {
      if (e.id == id) return e;
    }
    return _overrides[id] ?? _seededById[id];
  }

  void _put(CalendarEvent e) {
    if (_seededById.containsKey(e.id)) {
      _deleted.remove(e.id);
      _overrides[e.id] = e;
    } else {
      _created
        ..removeWhere((x) => x.id == e.id)
        ..add(e);
    }
  }

  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    // Idempotent thật sự: id đã có thì không ghi đè, trả về bản đang lưu.
    final cur = _current(draft.id);
    if (cur != null) return cur;
    final saved = draft.copyWith(revision: draft.revision + 1);
    _put(saved);
    return saved;
  }

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    final cur = _current(event.id);
    if (cur == null) throw const CalendarException('Không tìm thấy sự kiện (có thể đã bị xóa ở nơi khác).');
    if (cur.revision != event.revision) throw CalendarException.conflict(cur);
    final saved = event.copyWith(revision: cur.revision + 1);
    _put(saved);
    return saved;
  }

  @override
  Future<void> deleteEvent(String id, {required int revision}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.');
    final cur = _current(id);
    if (cur == null) return;
    if (cur.revision != revision) throw CalendarException.conflict(cur);
    _remove(id);
  }

  void _remove(String id) {
    _created.removeWhere((e) => e.id == id);
    _overrides.remove(id);
    if (_seededById.containsKey(id)) _deleted.add(id);
  }

  /// Mô phỏng người khác vừa sửa sự kiện [id] (đổi tên, tăng revision) để thử xung đột.
  void simulateRemoteEdit(String id, {required String title}) {
    final cur = _current(id);
    if (cur != null) _put(cur.copyWith(title: title, revision: cur.revision + 1));
  }

  @override
  // TODO: bản giả (debug) chưa dọn/chuyển liên kết sự kiện ⇄ ghi chú theo `change.linkOps` như bản Drift; release dùng Drift nên chưa ảnh hưởng.
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failSave) throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    final sid = change.seriesId;
    final cur = sid == null ? null : _current(sid);
    final touchesSeries = sid != null && (change.upserts.any((e) => e.id == sid) || change.deletes.contains(sid));
    // Kiểm tra TRƯỚC khi ghi để lệnh nguyên tử: lỗi thì không ghi gì.
    if (touchesSeries) {
      if (cur == null) {
        if (change.upserts.any((e) => e.id == sid)) throw const CalendarException('Không tìm thấy sự kiện (có thể đã bị xóa ở nơi khác).');
      } else if (cur.revision != change.seriesBaseRevision) {
        throw CalendarException.conflict(cur);
      }
    }
    final saved = <CalendarEvent>[];
    for (final e in change.upserts) {
      if (e.id == sid) {
        final s = e.copyWith(revision: cur!.revision + 1);
        _put(s);
        saved.add(s);
      } else {
        final existing = _current(e.id);
        if (existing != null) {
          saved.add(existing);
        } else {
          final s = e.copyWith(revision: e.revision + 1);
          _put(s);
          saved.add(s);
        }
      }
    }
    change.deletes.forEach(_remove);
    return saved;
  }
}

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/calendar_event.dart';
import '../app_database.dart';
import '../calendar_window.dart';

class EventsDao {
  EventsDao(this._db);
  final AppDatabase _db;

  Expression<bool> _ws($EventRowsTable t) => t.workspaceId.equals(_db.workspaceId);

  /// Thêm cả lô sự kiện mới (mã chưa có) trong một lượt ghi.
  Future<void> insertAll(List<CalendarEvent> events) => _db.batch((b) => b.insertAll(_db.eventRows, [for (final e in events) _insertRow(e)]));

  EventRowsCompanion _insertRow(CalendarEvent e) => EventRowsCompanion.insert(
          workspaceId: _db.workspaceId,
          id: e.id,
          title: e.title,
          colorIndex: Value(e.colorIndex),
          noteId: Value(e.noteId),
          revision: Value(e.revision),
          allDay: e.allDay,
          startDate: Value(e.startDate),
          endDate: Value(e.endDate),
          startUtc: Value(e.startUtc),
          endUtc: Value(e.endUtc),
          tz: Value(e.tz),
          rrule: Value(e.rrule),
          exdates: Value(_encodeExdates(e.exdates)),
          location: Value(e.location),
          attendees: Value(_encodeAttendees(e.attendees)),
          reminders: Value(_encodeReminders(e.reminders)),
        );

  /// Thêm hoặc ghi đè theo id (idempotent). Ghi rõ mọi cột của dạng còn lại là NULL để không sót dữ liệu cũ khi đổi dạng.
  /// `exdates` lưu dạng chuỗi ISO 8601 UTC ngăn cách bằng dấu phẩy (rỗng/NULL = không có).
  Future<void> upsert(CalendarEvent e) async {
    final foreign = await (_db.select(_db.eventRows)..where((r) => r.id.equals(e.id) & r.workspaceId.equals(_db.workspaceId).not())).getSingleOrNull();
    if (foreign != null) throw WorkspaceIdCollision('event', e.id);
    await _db.into(_db.eventRows).insert(
        _insertRow(e),
        onConflict: DoUpdate((_) => EventRowsCompanion(
              title: Value(e.title),
              colorIndex: Value(e.colorIndex),
              noteId: Value(e.noteId),
              revision: Value(e.revision),
              allDay: Value(e.allDay),
              startDate: Value(e.startDate),
              endDate: Value(e.endDate),
              startUtc: Value(e.startUtc),
              endUtc: Value(e.endUtc),
              tz: Value(e.tz),
              rrule: Value(e.rrule),
              exdates: Value(_encodeExdates(e.exdates)),
              location: Value(e.location),
              attendees: Value(_encodeAttendees(e.attendees)),
              reminders: Value(_encodeReminders(e.reminders)),
            )),
      );
  }

  Future<CalendarEvent?> byId(String id) async {
    final r = await (_db.select(_db.eventRows)..where((t) => t.id.equals(id) & _ws(t))).getSingleOrNull();
    return r == null ? null : _toModel(r);
  }

  Future<CalendarEvent?> ofNote(String noteId) async {
    final r = await (_db.select(_db.eventRows)..where((t) => t.noteId.equals(noteId) & _ws(t))..orderBy(_order)..limit(1)).getSingleOrNull();
    return r == null ? null : _toModel(r);
  }

  Future<int> delete(String id) => (_db.delete(_db.eventRows)..where((t) => t.id.equals(id) & _ws(t))).go();

  Future<List<CalendarEvent>> all() async => _models(await (_db.select(_db.eventRows)..where(_ws)..orderBy(_order)).get());

  /// Có giờ: giao với [fromUtc, toUtc) (sự kiện độ dài 0 tính tại thời điểm của nó); cả ngày: giao với ngày [fromDay, toDay].
  Future<List<CalendarEvent>> inWindow(CalendarWindow w) async {
    final q = _db.select(_db.eventRows)
      ..where((t) {
        final timed = t.allDay.equals(false) & t.startUtc.isSmallerThanValue(w.toUtc) & (t.endUtc.isBiggerThanValue(w.fromUtc) | (t.endUtc.equalsExp(t.startUtc) & t.startUtc.isBiggerOrEqualValue(w.fromUtc)));
        final days = t.allDay.equals(true) & t.startDate.isSmallerOrEqualValue(w.toDay) & t.endDate.isBiggerOrEqualValue(w.fromDay);
        return _ws(t) & (timed | days);
      })
      ..orderBy(_order);
    return _models(await q.get());
  }

  /// Cho lịch: như [inWindow] cộng các chuỗi lặp bắt đầu trước hết cửa sổ (lần lặp của chúng có thể rơi vào cửa sổ dù lần đầu thì không).
  /// Không đọc `UNTIL`/`COUNT` ở đây: chuỗi đã kết thúc vẫn được trả về, bộ trải (`EventIndex`) sẽ cho ra 0 lần.
  Future<List<CalendarEvent>> forCalendar(CalendarWindow w) async {
    final q = _db.select(_db.eventRows)
      ..where((t) {
        final timed = t.allDay.equals(false) & t.startUtc.isSmallerThanValue(w.toUtc) & (t.endUtc.isBiggerThanValue(w.fromUtc) | (t.endUtc.equalsExp(t.startUtc) & t.startUtc.isBiggerOrEqualValue(w.fromUtc)));
        final days = t.allDay.equals(true) & t.startDate.isSmallerOrEqualValue(w.toDay) & t.endDate.isBiggerOrEqualValue(w.fromDay);
        final recurring = t.rrule.isNotNull() & t.rrule.equals('').not() & ((t.allDay.equals(false) & t.startUtc.isSmallerThanValue(w.toUtc)) | (t.allDay.equals(true) & t.startDate.isSmallerOrEqualValue(w.toDay)));
        return _ws(t) & (timed | days | recurring);
      })
      ..orderBy(_order);
    return _models(await q.get());
  }

  /// Người tham gia lưu dạng JSON mảng chuỗi (mã có thể chứa dấu phẩy); NULL = không có.
  static String? _encodeAttendees(List<String> l) => l.isEmpty ? null : jsonEncode(l);
  static List<String> _decodeAttendees(String? s) => [for (final x in _jsonList(s)) if (x is String) x];

  /// Lời nhắc lưu dạng JSON mảng số nguyên (phút); NULL = không nhắc.
  static String? _encodeReminders(List<int> l) => l.isEmpty ? null : jsonEncode(l);
  static List<int> _decodeReminders(String? s) => [for (final x in _jsonList(s)) if (x is num) x.toInt()];

  /// Cột JSON hỏng hay sai kiểu thì coi như trống: một dòng lạ không được làm đổ cả danh sách (Q328).
  static List<Object?> _jsonList(String? s) {
    if (s == null || s.isEmpty) return const [];
    try {
      final v = jsonDecode(s);
      return v is List ? v : const [];
    } on FormatException {
      return const [];
    }
  }

  static String? _encodeExdates(List<DateTime> l) => l.isEmpty ? null : l.map((d) => d.toUtc().toIso8601String()).join(',');
  static List<DateTime> _decodeExdates(String? s) => [for (final p in (s ?? '').split(',')) if (DateTime.tryParse(p) case final d?) d.toUtc()];

  List<OrderClauseGenerator<$EventRowsTable>> get _order => [(t) => OrderingTerm.asc(coalesce([t.startUtc, t.startDate])), (t) => OrderingTerm.asc(t.id)];

  /// Bỏ dòng thiếu thời gian (không vẽ được vào đâu); dòng vẫn nằm trong máy, không bị ghi đè.
  List<CalendarEvent> _models(List<EventRow> rows) => [for (final r in rows) ?_toModel(r)];

  CalendarEvent? _toModel(EventRow r) => (r.allDay ? r.startDate == null || r.endDate == null : r.startUtc == null || r.endUtc == null)
      ? null
      : r.allDay
      ? CalendarEvent.allDay(id: r.id, title: r.title, startDate: r.startDate!.toUtc(), endDate: r.endDate!.toUtc(), colorIndex: r.colorIndex, noteId: r.noteId, revision: r.revision, rrule: r.rrule, exdates: _decodeExdates(r.exdates), location: r.location, attendees: _decodeAttendees(r.attendees), reminders: _decodeReminders(r.reminders))
      : CalendarEvent.timed(id: r.id, title: r.title, startUtc: r.startUtc!.toUtc(), endUtc: r.endUtc!.toUtc(), tz: r.tz ?? 'UTC', colorIndex: r.colorIndex, noteId: r.noteId, revision: r.revision, rrule: r.rrule, exdates: _decodeExdates(r.exdates), location: r.location, attendees: _decodeAttendees(r.attendees), reminders: _decodeReminders(r.reminders));
}

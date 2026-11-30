import 'package:drift/drift.dart';

import '../../models/calendar_event.dart';
import '../app_database.dart';
import '../calendar_window.dart';

class EventsDao {
  EventsDao(this._db);
  final AppDatabase _db;

  /// Thêm hoặc ghi đè theo id (idempotent). Ghi rõ mọi cột của dạng còn lại là NULL để không sót dữ liệu cũ khi đổi dạng.
  /// `rrule`/`exdates` (v2) chưa có trong mô hình nên giữ nguyên giá trị đang lưu.
  Future<void> upsert(CalendarEvent e) => _db.into(_db.eventRows).insert(
        EventRowsCompanion.insert(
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
        ),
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
            )),
      );

  Future<CalendarEvent?> byId(String id) async {
    final r = await (_db.select(_db.eventRows)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _toModel(r);
  }

  Future<int> delete(String id) => (_db.delete(_db.eventRows)..where((t) => t.id.equals(id))).go();

  Future<List<CalendarEvent>> all() async => [for (final r in await (_db.select(_db.eventRows)..orderBy(_order)).get()) _toModel(r)];

  /// Có giờ: giao với [fromUtc, toUtc) (sự kiện độ dài 0 tính tại thời điểm của nó); cả ngày: giao với ngày [fromDay, toDay].
  Future<List<CalendarEvent>> inWindow(CalendarWindow w) async {
    final q = _db.select(_db.eventRows)
      ..where((t) {
        final timed = t.allDay.equals(false) & t.startUtc.isSmallerThanValue(w.toUtc) & (t.endUtc.isBiggerThanValue(w.fromUtc) | (t.endUtc.equalsExp(t.startUtc) & t.startUtc.isBiggerOrEqualValue(w.fromUtc)));
        final days = t.allDay.equals(true) & t.startDate.isSmallerOrEqualValue(w.toDay) & t.endDate.isBiggerOrEqualValue(w.fromDay);
        return timed | days;
      })
      ..orderBy(_order);
    return [for (final r in await q.get()) _toModel(r)];
  }

  List<OrderClauseGenerator<$EventRowsTable>> get _order => [(t) => OrderingTerm.asc(coalesce([t.startUtc, t.startDate])), (t) => OrderingTerm.asc(t.id)];

  CalendarEvent _toModel(EventRow r) => r.allDay
      ? CalendarEvent.allDay(id: r.id, title: r.title, startDate: r.startDate!.toUtc(), endDate: r.endDate!.toUtc(), colorIndex: r.colorIndex, noteId: r.noteId, revision: r.revision)
      : CalendarEvent.timed(id: r.id, title: r.title, startUtc: r.startUtc!.toUtc(), endUtc: r.endUtc!.toUtc(), tz: r.tz!, colorIndex: r.colorIndex, noteId: r.noteId, revision: r.revision);
}

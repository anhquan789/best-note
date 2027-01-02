import 'dart:convert';

import '../db/app_database.dart';
import '../errors/err_code.dart';
import 'event_note_cleanup.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
import '../db/calendar_window.dart';
import '../calendar/recurrence_edit.dart';
import '../models/calendar_event.dart';
import '../repositories/calendar_repository.dart';

/// Lịch lưu trong Drift. Cửa sổ tải quanh [around] giống bản giả: từ đầu tháng -2 đến cuối tháng +2, tính theo múi giờ người xem [timeZone].
class DriftCalendarRepository implements CalendarRepository, CalendarRangeSource, BulkEventImport {
  DriftCalendarRepository(this.db, {required this.timeZone, this.outbox});
  final AppDatabase db;
  final String Function() timeZone;
  final OutboxRecorder? outbox;
  late final EventNoteCleanup _links = EventNoteCleanup(db, outbox);

  @override
  Future<CalendarData> load(DateTime around) async {
    final from = DateTime(around.year, around.month - 2, 1), to = DateTime(around.year, around.month + 3, 0);
    final events = await db.events.forCalendar(CalendarWindow.days(from, to, timeZone()));
    return CalendarData(events: events, from: from, to: to, local: true);
  }

  @override
  Future<List<CalendarEvent>> range(DateTime from, DateTime to) => db.events.forCalendar(CalendarWindow.days(from, to, timeZone()));

  @override
  Future<List<CalendarEvent>> byIds(Set<String> ids) async => [for (final id in ids) ?await db.events.byId(id)];

  @override
  Future<List<CalendarEvent>> allEvents() => db.events.all();

  @override
  Future<CalendarEvent?> ofNote(String noteId) => db.events.ofNote(noteId);

  /// Idempotent thật sự: id đã có thì KHÔNG ghi đè, trả về bản đang lưu (lệnh tạo phát lại không làm mất thay đổi về sau).
  @override
  Future<void> createImportedEvents(List<CalendarEvent> events) => db.transaction(() async {
        final saved = [for (final e in events) e.copyWith(revision: e.revision + 1)];
        await db.events.insertAll(saved);
        await outbox?.recordCreates('event', [for (final e in saved) (id: e.id, payload: eventSyncPayload(e), baseRevision: e.revision - 1)]);
      });

  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) => db.transaction(() async {
        final cur = await db.events.byId(draft.id);
        if (cur != null) return cur;
        return _insert(draft);
      });

  /// Thêm sự kiện chưa có ở máy. `draft.revision > 0` là tạo LẠI một bản đã lưu (hoàn tác xóa, Q391): lệnh xóa chưa rời máy thì bỏ nó là xong;
  /// đã rời máy thì xếp lệnh tạo mang dấu `restore` (cổng đẩy gỡ tài liệu đã xóa rồi tạo mới). Revision phải LỚN HƠN mọi bản cũ (bản đã lưu, rồi lệnh xóa):
  /// máy khác còn giữ bản cũ trùng số thì tưởng là không đổi. Rules nhận bản tạo có revision == số lần tăng, tối đa [OutboxDao.maxBumps].
  Future<CalendarEvent> _insert(CalendarEvent draft) async {
    final queue = outbox;
    if (queue == null) {
      final saved = draft.copyWith(revision: draft.revision + 1);
      await db.events.upsert(saved);
      return saved;
    }
    if (draft.revision > 0) {
      if (await db.outbox.dropUnsentDelete('event', draft.id)) {
        await db.events.upsert(draft);
        return draft;
      }
      final next = draft.revision + 2, revision = next <= OutboxDao.maxBumps ? next : 1;
      final saved = draft.copyWith(revision: revision);
      await db.events.upsert(saved);
      await queue.record(entity: 'event', entityId: saved.id, kind: OutboxKind.create, payload: {...eventSyncPayload(saved), 'restore': true, OutboxDao.bumpsKey: revision}, baseRevision: 0);
      return saved;
    }
    final saved = draft.copyWith(revision: 1);
    await db.events.upsert(saved);
    await queue.record(entity: 'event', entityId: saved.id, kind: OutboxKind.create, payload: eventSyncPayload(saved), baseRevision: 0);
    return saved;
  }

  /// So sánh-và-đặt trên revision, nguyên tử trong một giao dịch.
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) => db.transaction(() async {
        final cur = await db.events.byId(event.id);
        if (cur == null) throw CalendarException(ErrCode.eventNotFoundElsewhere.msg);
        if (cur.revision != event.revision) throw CalendarException.conflict(cur);
        final saved = event.copyWith(revision: cur.revision + 1);
        await db.events.upsert(saved);
        await outbox?.record(entity: 'event', entityId: saved.id, kind: OutboxKind.update, payload: changedFields(eventSyncPayload(saved), eventSyncPayload(cur)), baseRevision: event.revision, baseDoc: await _baseDoc(saved.id, eventSyncPayload(cur)));
        return saved;
      });

  @override
  Future<void> deleteEvent(String id, {required int revision}) => db.transaction(() async {
        final cur = await db.events.byId(id);
        if (cur == null) return;
        if (cur.revision != revision) throw CalendarException.conflict(cur);
        await db.events.delete(id);
        await outbox?.record(entity: 'event', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: revision);
        await _links.dropForEvent(id);
      });

  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => db.transaction(() async {
        final sid = change.seriesId;
        final cur = sid == null ? null : await db.events.byId(sid);
        final touchesSeries = sid != null && (change.upserts.any((e) => e.id == sid) || change.deletes.contains(sid));
        // Kiểm tra TRƯỚC khi ghi; ném lỗi thì giao dịch không ghi gì.
        if (touchesSeries) {
          if (cur == null) {
            if (change.upserts.any((e) => e.id == sid)) throw CalendarException(ErrCode.eventNotFoundElsewhere.msg);
          } else if (cur.revision != change.seriesBaseRevision) {
            throw CalendarException.conflict(cur);
          }
        }
        final saved = <CalendarEvent>[];
        for (final e in change.upserts) {
          if (e.id == sid) {
            final s = e.copyWith(revision: cur!.revision + 1);
            await db.events.upsert(s);
            await outbox?.record(entity: 'event', entityId: s.id, kind: OutboxKind.update, payload: changedFields(eventSyncPayload(s), eventSyncPayload(cur)), baseRevision: cur.revision, baseDoc: await _baseDoc(s.id, eventSyncPayload(cur)));
            saved.add(s);
            continue;
          }
          final existing = await db.events.byId(e.id);
          if (existing != null) {
            saved.add(existing);
            continue;
          }
          saved.add(await _insert(e));
        }
        for (final id in change.deletes) {
          final old = await db.events.byId(id);
          if (old == null) continue;
          await db.events.delete(id);
          await outbox?.record(entity: 'event', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: old.revision);
          await _links.dropForEvent(id);
        }
        await _links.apply(change.linkOps);
        await _links.restore(change.restoreLinks);
        return saved;
      });

  /// Bản gốc để gộp theo trường khi xung đột: bản ngay trước lần sửa chưa đồng bộ ĐẦU TIÊN (sửa tiếp thì giữ bản gốc đã lưu ở thao tác chờ).
  Future<Map<String, Object?>?> _baseDoc(String id, Map<String, Object?> before) async {
    if (outbox == null) return null;
    final prior = await db.outbox.pendingBaseDoc('event', id);
    return prior == null ? before : jsonDecode(prior) as Map<String, Object?>;
  }
}

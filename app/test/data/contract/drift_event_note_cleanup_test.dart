import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

const vn = 'Asia/Ho_Chi_Minh';
final nov2 = DateTime.utc(2026, 11, 2, 2);
final nov9 = DateTime.utc(2026, 11, 9, 2);
final nov16 = DateTime.utc(2026, 11, 16, 2);
final nov23 = DateTime.utc(2026, 11, 23, 2);

EventNoteLink link(String e, String note, [DateTime? occ]) => EventNoteLink(eventId: e, occurrenceStartUtc: occ, noteId: note);

CalendarEvent weekly() => CalendarEvent.timed(id: 's', title: 'Họp tuần', startUtc: nov2, endUtc: nov2.add(const Duration(hours: 1)), tz: vn, rrule: 'FREQ=WEEKLY', revision: 0);

/// Ghi vào outbox như thật nhưng ném lỗi khi gặp thao tác của `event_note` (để kiểm giao dịch hoàn tác).
class _FailOnLinks extends OutboxRecorder {
  _FailOnLinks(super.db) : super(now: _now, newOpId: _id);
  static DateTime _now() => DateTime.utc(2026, 11, 1);
  static var _n = 0;
  static String _id() => 'op-${_n++}';
  @override
  Future<void> record({required String entity, required String entityId, required kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) {
    if (entity == 'event_note') throw StateError('hỏng giữa chừng');
    return super.record(entity: entity, entityId: entityId, kind: kind, payload: payload, baseRevision: baseRevision);
  }
}

String show(List<EventNoteLink> l) => ([for (final k in l) '${k.eventId}|${k.occurrenceStartUtc == null ? 'series' : k.occurrenceStartUtc!.day}|${k.noteId}']..sort()).join(' ');

Future<List<String>> noteOps(AppDatabase db) async => [for (final r in await db.raw("select entity_id, kind from outbox where entity = 'event_note' order by seq")) '${r['entity_id']}:${r['kind']}'];

void main() {
  late AppDatabase db;
  late DriftCalendarRepository cal;
  var seq = 0;
  setUp(() async {
    db = memoryDb();
    seq = 0;
    cal = DriftCalendarRepository(db, timeZone: () => vn, outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}'));
    await cal.createEvent(weekly());
    await db.eventNotes.upsert(link('s', 'ser'));
    await db.eventNotes.upsert(link('s', 'a', nov9));
    await db.eventNotes.upsert(link('s', 'b', nov16));
    await db.eventNotes.upsert(link('s', 'c', nov23));
    await db.eventNotes.upsert(link('other', 'o'));
  });

  Future<CalendarEvent> saved() async => (await db.events.byId('s'))!;

  group('xóa sự kiện', () {
    test('deleteEvent gỡ mọi liên kết của sự kiện (giữ sự kiện khác), cùng giao dịch, ghi delete vào outbox', () async {
      await cal.deleteEvent('s', revision: (await saved()).revision);
      expect(show(await db.eventNotes.all()), 'other|series|o');
      expect((await noteOps(db)).length, 4, reason: '4 liên kết bị gỡ → 4 thao tác delete');
    });

    test('deleteEvent hỏng giữa chừng: sự kiện và liên kết còn nguyên', () async {
      final bad = DriftCalendarRepository(db, timeZone: () => vn, outbox: _FailOnLinks(db));
      await expectLater(bad.deleteEvent('s', revision: (await saved()).revision), throwsStateError);
      expect(await db.events.byId('s'), isNotNull);
      expect((await db.eventNotes.all()).length, 5);
    });

    test('xóa cả chuỗi qua applyScoped (tất cả) gỡ mọi liên kết của chuỗi', () async {
      final s = await saved();
      await cal.applyScoped(applyScopedDelete(s, nov16, EditScope.all));
      expect(show(await db.eventNotes.all()), 'other|series|o');
    });
  });

  group('xóa theo phạm vi', () {
    test('chỉ lần này: chỉ liên kết của lần đó bị gỡ', () async {
      final s = await saved();
      await cal.applyScoped(applyScopedDelete(s, nov16, EditScope.thisOnly));
      expect(show(await db.eventNotes.all()), 'other|series|o s|23|c s|9|a s|series|ser');
    });

    test('từ lần này trở đi: gỡ liên kết các lần ≥ lần này, giữ lần trước và tờ cả chuỗi', () async {
      final s = await saved();
      await cal.applyScoped(applyScopedDelete(s, nov16, EditScope.thisAndFollowing));
      expect(show(await db.eventNotes.all()), 'other|series|o s|9|a s|series|ser');
    });
  });

  group('sửa theo phạm vi', () {
    CalendarEvent edit(CalendarEvent s, {DateTime? start, bool clearRule = false}) => CalendarEvent.timed(id: s.id, title: s.title, startUtc: start ?? nov16, endUtc: (start ?? nov16).add(const Duration(hours: 1)), tz: vn, rrule: clearRule ? null : s.rrule, revision: s.revision);

    test('chỉ lần này: liên kết của lần đó chuyển thành tờ của sự kiện đơn mới; tờ cả chuỗi và lần khác giữ nguyên', () async {
      final s = await saved();
      final c = applyScopedEdit(s, nov16, edit(s), EditScope.thisOnly, newId: () => 'one');
      await cal.applyScoped(c);
      expect(show(await db.eventNotes.all()), 'one|series|b other|series|o s|23|c s|9|a s|series|ser');
    });

    test('từ đây trở đi: liên kết các lần ≥ lần này sang chuỗi mới (giữ lần), tờ cả chuỗi được sao chép sang chuỗi mới', () async {
      final s = await saved();
      final c = applyScopedEdit(s, nov16, edit(s), EditScope.thisAndFollowing, newId: () => 'fresh');
      await cal.applyScoped(c);
      expect(show(await db.eventNotes.all()), 'fresh|16|b fresh|23|c fresh|series|ser other|series|o s|9|a s|series|ser');
    });

    test('tất cả, đổi thành không lặp: gỡ liên kết theo lần, giữ tờ cả chuỗi', () async {
      final s = await saved();
      await cal.applyScoped(applyScopedEdit(s, nov2, edit(s, start: nov2, clearRule: true), EditScope.all, newId: () => 'x'));
      expect(show(await db.eventNotes.all()), 'other|series|o s|series|ser');
    });

    test('tất cả, đổi giờ +1 giờ: liên kết theo lần dời theo để vẫn khớp lần xảy ra', () async {
      final s = await saved();
      await cal.applyScoped(applyScopedEdit(s, nov2, edit(s, start: nov2.add(const Duration(hours: 1))), EditScope.all, newId: () => 'x'));
      final links = await db.eventNotes.all();
      expect({for (final l in links) if (l.occurrenceStartUtc != null) l.occurrenceStartUtc!.toIso8601String()}, {'2026-11-09T03:00:00.000Z', '2026-11-16T03:00:00.000Z', '2026-11-23T03:00:00.000Z'});
    });

    test('mọi thay đổi liên kết đều xếp outbox (event_note) cùng giao dịch; hỏng giữa chừng thì sự kiện và liên kết còn nguyên', () async {
      final s = await saved();
      final c = applyScopedEdit(s, nov16, edit(s), EditScope.thisOnly, newId: () => 'one');
      await cal.applyScoped(c);
      expect(await noteOps(db), isNotEmpty);

      final bad = DriftCalendarRepository(db, timeZone: () => vn, outbox: _FailOnLinks(db));
      final s2 = await saved();
      final before = show(await db.eventNotes.all());
      await expectLater(bad.applyScoped(applyScopedDelete(s2, nov23, EditScope.thisOnly)), throwsStateError);
      expect(show(await db.eventNotes.all()), before);
      expect((await saved()).exdates, s2.exdates, reason: 'EXDATE không được ghi khi liên kết hỏng');
    });
  });

  group('thùng rác: xóa vĩnh viễn ghi chú', () {
    late DriftTrashRepository trash;
    setUp(() async {
      trash = DriftTrashRepository(db, now: () => t0, actorId: () => 'u1', outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}'));
      await db.notes.insert(note('a'));
      await db.notes.insert(note('keep'));
      await db.notes.softDelete('a', by: 'u1', at: t0);
    });

    test('purge gỡ mọi liên kết trỏ tới ghi chú ở mọi sự kiện (cùng giao dịch), ghi delete vào outbox', () async {
      await trash.purge('a');
      expect(show(await db.eventNotes.all()), 'other|series|o s|16|b s|23|c s|series|ser');
      expect(await db.notes.byId('a'), isNull);
      expect(await noteOps(db), isNotEmpty);
    });

    test('purge hỏng giữa chừng (outbox lỗi): ghi chú vẫn ở thùng rác và liên kết còn nguyên', () async {
      final bad = DriftTrashRepository(db, now: () => t0, actorId: () => 'u1', outbox: _FailOnLinks(db));
      await expectLater(bad.purge('a'), throwsStateError);
      expect((await db.notes.byId('a'))!.isTrashed, isTrue);
      expect((await db.eventNotes.all()).length, 5);
    });

    test('ghi chú không ở thùng rác: purge không làm gì, liên kết giữ nguyên', () async {
      await trash.purge('keep');
      await db.eventNotes.upsert(link('s', 'keep', nov9));
      await trash.purge('keep');
      expect((await db.eventNotes.all()).any((l) => l.noteId == 'keep'), isTrue);
    });
  });
}

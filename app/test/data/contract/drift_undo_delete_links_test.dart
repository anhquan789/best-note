import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const vn = 'Asia/Ho_Chi_Minh';
final w1 = DateTime.utc(2026, 10, 26, 2);
final w2 = DateTime.utc(2026, 11, 2, 2);
final w3 = DateTime.utc(2026, 11, 9, 2);

EventNoteLink lk(String e, String n, [DateTime? occ]) => EventNoteLink(eventId: e, occurrenceStartUtc: occ, noteId: n);

String show(List<EventNoteLink> l) => ([for (final k in l) '${k.eventId}|${k.occurrenceStartUtc?.toIso8601String() ?? 'series'}|${k.noteId}']..sort()).join('\n');

/// Hoàn tác xóa sự kiện khôi phục luôn liên kết sự kiện ⇄ ghi chú (cùng giao dịch ở tầng data), cho xóa thường và xóa theo phạm vi.
void main() {
  late AppDatabase db;
  late ProviderContainer c;
  var seq = 0;

  CalendarEvent weekly(String id) => CalendarEvent.timed(id: id, title: 'Họp tuần', startUtc: w1, endUtc: w1.add(const Duration(hours: 1)), tz: vn, rrule: 'FREQ=WEEKLY;COUNT=6', revision: 0);

  Future<void> setup({OutboxRecorder? outbox}) async {
    db = memoryDb();
    seq = 0;
    final rec = outbox ?? OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}');
    final repo = DriftCalendarRepository(db, timeZone: () => vn, outbox: rec);
    await repo.createEvent(weekly('ser'));
    await repo.createEvent(CalendarEvent.timed(id: 'one', title: 'Họp lẻ', startUtc: w1, endUtc: w1.add(const Duration(hours: 1)), tz: vn, revision: 0));
    for (final id in ['n0', 'n1', 'n2', 'n3']) {
      await db.notes.insert(note(id));
    }
    await db.eventNotes.upsert(lk('ser', 'n0'));
    await db.eventNotes.upsert(lk('ser', 'n1', w2));
    await db.eventNotes.upsert(lk('ser', 'n2', w3));
    await db.eventNotes.upsert(lk('one', 'n3'));
    c = ProviderContainer(overrides: [
      calendarRepositoryProvider.overrideWithValue(repo),
      eventNotesRepositoryProvider.overrideWithValue(DriftEventNotesRepository(db, outbox: rec)),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
      currentRoleProvider.overrideWith(_Role.new),
    ]);
    addTearDown(c.dispose);
    c.listen(calendarProvider, (_, _) {});
    await c.read(calendarProvider.future);
  }

  test('xóa sự kiện thường rồi hoàn tác: liên kết của nó trở lại, liên kết sự kiện khác không đổi', () async {
    await setup();
    final all = show(await db.eventNotes.all());
    final n = c.read(calendarProvider.notifier);
    final removed = await n.delete('one');
    expect(show(await db.eventNotes.all()), isNot(contains('one|')));
    await n.restore(removed);
    expect(show(await db.eventNotes.all()), all);
  });

  for (final scope in EditScope.values) {
    test('xóa lặp phạm vi ${scope.name} rồi hoàn tác: giữ nguyên liên kết cả chuỗi và theo lần', () async {
      await setup();
      final all = show(await db.eventNotes.all());
      final n = c.read(calendarProvider.notifier);
      final before = c.read(calendarProvider).value!.eventById('ser')!;
      final change = await n.deleteScoped('ser', w2, scope);
      await n.restoreScoped(before, change);
      expect(show(await db.eventNotes.all()), all);
    });
  }

  test('liên kết đã khôi phục cũng được xếp vào outbox để đồng bộ (create)', () async {
    await setup();
    final n = c.read(calendarProvider.notifier);
    final removed = await n.delete('one');
    await n.restore(removed);
    final ops = [for (final r in await db.raw("select entity_id, kind from outbox where entity = 'event_note' order by seq")) '${r['kind']}'];
    expect(ops.last, '${OutboxKind.create.index}');
  });

  test('ghi chú đã bị xóa vĩnh viễn trong lúc chờ hoàn tác: bỏ liên kết đó, không để liên kết treo', () async {
    await setup();
    final n = c.read(calendarProvider.notifier);
    final removed = await n.delete('one');
    await db.notes.purge('n3');
    await n.restore(removed);
    expect(show(await db.eventNotes.forEvent('one')), '');
    expect(await db.events.byId('one'), isNotNull);
  });

  test('khôi phục liên kết hỏng giữa chừng: sự kiện cũng không được khôi phục (cùng giao dịch)', () async {
    await setup();
    final repo = c.read(calendarRepositoryProvider);
    final before = (await db.events.byId('one'))!;
    await repo.deleteEvent('one', revision: before.revision);
    final bad = DriftCalendarRepository(db, timeZone: () => vn, outbox: _FailOnLinks(db));
    await expectLater(
      bad.applyScoped(ScopedChange(upserts: [before], deletes: const [], restoreLinks: [lk('one', 'n3')])),
      throwsStateError,
    );
    expect(await db.events.byId('one'), isNull);
    expect(await db.eventNotes.forEvent('one'), isEmpty);
  });
}

class _FailOnLinks extends OutboxRecorder {
  _FailOnLinks(super.db) : super(now: () => DateTime.utc(2026, 11, 1), newOpId: () => 'bad-${DateTime.now().microsecondsSinceEpoch}');
  @override
  Future<void> record({required String entity, required String entityId, required kind, required Map<String, Object?> payload, required int baseRevision}) {
    if (entity == 'event_note') throw StateError('hỏng giữa chừng');
    return super.record(entity: entity, entityId: entityId, kind: kind, payload: payload, baseRevision: baseRevision);
  }
}

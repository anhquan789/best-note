import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart' show encodeEventNoteDocId;
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/payloads.dart' show eventNoteKey;
import 'package:best_note/data/sync/remote_gateway.dart' show RemoteUnavailable;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q164: kéo về cho cả năm loại còn lại (thẻ, mẫu, sự kiện, việc, liên kết sự kiện–ghi chú), cùng con trỏ/tombstone/hoãn như ghi chú.
class _Wrap extends InMemoryDocStore {
  _Wrap(this.inner);
  final InMemoryDocStore inner;
  String? failCollection;
  final pages = <String>[];

  @override
  Future<List<DocSnap>> pageByUpdated(String c, {DocCursor? after, required int limit}) {
    pages.add(c.substring(c.lastIndexOf('/') + 1));
    if (failCollection != null && c.endsWith('/$failCollection')) throw const DocUnavailable();
    return inner.pageByUpdated(c, after: after, limit: limit);
  }

  @override
  Future<Map<String, Object?>?> get(String p) => inner.get(p);
  @override
  Future<List<DocSnap>> where(String c, String f, Object? v) => inner.where(c, f, v);
  @override
  Future<List<DocSnap>> list(String c, {required int limit}) => inner.list(c, limit: limit);
  @override
  Future<void> commit(List<DocWrite> w) => inner.commit(w);
  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => inner.runTransaction(body);
}

final timed = CalendarEvent.timed(id: 'e1', title: 'Họp tuần', startUtc: DateTime.utc(2026, 12, 20, 2), endUtc: DateTime.utc(2026, 12, 20, 3), tz: 'Asia/Ho_Chi_Minh', location: 'Phòng A', attendees: const ['u2'], reminders: const [10], colorIndex: 2);
final allDay = CalendarEvent.allDay(id: 'e2', title: 'Nghỉ lễ', startDate: DateTime.utc(2026, 12, 25), endDate: DateTime.utc(2026, 12, 26));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  setUp(() => store = InMemoryDocStore());

  group('thẻ', () {
    test('tạo, đổi tên/màu, xóa ở máy A: máy B kéo về giống hệt; ghi chú mang thẻ đúng', () async {
      final a = Device('A', store), b = Device('B', store);
      final tags = DriftTagsRepository(a.db, newId: () => 'g1', outbox: a.rec);
      final g = await tags.create('khan', 1);
      final n = await a.create('Có thẻ');
      await a.actions.setTags(n.id, [g.id]);
      await a.sync();
      final r = await b.pull.pull();
      expect(r.applied, greaterThanOrEqualTo(2));
      final got = (await b.db.tags.all()).single;
      expect((got.id, got.name, got.colorIndex), ('g1', 'khan', 1));
      expect((await b.db.notes.byId(n.id))!.tagIds, ['g1'], reason: 'thẻ kéo TRƯỚC ghi chú nên ghi chú giữ được thẻ');
      await tags.update('g1', name: 'gap', colorIndex: 4);
      await a.sync();
      await b.pull.pull();
      expect((await b.db.tags.all()).single.name, 'gap');
      expect((await b.db.tags.all()).single.colorIndex, 4);
      await tags.delete('g1');
      await a.sync();
      final r2 = await b.pull.pull();
      expect(r2.removed, 1);
      expect(await b.db.tags.all(), isEmpty);
    });
  });

  group('mẫu', () {
    test('tạo (khối nội dung), đổi tên, xóa ở A: B kéo về', () async {
      final a = Device('A', store), b = Device('B', store);
      final templates = DriftTemplatesRepository(a.db, newId: () => 'm1', outbox: a.rec, actorName: () => 'Lan');
      await templates.create('Họp', const [TemplateBlock(TemplateBlockKind.heading, "Mục tiêu"), TemplateBlock(TemplateBlockKind.task, "Việc")]);
      await a.sync();
      await b.pull.pull();
      final t = (await b.db.templates.all()).single;
      expect((t.id, t.name, t.createdBy), ('m1', 'Họp', 'Lan'));
      expect([for (final x in t.blocks) (x.kind, x.text)], [(TemplateBlockKind.heading, 'Mục tiêu'), (TemplateBlockKind.task, 'Việc')]);
      await templates.rename('m1', 'Họp tuần');
      await a.sync();
      await b.pull.pull();
      expect((await b.db.templates.all()).single.name, 'Họp tuần');
      await templates.delete('m1');
      await a.sync();
      await b.pull.pull();
      expect(await b.db.templates.all(), isEmpty);
    });
  });

  group('sự kiện và việc', () {
    test('sự kiện có giờ và cả ngày: tạo, sửa, xóa ở A; B kéo về giống hệt (cả revision)', () async {
      final a = Device('A', store), b = Device('B', store);
      await a.calendar.createEvent(timed);
      await a.calendar.createEvent(allDay);
      await a.sync();
      await b.pull.pull();
      final ga = {for (final e in await a.db.events.all()) e.id: e}, gb = {for (final e in await b.db.events.all()) e.id: e};
      expect(gb.keys, ga.keys);
      for (final id in ga.keys) {
        expect(gb[id]!.title, ga[id]!.title);
        expect(gb[id]!.revision, ga[id]!.revision);
        expect(gb[id]!.allDay, ga[id]!.allDay);
        expect(gb[id]!.startUtc, ga[id]!.startUtc);
        expect(gb[id]!.startDate, ga[id]!.startDate);
        expect(gb[id]!.tz, ga[id]!.tz);
        expect(gb[id]!.location, ga[id]!.location);
        expect(gb[id]!.attendees, ga[id]!.attendees);
        expect(gb[id]!.reminders, ga[id]!.reminders);
      }
      await a.calendar.updateEvent((await a.db.events.byId('e1'))!.copyWith(title: 'Họp tuần (dời)', location: 'Phòng B'));
      await a.sync();
      await b.pull.pull();
      expect((await b.db.events.byId('e1'))!.title, 'Họp tuần (dời)');
      expect((await b.db.events.byId('e1'))!.revision, (await a.db.events.byId('e1'))!.revision);
      final e1 = (await a.db.events.byId('e1'))!;
      await a.calendar.deleteEvent('e1', revision: e1.revision);
      await a.sync();
      final r = await b.pull.pull();
      expect(r.removed, 1);
      expect(await b.db.events.byId('e1'), isNull);
      expect(await b.db.events.byId('e2'), isNotNull);
    });

    test('việc (chỉ ngày và có giờ): tạo, đánh dấu xong, xóa ở A; B kéo về', () async {
      final a = Device('A', store), b = Device('B', store);
      await a.tasks.create(DayTask.dated(id: 'k1', title: 'Gửi báo cáo', dueDate: DateTime.utc(2026, 12, 21), assigneeId: 'u2', noteId: 'n9', remindMinutes: 30));
      await a.tasks.create(DayTask.timed(id: 'k2', title: 'Gọi khách', dueUtc: DateTime.utc(2026, 12, 21, 3), tz: 'Asia/Ho_Chi_Minh'));
      await a.sync();
      await b.pull.pull();
      final k1 = (await b.db.tasks.byId('k1'))!;
      expect((k1.title, k1.dueDate, k1.assigneeId, k1.noteId, k1.remindMinutes, k1.done), ('Gửi báo cáo', DateTime.utc(2026, 12, 21), 'u2', 'n9', 30, false));
      expect((await b.db.tasks.byId('k2'))!.dueUtc, DateTime.utc(2026, 12, 21, 3));
      await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(done: true));
      await a.sync();
      await b.pull.pull();
      expect((await b.db.tasks.byId('k1'))!.done, true);
      expect((await b.db.tasks.byId('k1'))!.revision, (await a.db.tasks.byId('k1'))!.revision);
      await a.db.tasks.delete('k2');
      await a.rec.record(entity: 'task', entityId: 'k2', kind: OutboxKind.delete, payload: const {}, baseRevision: 1);
      await a.sync();
      await b.pull.pull();
      expect(await b.db.tasks.byId('k2'), isNull);
    });

    test('máy B còn thao tác chờ trên sự kiện: bản từ xa KHÔNG ghi đè, được nhớ để thử lại; hết thao tác thì áp dụng', () async {
      final a = Device('A', store), b = Device('B', store);
      await a.calendar.createEvent(timed);
      await a.sync();
      await b.pull.pull();
      await b.calendar.updateEvent((await b.db.events.byId('e1'))!.copyWith(location: 'Chỉ ở B'));
      await a.calendar.updateEvent((await a.db.events.byId('e1'))!.copyWith(title: 'A đổi tiêu đề'));
      await a.sync();
      final r = await b.pull.pull();
      expect(r.skipped, greaterThanOrEqualTo(1));
      expect((await b.db.events.byId('e1'))!.title, 'Họp tuần', reason: 'chưa ghi đè bản có thao tác chờ');
      expect(await b.db.syncDeferred.all('events'), ['e1']);
      await b.sync(); // đẩy: xung đột revision, gộp theo trường
      await b.pull.pull();
      expect(await b.db.syncDeferred.all('events'), isEmpty);
    });
  });

  group('liên kết sự kiện–ghi chú', () {
    test('liên kết rồi gỡ ở A: B kéo về (sau khi đã có sự kiện và ghi chú)', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Biên bản');
      await a.calendar.createEvent(timed);
      final links = DriftEventNotesRepository(a.db, outbox: a.rec);
      final occ = DateTime.utc(2026, 12, 20, 2);
      await links.link(EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: n.id));
      await links.link(EventNoteLink(eventId: 'e1', occurrenceStartUtc: occ, noteId: n.id));
      await a.sync();
      await b.pull.pull();
      expect((await b.db.eventNotes.all()).map((l) => (l.eventId, l.occurrenceStartUtc, l.noteId)).toSet(), {('e1', null, n.id), ('e1', occ, n.id)});
      await links.unlinkEvent('e1');
      await a.sync();
      final r = await b.pull.pull();
      expect(r.removed, 2);
      expect(await b.db.eventNotes.all(), isEmpty);
    });

    test('liên kết tới sự kiện chưa kéo về thì HOÃN (không mất); có sự kiện rồi thì lần kéo sau áp dụng', () async {
      final b = Device('B', store);
      final key = eventNoteKey(const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'));
      await store.commit([DocWrite.set('workspaces/p_u1/eventNotes/${encodeEventNoteDocId(key)}', {'eventId': 'e1', 'occurrenceUtc': null, 'noteId': 'n1', 'purged': false, 'updatedAt': serverTimestamp, 'updatedBy': 'u1'})]);
      final r = await b.pull.pull();
      expect(r.skipped, 1);
      expect(await b.db.eventNotes.all(), isEmpty);
      expect(await b.db.syncDeferred.all('eventNotes'), [encodeEventNoteDocId(key)]);
      // Sự kiện và ghi chú tới sau.
      await store.commit([
        DocWrite.set('workspaces/p_u1/events/e1', {'title': 'Họp', 'allDay': false, 'startUtc': '2026-12-20T02:00:00.000Z', 'endUtc': '2026-12-20T03:00:00.000Z', 'tz': 'UTC', 'revision': 1, 'lastBumps': 1, 'opIds': <Object?>[], 'updatedAt': serverTimestamp, 'updatedBy': 'u1', 'purged': false}),
        DocWrite.set('workspaces/p_u1/notes/n1', {'title': 'N', 'blocks': <Object?>[], 'revision': 1, 'lastBumps': 1, 'opIds': <Object?>[], 'updatedAt': serverTimestamp, 'updatedBy': 'u1', 'purged': false}),
      ]);
      await b.pull.pull();
      expect((await b.db.eventNotes.all()).single.noteId, 'n1');
      expect(await b.db.syncDeferred.all('eventNotes'), isEmpty);
    });
  });

  group('con trỏ, thứ tự, lỗi', () {
    test('thứ tự bộ sưu tập: thư mục, thẻ, mẫu, ghi chú, sự kiện, việc, liên kết; mỗi loại có con trỏ riêng', () async {
      final w = _Wrap(store);
      final a = Device('A', store), b = Device('B', w);
      await a.folders.create('F', 0);
      await DriftTagsRepository(a.db, newId: () => 'g1', outbox: a.rec).create('t', 0);
      await DriftTemplatesRepository(a.db, newId: () => 'm1', outbox: a.rec).create('M', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
      await a.create('N');
      await a.calendar.createEvent(timed);
      await a.tasks.create(DayTask.dated(id: 'k1', title: 'K', dueDate: DateTime.utc(2026, 12, 21)));
      await DriftEventNotesRepository(a.db, outbox: a.rec).link(const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'A-n0'));
      await a.sync();
      await b.pull.pull();
      expect(w.pages.toSet().toList(), ['folders', 'tags', 'templates', 'notes', 'events', 'tasks', 'eventNotes']);
      for (final c in ['folders', 'tags', 'templates', 'notes', 'events', 'tasks', 'eventNotes']) {
        expect(await b.db.syncCursors.get(c), isNotNull, reason: c);
      }
    });

    test('mất mạng ở bộ sưu tập sự kiện: báo RemoteUnavailable, các loại trước đó đã áp dụng, có mạng lại thì kéo tiếp đúng chỗ', () async {
      final w = _Wrap(store);
      final a = Device('A', store), b = Device('B', w);
      await DriftTagsRepository(a.db, newId: () => 'g1', outbox: a.rec).create('t', 0);
      await a.calendar.createEvent(timed);
      await a.tasks.create(DayTask.dated(id: 'k1', title: 'K', dueDate: DateTime.utc(2026, 12, 21)));
      await a.sync();
      w.failCollection = 'events';
      await expectLater(b.pull.pull(), throwsA(isA<RemoteUnavailable>()));
      expect((await b.db.tags.all()).length, 1);
      expect(await b.db.events.byId('e1'), isNull);
      w.failCollection = null;
      await b.pull.pull();
      expect(await b.db.events.byId('e1'), isNotNull);
      expect(await b.db.tasks.byId('k1'), isNotNull);
    });

    test('tài liệu hỏng (thiếu trường bắt buộc) bị bỏ qua, không làm hỏng cả trang', () async {
      final b = Device('B', store);
      await store.commit([
        DocWrite.set('workspaces/p_u1/events/hong', {'allDay': false, 'purged': false, 'updatedAt': serverTimestamp}),
        DocWrite.set('workspaces/p_u1/tags/hong', {'purged': false, 'updatedAt': serverTimestamp}),
        DocWrite.set('workspaces/p_u1/tags/tot', {'name': 'tot', 'colorIndex': 1, 'purged': false, 'updatedAt': serverTimestamp}),
      ]);
      final r = await b.pull.pull();
      expect(r.skipped, 2);
      expect((await b.db.tags.all()).single.id, 'tot');
    });

    test('kéo lần hai không có gì mới: không áp dụng gì', () async {
      final a = Device('A', store), b = Device('B', store);
      await a.calendar.createEvent(timed);
      await DriftTagsRepository(a.db, newId: () => 'g1', outbox: a.rec).create('t', 0);
      await a.sync();
      await b.pull.pull();
      final r = await b.pull.pull();
      expect((r.applied, r.removed, r.pages), (0, 0, 0));
    });
  });
}

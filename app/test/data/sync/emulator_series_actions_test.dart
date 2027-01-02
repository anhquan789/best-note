@Tags(['emulator'])
library;

import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/export/markdown.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q279: các thao tác tạo/sửa NHIỀU bản ghi một lúc (phạm vi của sự kiện lặp, nhân bản, nhập) trên Emulator với Rules thật.
List<Object?> _event(CalendarEvent e) => [e.id, e.title, e.colorIndex, e.noteId, e.startDate, e.endDate, e.startUtc, e.endUtc, e.tz, e.rrule, e.exdates.toString(), e.location, e.attendees.toString(), e.reminders.toString()];

List<Object?> _note(NoteDocument d) => [
      d.title,
      d.folderId,
      for (final b in d.blocks) [b.kind, b.text, b.done, b.highlight, b.spans.toString(), b.cells.toString(), b.isTable ? b.headerRow : null],
    ];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'ser${DateTime.now().microsecondsSinceEpoch}_${n++}';

  Future<(Device, Device)> devices() async {
    final u = uid();
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    return (Device('A', store, uid: u), Device('B', store, uid: u));
  }

  Future<void> send(Device a, Device b) async {
    final r = await a.sync();
    expect((r.rejected, r.failed, r.stoppedOffline, r.conflicts), (0, 0, false, 0), reason: '${r.error}');
    final c = await a.db.outbox.counts();
    expect((c.pending, c.rejected, c.conflict), (0, 0, 0));
    final pulled = await b.pull.pull();
    expect(pulled.skipped, 0, reason: 'máy thứ hai không được bỏ qua tài liệu nào');
  }

  Future<void> same(Device a, Device b, String at) async {
    Map<String, List<Object?>> events(List<CalendarEvent> l) => {for (final e in l) e.id: _event(e)};
    final x = events(await a.db.events.all()), y = events(await b.db.events.all());
    expect(y.keys.toSet(), x.keys.toSet(), reason: '$at: danh sách sự kiện');
    for (final id in x.keys) {
      expect(y[id], x[id], reason: '$at: sự kiện $id');
    }
    Set<Object> links(List<EventNoteLink> l) => {for (final e in l) (e.eventId, e.occurrenceStartUtc, e.noteId)};
    expect(links(await b.db.eventNotes.all()), links(await a.db.eventNotes.all()), reason: '$at: liên kết ghi chú');
  }

  final first = DateTime.utc(2026, 12, 7, 2);
  final third = first.add(const Duration(days: 14));
  final fifth = first.add(const Duration(days: 28));

  /// Chuỗi hằng tuần có một lần bị loại, ghi chú cho cả chuỗi và cho lần thứ năm.
  Future<CalendarEvent> series(Device a, Device b, String id) async {
    final note = await a.create('Biên bản $id');
    final s = await a.calendar.createEvent(CalendarEvent.timed(
        id: id, title: 'Họp', startUtc: first, endUtc: first.add(const Duration(hours: 1)), tz: 'Asia/Tokyo',
        rrule: 'FREQ=WEEKLY;COUNT=8', exdates: [first.add(const Duration(days: 7))], location: 'P1', attendees: ['u1'], reminders: [10]));
    final links = DriftEventNotesRepository(a.db, outbox: a.rec);
    await links.link(EventNoteLink(eventId: id, noteId: note.id, occurrenceStartUtc: null));
    await links.link(EventNoteLink(eventId: id, noteId: note.id, occurrenceStartUtc: fifth));
    await send(a, b);
    await same(a, b, 'tạo $id');
    return s;
  }

  CalendarEvent edited(CalendarEvent s, DateTime occ) => CalendarEvent.timed(
      id: s.id, title: 'Đã đổi', startUtc: occ.add(const Duration(hours: 2)), endUtc: occ.add(const Duration(hours: 3)), tz: s.tz!,
      rrule: s.rrule, revision: s.revision, location: 'P2', attendees: s.attendees, reminders: const []);

  for (final scope in EditScope.values) {
    test('sửa sự kiện lặp: ${scope.name}', () async {
      final (a, b) = await devices();
      final s = await series(a, b, 'ev');
      var k = 0;
      await a.calendar.applyScoped(applyScopedEdit(s, third, edited(s, third), scope, newId: () => 'ev-new${k++}'));
      await send(a, b);
      await same(a, b, 'sửa ${scope.name}');
    }, skip: skip);

    test('xóa sự kiện lặp: ${scope.name}', () async {
      final (a, b) = await devices();
      final s = await series(a, b, 'ev');
      await a.calendar.applyScoped(applyScopedDelete(s, third, scope));
      await send(a, b);
      await same(a, b, 'xóa ${scope.name}');
    }, skip: skip);
  }

  test('máy thứ hai sửa tiếp chuỗi đã tách: không xung đột, máy thứ nhất nhận đúng', () async {
    final (a, b) = await devices();
    final s = await series(a, b, 'ev');
    var k = 0;
    await a.calendar.applyScoped(applyScopedEdit(s, third, edited(s, third), EditScope.thisAndFollowing, newId: () => 'ev-new${k++}'));
    await send(a, b);
    final old = (await b.db.events.byId('ev'))!;
    await b.calendar.applyScoped(applyScopedDelete(old, first.add(const Duration(days: 7)), EditScope.thisOnly));
    await send(b, a);
    await same(b, a, 'máy B sửa tiếp');
  }, skip: skip);

  test('nhân bản ghi chú và sự kiện', () async {
    final (a, b) = await devices();
    final folder = await a.folders.create('Dự án', 1);
    final note = await a.notes.create(NoteDocument(id: '', title: 'Gốc', folderId: folder.id, blocks: const [
      DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Chữ', highlight: 1),
      DocBlock(id: 't', kind: DocBlockKind.table, cells: [['a', 'b'], ['c', 'd']]),
    ]));
    await a.actions.setStyle(note.id, colorIndex: 3, icon: 'star');
    await send(a, b);
    final copy = await a.actions.duplicate(note.id);
    // Như màn chi tiết sự kiện: bản sao không lặp, không kéo theo ghi chú liên kết.
    final s = await series(a, b, 'ev');
    await a.calendar.createEvent(CalendarEvent.timed(id: 'ev-copy', title: s.title, startUtc: s.startUtc!, endUtc: s.endUtc!, tz: s.tz!, colorIndex: s.colorIndex, location: s.location, attendees: s.attendees, reminders: s.reminders));
    await send(a, b);
    await same(a, b, 'nhân bản sự kiện');
    final x = (await a.db.notes.byId(copy))!, y = (await b.db.notes.byId(copy))!;
    expect(_note(y.doc), _note(x.doc));
    expect((y.colorIndex, y.icon), (x.colorIndex, x.icon));
  }, skip: skip);

  // Bản phát hành chưa có màn nhập tệp; đây là bộ đọc Markdown (dùng khi nhập) + đường tạo ghi chú thật.
  test('ghi chú đọc từ Markdown (tiêu đề, việc, bảng, mã)', () async {
    final (a, b) = await devices();
    final parsed = markdownToNote('# Từ tệp\n\n## Mục\n\nĐoạn **đậm** 日本\n\n- [x] Xong\n- [ ] Chưa\n\n| A | B |\n|---|---|\n| 1 | 2 |\n\n```\nx = [1]\n```\n');
    final made = await a.notes.create(parsed.doc);
    await send(a, b);
    final x = (await a.db.notes.byId(made.id))!, y = (await b.db.notes.byId(made.id))!;
    expect(x.doc.blocks.any((e) => e.isTable), isTrue);
    expect(_note(y.doc), _note(x.doc));
  }, skip: skip);
}

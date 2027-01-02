@Tags(['emulator'])
library;

import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q275: mỗi loại đồng bộ được tạo bằng CHÍNH mã tạo thao tác của app, đẩy lên Emulator với Rules thật rồi tải về máy thứ hai.
/// So từng trường của mô hình (không so qua hàm tạo payload, vì trường bị payload bỏ sót thì hai bên vẫn "bằng nhau").
const _text = 'Chữ đậm, nghiêng 😀 日本語 𠮷';

const _blocks = [
  DocBlock(id: 'h', kind: DocBlockKind.heading, text: 'Tiêu đề'),
  DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: _text, highlight: 3, spans: [StyleSpan(0, 3, styleBold), StyleSpan(4, 8, styleItalic | styleUnderline)]),
  DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Việc xong', done: true),
  DocBlock(id: 'k2', kind: DocBlockKind.task, text: 'Việc chưa xong'),
  DocBlock(id: 's', kind: DocBlockKind.subheading, text: 'Mục nhỏ'),
  DocBlock(id: 'm', kind: DocBlockKind.mono, text: 'final x = [1, 2];\n  thụt đầu dòng'),
  DocBlock(id: 't', kind: DocBlockKind.table, cells: [['Tên', 'Số'], ['', '2 | "3"']], headerRow: false),
  DocBlock(id: 'e', kind: DocBlockKind.paragraph),
];

List<Object?> _note(NoteDocument d) => [
      d.title,
      d.folderId,
      for (final b in d.blocks) [b.id, b.kind, b.text, b.done, b.highlight, [for (final s in b.spans) '$s'], b.cells.toString(), b.isTable ? b.headerRow : null],
    ];

List<Object?> _event(CalendarEvent e) =>
    [e.id, e.title, e.colorIndex, e.noteId, e.startDate, e.endDate, e.startUtc, e.endUtc, e.tz, e.rrule, e.exdates.toString(), e.location, e.attendees.toString(), e.reminders.toString()];

List<Object?> _task(DayTask k) => [k.id, k.title, k.done, k.dueDate, k.dueUtc, k.tz, k.assigneeId, k.noteId, k.blockId, k.remindMinutes];

List<Object?> _template(NoteTemplate t) => [
      t.id,
      t.name,
      t.description,
      t.icon,
      t.colorIndex,
      t.createdBy,
      for (final b in t.blocks) [b.kind, b.text, b.style, [for (final s in b.spans) '$s'], b.highlight, b.cells.toString(), b.cells.isEmpty ? null : b.headerRow],
    ];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'real${DateTime.now().microsecondsSinceEpoch}_${n++}';

  Future<(Device, Device)> devices() async {
    final u = uid();
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    return (Device('A', store, uid: u), Device('B', store, uid: u));
  }

  Future<void> send(Device a, Device b) async {
    for (var i = 0; i < 3; i++) {
      final r = await a.sync();
      expect((r.rejected, r.failed, r.stoppedOffline, r.conflicts), (0, 0, false, 0), reason: '${r.error}');
    }
    final left = await a.db.outbox.counts();
    expect((left.pending, left.rejected, left.conflict), (0, 0, 0));
    final pulled = await b.pull.pull();
    expect(pulled.skipped, 0, reason: 'máy thứ hai không được bỏ qua tài liệu nào');
  }

  test('ghi chú đủ mọi kiểu khối và định dạng, thư mục (cả thứ tự), thẻ, màu và biểu tượng: tạo rồi sửa', () async {
    final (a, b) = await devices();
    final tags = DriftTagsRepository(a.db, outbox: a.rec);
    final f1 = await a.folders.create('Dự án', 1), f2 = await a.folders.create('Riêng', 2);
    final g1 = await tags.create('gấp', 3), g2 = await tags.create('日本', 4);
    final note = await a.notes.create(NoteDocument(id: '', title: 'Đủ kiểu', folderId: f1.id, blocks: _blocks));
    await a.actions.setTags(note.id, [g1.id, g2.id]);
    await a.actions.setStyle(note.id, colorIndex: 2, icon: 'star');
    await send(a, b);

    Future<void> same(String at) async {
      final x = (await a.db.notes.byId(note.id))!, y = (await b.db.notes.byId(note.id))!;
      expect(_note(y.doc), _note(x.doc), reason: at);
      expect((y.doc.revision, y.colorIndex, y.icon, ([...y.tagIds]..sort()).join(',')), (x.doc.revision, x.colorIndex, x.icon, ([...x.tagIds]..sort()).join(',')), reason: at);
      expect([for (final f in await b.db.folders.all()) (f.id, f.name, f.colorIndex)], [for (final f in await a.db.folders.all()) (f.id, f.name, f.colorIndex)], reason: at);
      expect({for (final t in await b.db.tags.all()) (t.id, t.name, t.colorIndex)}, {for (final t in await a.db.tags.all()) (t.id, t.name, t.colorIndex)}, reason: at);
    }

    await same('tạo');
    final cur = (await a.db.notes.byId(note.id))!.doc;
    await a.notes.save(cur.copyWith(title: 'Đã sửa', blocks: [..._blocks.reversed]));
    await a.folders.reorder([f2.id, f1.id]);
    await a.folders.update(f2.id, name: 'Đổi tên', colorIndex: 5);
    await tags.update(g1.id, name: 'đổi', colorIndex: 1);
    await a.actions.moveToFolder(note.id, f2.id);
    await send(a, b);
    await same('sửa');
    await tags.merge(g2.id, g1.id);
    await send(a, b);
    expect({for (final t in await b.db.tags.all()) t.id}, {g1.id}, reason: 'gộp thẻ');
  }, skip: skip);

  test('sự kiện lặp có ngoại lệ, lời nhắc, người mời; sự kiện cả ngày; việc có giờ và chỉ có ngày; liên kết ghi chú', () async {
    final (a, b) = await devices();
    final links = DriftEventNotesRepository(a.db, outbox: a.rec);
    final note = await a.create('Biên bản');
    final weekly = await a.calendar.createEvent(CalendarEvent.timed(
        id: 'ev1', title: 'Họp tuần', startUtc: DateTime.utc(2026, 12, 21, 2), endUtc: DateTime.utc(2026, 12, 21, 3), tz: 'Asia/Tokyo',
        colorIndex: 4, noteId: note.id, rrule: 'FREQ=WEEKLY;BYDAY=MO;COUNT=10', exdates: [DateTime.utc(2026, 12, 28, 2)],
        location: 'https://meet.example/x', attendees: ['u1', 'u2'], reminders: [0, 10, 1440]));
    final holiday = await a.calendar.createEvent(CalendarEvent.allDay(id: 'ev2', title: 'Nghỉ', startDate: DateTime.utc(2026, 12, 31), endDate: DateTime.utc(2027, 1, 3), rrule: 'FREQ=YEARLY', reminders: [1440]));
    await a.tasks.create(DayTask.dated(id: 'k1', title: 'Nộp', dueDate: DateTime.utc(2026, 12, 21), remindMinutes: 0, assigneeId: 'u1', noteId: note.id, blockId: 'A-b-Biên bản'));
    await a.tasks.create(DayTask.timed(id: 'k2', title: 'Gọi', dueUtc: DateTime.utc(2026, 12, 22, 8, 30), tz: 'Asia/Ho_Chi_Minh', done: true, remindMinutes: 15));
    final series = EventNoteLink(eventId: weekly.id, noteId: note.id, occurrenceStartUtc: null);
    final once = EventNoteLink(eventId: weekly.id, noteId: note.id, occurrenceStartUtc: DateTime.utc(2027, 1, 4, 2));
    await links.link(series);
    await links.link(once);
    await send(a, b);

    Future<void> same(String at) async {
      for (final id in ['ev1', 'ev2']) {
        final x = await a.db.events.byId(id), y = await b.db.events.byId(id);
        expect(y == null ? null : _event(y), x == null ? null : _event(x), reason: '$at $id');
      }
      for (final id in ['k1', 'k2']) {
        final x = await a.db.tasks.byId(id), y = await b.db.tasks.byId(id);
        expect(y == null ? null : _task(y), x == null ? null : _task(x), reason: '$at $id');
      }
      Set<Object> ls(List<EventNoteLink> l) => {for (final e in l) (e.eventId, e.occurrenceStartUtc, e.noteId)};
      expect(ls(await b.db.eventNotes.all()), ls(await a.db.eventNotes.all()), reason: '$at liên kết');
    }

    await same('tạo');
    await a.calendar.updateEvent((await a.db.events.byId(holiday.id))!);
    await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(done: true, clearRemind: true));
    await links.unlinkEvent(weekly.id);
    await a.calendar.deleteEvent('ev2', revision: (await a.db.events.byId('ev2'))!.revision);
    await send(a, b);
    await same('sửa và xóa');
    expect(await b.db.events.byId('ev2'), isNull);
    expect(await b.db.eventNotes.all(), isEmpty);
  }, skip: skip);

  test('mẫu của team có đủ kiểu khối, định dạng, bảng: tạo, đổi tên, xóa', () async {
    final (a, b) = await devices();
    final repo = DriftTemplatesRepository(a.db, actorName: () => 'Quản', outbox: a.rec);
    final t = await repo.create('Mẫu họp', const [
      TemplateBlock(TemplateBlockKind.title, 'Tiêu đề'),
      TemplateBlock(TemplateBlockKind.heading, 'Mục'),
      TemplateBlock(TemplateBlockKind.paragraph, _text, spans: [StyleSpan(0, 3, styleBold)], highlight: 2),
      TemplateBlock(TemplateBlockKind.task, 'Việc'),
      TemplateBlock(TemplateBlockKind.heading, 'Mục nhỏ', style: DocBlockKind.subheading),
      TemplateBlock(TemplateBlockKind.paragraph, 'x = 1', style: DocBlockKind.mono),
      TemplateBlock(TemplateBlockKind.paragraph, '', style: DocBlockKind.table, cells: [['a', 'b'], ['c', '']], headerRow: false),
    ]);
    await send(a, b);
    Future<List<Object?>> all(AppDatabase db) async => [for (final x in await db.templates.all()) _template(x)];
    expect(await all(b.db), await all(a.db), reason: 'tạo');
    await repo.rename(t.id, 'Tên mới');
    await send(a, b);
    expect(await all(b.db), await all(a.db), reason: 'đổi tên');
    await repo.delete(t.id);
    await send(a, b);
    expect(await b.db.templates.all(), isEmpty);
  }, skip: skip);

  test('bình luận (không gian chung): người khác tải về đúng nguyên văn, trích đoạn và trạng thái đã xong', () async {
    final t0 = DateTime.utc(2026, 5, 1, 9);
    final w = 'w${uid()}', owner = uid(), other = uid();
    final admin = EmulatorDocStore();
    await admin.commit([
      DocWrite.set('workspaces/$w', {'name': 'Nhóm', 'ownerUid': owner, 'plan': 'free', 'kind': 'shared', 'memberCount': 2, 'createdAt': t0}, merge: false),
      for (final e in {owner: 'owner', other: 'commenter'}.entries) ...[
        DocWrite.set('workspaces/$w/members/${e.key}', {'role': e.value, 'joinedAt': t0}, merge: false),
        DocWrite.set('users/${e.key}/memberships/$w', {'wid': w, 'role': e.value}, merge: false),
      ],
    ]);
    var seq = 0;
    final bases = <String, AppDatabase>{};
    AppDatabase base(String u) => bases.putIfAbsent(u, () {
          final d = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$u');
          addTearDown(d.close);
          return d;
        });
    CloudCommentsRepository repo(String u) {
      final view = AppDatabase.view(base(u), w);
      return CloudCommentsRepository(store: EmulatorDocStore(asUid: u), wid: w, uid: u, db: view, outbox: OutboxRecorder(view, now: () => t0, newOpId: () => 'op${++seq}'));
    }

    Future<void> sync(String u) => WorkspaceSyncHub(base: base(u), store: EmulatorDocStore(asUid: u), uid: u, now: () => t0, jitter: () => 0.5).syncAll();
    Object shape(CommentThread t) => [t.id, t.blockId, t.quote, t.resolved, for (final c in t.comments) (c.id, c.authorId, c.body, c.deleted)];

    final o = repo(owner), c = repo(other);
    await o.load('n1');
    final block = _blocks[1];
    final first = newThread(noteId: 'n1', block: block, threadId: 't$w', commentId: 't$w', authorId: owner, body: _text, now: t0)!;
    await o.save(first);
    await sync(owner);
    final mine = (await o.load('n1')).single;
    expect(shape((await c.load('n1')).single), shape(mine));
    await c.save(addReply((await c.load('n1')).single, commentId: 'r$w', authorId: other, body: 'Trả lời', now: t0)!);
    await sync(other);
    await o.save(setResolved((await o.load('n1')).single, true, by: owner, now: t0));
    await sync(owner);
    final a2 = (await o.load('n1')).single, b2 = (await c.load('n1')).single;
    expect(shape(b2), shape(a2));
    expect((b2.resolved, b2.comments.length), (true, 2));
    for (final u in [owner, other]) {
      expect(await AppDatabase.view(base(u), w).outbox.counts().then((x) => (x.pending, x.rejected)), (0, 0));
    }
  }, skip: skip);
}

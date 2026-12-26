@Tags(['emulator'])
library;

import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q277: hai máy sửa cùng một bản ghi khi mất mạng, rồi gửi lên Emulator với Rules thật. Máy A gửi trước, máy B gặp xung đột.
const _blocks = [
  DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Đoạn gốc 😀', highlight: 2, spans: [StyleSpan(0, 4, styleBold)]),
  DocBlock(id: 't', kind: DocBlockKind.table, cells: [['Tên', 'Số'], ['a', '1']]),
  DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Việc', done: true),
];

const _table2 = DocBlock(id: 't', kind: DocBlockKind.table, cells: [['Tên', 'Số'], ['b', '2']], headerRow: false);

DocBlock _para(String text) => DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: text);

List<Object?> _note(NoteDocument d) => [
      d.title,
      for (final b in d.blocks) [b.id, b.kind, b.text, b.done, b.highlight, [for (final s in b.spans) '$s'], b.cells.toString(), b.isTable ? b.headerRow : null],
    ];

/// Số lần máy này tự gộp một xung đột (để chắc kịch bản thật sự đã xung đột, không đạt rỗng).
Future<int> _merged(Device d) async => (await d.db.syncLog.recent()).where((e) => e.kind == 'auto_merged').length;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'conf${DateTime.now().microsecondsSinceEpoch}_${n++}';

  Future<(Device, Device)> devices() async {
    final u = uid();
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    return (Device('A', store, uid: u), Device('B', store, uid: u));
  }

  Future<void> send(Device d) async {
    final r = await d.sync();
    expect((r.rejected, r.failed, r.stoppedOffline), (0, 0, false), reason: '${d.name}: ${r.error}');
  }

  /// Hai máy cùng có ghi chú `_blocks`, rồi mỗi máy sửa riêng khi "mất mạng" (chưa gửi). A gửi, B gửi.
  Future<(Device, Device, String)> editBoth(NoteDocument Function(NoteDocument) onA, NoteDocument Function(NoteDocument) onB) async {
    final (a, b) = await devices();
    final id = (await a.notes.create(const NoteDocument(id: '', title: 'Chung', blocks: _blocks))).id;
    await send(a);
    await b.pull.pull();
    await a.notes.save(onA((await a.db.notes.byId(id))!.doc));
    await b.notes.save(onB((await b.db.notes.byId(id))!.doc));
    await send(a);
    await send(b);
    return (a, b, id);
  }

  Future<void> converged(Device a, Device b, String id) async {
    await send(b);
    await a.pull.pull();
    await b.pull.pull();
    final x = (await a.db.notes.byId(id))!, y = (await b.db.notes.byId(id))!;
    expect(_note(y.doc), _note(x.doc), reason: 'hai máy phải bằng nhau');
    expect(y.doc.revision, x.doc.revision);
    for (final d in [a, b]) {
      final c = await d.db.outbox.counts();
      expect((c.pending, c.conflict, c.rejected), (0, 0, 0), reason: 'hàng đợi ${d.name}');
    }
  }

  NoteDocument withBlock(NoteDocument d, DocBlock x) => d.copyWith(blocks: [for (final b in d.blocks) b.id == x.id ? x : b]);

  test('sửa khác khối (một bên sửa bảng, bên kia bỏ tô sáng và định dạng): tự gộp, giữ cả hai', () async {
    final (a, b, id) = await editBoth((d) => withBlock(d, _table2), (d) => withBlock(d, _para('Đoạn gốc 😀')));
    expect(await b.db.outbox.byStatus(OutboxStatus.conflict), isEmpty);
    expect(await _merged(b), 1);
    await converged(a, b, id);
    final blocks = (await a.db.notes.byId(id))!.doc.blocks;
    expect((blocks[0].highlight, blocks[0].spans.length), (0, 0));
    expect((blocks[1].cells[1].join(','), blocks[1].headerRow), ('b,2', false));
  }, skip: skip);

  /// Sửa cùng một khối: B có xung đột chờ chọn, chữ của cả hai còn nguyên.
  Future<(Device, Device, String, String)> clash() async {
    final (a, b, id) = await editBoth((d) => withBlock(d, _para('Chữ của A')), (d) => withBlock(withBlock(d, _para('Chữ của B')), _table2));
    final op = (await b.db.outbox.byStatus(OutboxStatus.conflict)).single;
    expect((await b.db.notes.byId(id))!.doc.blocks[0].text, 'Chữ của B', reason: 'chưa chọn thì chữ của mình còn nguyên');
    await a.pull.pull();
    expect((await a.db.notes.byId(id))!.doc.blocks[0].text, 'Chữ của A', reason: 'máy chủ còn chữ của máy kia');
    return (a, b, id, op.opId);
  }

  test('cùng khối, "Giữ bản của tôi"', () async {
    final (a, b, id, op) = await clash();
    await b.conflicts.keepMine(op);
    await converged(a, b, id);
    final blocks = (await a.db.notes.byId(id))!.doc.blocks;
    expect((blocks[0].text, blocks[1].cells[1].join(',')), ('Chữ của B', 'b,2'));
  }, skip: skip);

  test('cùng khối, "Giữ bản máy chủ"', () async {
    final (a, b, id, op) = await clash();
    await b.conflicts.keepTheirs(op);
    await converged(a, b, id);
    expect((await a.db.notes.byId(id))!.doc.blocks[0].text, 'Chữ của A');
  }, skip: skip);

  test('cùng khối, gộp tay giữ cả hai', () async {
    final (a, b, id, op) = await clash();
    await b.conflicts.resolve(op, choices: {'p': MergeChoice.both});
    await converged(a, b, id);
    final text = [for (final x in (await a.db.notes.byId(id))!.doc.blocks) x.text].join('|');
    expect(text, allOf(contains('Chữ của A'), contains('Chữ của B')));
  }, skip: skip);

  test('sự kiện lặp: một bên bỏ lặp, bên kia đổi tên và lời nhắc: tự gộp', () async {
    final (a, b) = await devices();
    await a.calendar.createEvent(CalendarEvent.timed(
        id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 21, 2), endUtc: DateTime.utc(2026, 12, 21, 3), tz: 'Asia/Tokyo', rrule: 'FREQ=WEEKLY', location: 'P1', reminders: [10]));
    await send(a);
    await b.pull.pull();
    final x = (await a.db.events.byId('e1'))!, y = (await b.db.events.byId('e1'))!;
    await a.calendar.updateEvent(CalendarEvent.timed(id: 'e1', title: x.title, startUtc: x.startUtc!, endUtc: x.endUtc!, tz: x.tz!, revision: x.revision, location: x.location, reminders: x.reminders));
    await b.calendar.updateEvent(CalendarEvent.timed(id: 'e1', title: 'Họp mới', startUtc: y.startUtc!, endUtc: y.endUtc!, tz: y.tz!, revision: y.revision, rrule: y.rrule, location: y.location, reminders: const []));
    await send(a);
    await send(b);
    await send(b);
    await a.pull.pull();
    await b.pull.pull();
    for (final d in [a, b]) {
      final e = (await d.db.events.byId('e1'))!;
      expect((e.title, e.rrule, e.reminders.toString(), e.location), ('Họp mới', null, '[]', 'P1'), reason: d.name);
      expect(await _merged(b), 1);
      final c = await d.db.outbox.counts();
      expect((c.pending, c.conflict, c.rejected), (0, 0, 0), reason: d.name);
    }
  }, skip: skip);

  test('việc: một bên bỏ lời nhắc và bỏ giờ, bên kia đánh dấu xong: tự gộp; cùng đổi tên thì bên gửi sau thắng', () async {
    final (a, b) = await devices();
    await a.tasks.create(DayTask.timed(id: 'k1', title: 'Gọi', dueUtc: DateTime.utc(2026, 12, 22, 8, 30), tz: 'Asia/Ho_Chi_Minh', remindMinutes: 15));
    await send(a);
    await b.pull.pull();
    await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(clearRemind: true, title: 'Tên A').withoutTime('Asia/Ho_Chi_Minh'));
    await b.tasks.update((await b.db.tasks.byId('k1'))!.copyWith(done: true, title: 'Tên B'));
    await send(a);
    await send(b);
    await send(b);
    await a.pull.pull();
    await b.pull.pull();
    for (final d in [a, b]) {
      final k = (await d.db.tasks.byId('k1'))!;
      expect((k.title, k.done, k.remindMinutes, k.hasTime, k.dueDate), ('Tên B', true, null, false, DateTime.utc(2026, 12, 22)), reason: d.name);
      expect(await _merged(b), 1);
      final c = await d.db.outbox.counts();
      expect((c.pending, c.conflict, c.rejected), (0, 0, 0), reason: d.name);
    }
  }, skip: skip);
}

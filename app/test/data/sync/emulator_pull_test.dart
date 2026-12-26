@Tags(['emulator'])
library;

import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device, titles;

/// Hai `AppDatabase` + Firestore Emulator hội tụ qua đẩy (cổng) và kéo (con trỏ phân trang).
void main() {
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'pull${DateTime.now().microsecondsSinceEpoch}_${n++}';

  test('hai máy: A tạo, B kéo (trang nhỏ), B sửa và xóa, A kéo: cùng nội dung', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u, pageSize: 2), b = Device('B', store, uid: u, pageSize: 2);
    final f = await a.folders.create('Dự án', 1);
    final n1 = await a.create('Một', folderId: f.id);
    await a.create('Hai');
    await a.create('Ba');
    await a.sync();
    final r = await b.pull.pull();
    expect(r.applied, 4);
    expect(r.pages, greaterThanOrEqualTo(3), reason: 'phân trang 2 tài liệu mỗi trang');
    expect(await titles(b.db), ['Ba', 'Hai', 'Một']);
    await b.notes.save((await b.notes.load(n1.id)).copyWith(title: 'Một (B sửa)'));
    await b.sync();
    await a.pull.pull();
    expect(await titles(a.db), ['Ba', 'Hai', 'Một (B sửa)']);
    expect((await a.db.notes.byId(n1.id))!.doc.revision, (await b.db.notes.byId(n1.id))!.doc.revision);
    await b.actions.trash(n1.id);
    await b.trash.purge(n1.id);
    await b.sync();
    final r2 = await a.pull.pull();
    expect(r2.removed, 1);
    expect(await titles(a.db), ['Ba', 'Hai']);
  }, skip: skip);

  test('hai máy sửa cùng ghi chú khi ngoại tuyến: máy đẩy sau gặp xung đột thật trên Emulator', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final n1 = await a.create('Gốc');
    await a.sync();
    await b.pull.pull();
    await a.notes.save((await a.notes.load(n1.id)).copyWith(title: 'A'));
    await a.sync();
    await b.notes.save((await b.notes.load(n1.id)).copyWith(title: 'B'));
    final r = await b.sync();
    expect(r.conflicts + r.autoMerged, 1);
  }, skip: skip);

  test('con trỏ đọc lại đúng từ Emulator (micro giây) và kéo lần hai không đọc lại gì', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    await a.create('Một');
    await a.sync();
    await b.pull.pull();
    final r = await b.pull.pull();
    expect((r.applied, r.pages), (0, 0));
  }, skip: skip);


  Future<void> rounds(List<Device> ds) async {
    for (var i = 0; i < 3; i++) {
      for (final d in ds) {
        await d.sync();
        await d.pull.pull();
      }
    }
  }

  test('Emulator: hai máy đổi thuộc tính khác nhau (màu và biểu tượng, thùng rác) và hội tụ', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final n = await a.create('Gốc');
    await rounds([a, b]);
    await a.actions.trash(n.id);
    await b.actions.setStyle(n.id, colorIndex: 6, icon: 'star');
    await rounds([a, b]);
    final x = (await a.db.notes.byId(n.id))!, y = (await b.db.notes.byId(n.id))!;
    expect((x.isTrashed, x.colorIndex, x.icon, x.doc.revision), (y.isTrashed, y.colorIndex, y.icon, y.doc.revision));
    expect((x.isTrashed, x.colorIndex), (true, 6));
  }, skip: skip);

  test('Emulator: hai máy sửa KHÁC khối thì tự gộp, CÙNG khối thì chờ người dùng và không mất chữ', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final n = await a.notes.create(NoteDocument(id: '', title: 'T', blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Hai')]));
    await rounds([a, b]);
    DocBlock blk(String id, String t) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: t);
    await a.notes.save((await a.notes.load(n.id)).copyWith(blocks: [blk('b1', 'Một A'), blk('b2', 'Hai')]));
    await b.notes.save((await b.notes.load(n.id)).copyWith(blocks: [blk('b1', 'Một'), blk('b2', 'Hai B')]));
    await rounds([a, b]);
    expect((await a.db.notes.byId(n.id))!.doc.blocks.map((e) => e.text), ['Một A', 'Hai B']);
    expect((await b.db.notes.byId(n.id))!.doc.blocks.map((e) => e.text), ['Một A', 'Hai B']);
    await a.notes.save((await a.notes.load(n.id)).copyWith(blocks: [blk('b1', 'Một A2'), blk('b2', 'Hai B')]));
    await b.notes.save((await b.notes.load(n.id)).copyWith(blocks: [blk('b1', 'Một B2'), blk('b2', 'Hai B')]));
    await a.sync();
    final r = await b.sync();
    expect(r.conflicts, 1);
    expect((await b.db.notes.byId(n.id))!.doc.blocks.first.text, 'Một B2');
  }, skip: skip);

  test('Emulator: tài liệu bị bỏ qua vì thao tác chờ được kéo lại sau khi người dùng bỏ thao tác đó', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final n = await a.create('Gốc');
    await rounds([a, b]);
    await a.notes.save((await a.notes.load(n.id)).copyWith(title: 'A sửa'));
    await a.sync();
    await b.notes.save((await b.notes.load(n.id)).copyWith(title: 'B sửa'));
    await b.pull.pull();
    expect(await b.db.syncDeferred.all('notes'), [n.id]);
    await b.db.outbox.removeForEntity('note', n.id);
    await b.pull.pull();
    expect((await b.db.notes.byId(n.id))!.doc.title, 'A sửa');
  }, skip: skip);

  test('Emulator: sự kiện — A đổi tiêu đề, B đổi địa điểm: cổng Firestore thật gộp theo trường và hội tụ ở máy chủ', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final e = await a.calendar.createEvent(CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 20, 2), endUtc: DateTime.utc(2026, 12, 20, 3), tz: 'Asia/Ho_Chi_Minh', location: 'Phòng A'));
    await a.sync();
    await b.db.events.upsert(e);
    await a.calendar.updateEvent((await a.db.events.byId('e1'))!.copyWith(title: 'Họp tuần'));
    await b.calendar.updateEvent((await b.db.events.byId('e1'))!.copyWith(location: 'Phòng B'));
    await a.sync();
    expect((await b.sync()).autoMerged, 1);
    await b.sync();
    final server = (await store.get('workspaces/p_$u/events/e1'))!;
    expect((server['title'], server['location']), ('Họp tuần', 'Phòng B'));
    final local = (await b.db.events.byId('e1'))!;
    expect((local.title, local.location, local.revision), ('Họp tuần', 'Phòng B', server['revision']));
  }, skip: skip);

  test('Emulator: việc — A đánh dấu xong, B đổi tiêu đề: cả hai được giữ ở máy chủ', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final t = await a.tasks.create(DayTask.dated(id: 'k1', title: 'Gửi báo cáo', dueDate: DateTime.utc(2026, 12, 21)));
    await a.sync();
    await b.db.tasks.upsert(t);
    await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(done: true));
    await b.tasks.update((await b.db.tasks.byId('k1'))!.copyWith(title: 'Gửi báo cáo quý'));
    await a.sync();
    expect((await b.sync()).autoMerged, 1);
    await b.sync();
    final server = (await store.get('workspaces/p_$u/tasks/k1'))!;
    expect((server['done'], server['title']), (true, 'Gửi báo cáo quý'));
  }, skip: skip);
}

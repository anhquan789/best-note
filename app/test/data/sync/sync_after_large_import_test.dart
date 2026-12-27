import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q357: sau một lượt nhập lớn (hàng nghìn thao tác chờ), đồng bộ phải đẩy hết kể cả khi mạng đứt giữa chừng hay mất phản hồi, không
/// tạo trùng, lần sửa mới không kẹt sau cả hàng đợi, và máy khác kéo về giống hệt.
const _notes = 1500, _events = 700, _tasks = 700;
final _day = DateTime.utc(2026, 12, 20);

/// Cổng thật trên kho trong bộ nhớ, thêm hai kiểu hỏng: mất mạng trước khi gửi, và máy chủ đã ghi nhưng phản hồi không về.
class _Flaky implements RemoteGateway {
  _Flaky(this.real);
  final RemoteGateway real;
  final sent = <OutboxOp>[];
  var online = true;

  /// Cứ mỗi [lose] lượt thì mất phản hồi một lần (0 = không).
  var lose = 0;
  var _n = 0;

  /// Đứt mạng sau chừng này lượt gửi nữa (âm = không).
  var cutAfter = -1;

  @override
  Future<PushResult> push(OutboxOp op) async {
    if (cutAfter == 0) online = false;
    if (cutAfter > 0) cutAfter--;
    if (!online) throw const RemoteUnavailable();
    final result = await real.push(op);
    if (result is PushOk) sent.add(op);
    if (lose > 0 && ++_n % lose == 0) throw const RemoteUnavailable();
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Đếm lượt đọc và ghi tài liệu như Firestore tính tiền (không gồm lượt đọc của Rules).
class _Counting extends InMemoryDocStore {
  var reads = 0, writes = 0;
  @override
  Future<Map<String, Object?>?> get(String path) {
    reads++;
    return super.get(path);
  }

  @override
  Future<void> commit(List<DocWrite> writes) {
    this.writes += writes.length;
    return super.commit(writes);
  }
}

ImportPreview _preview() => ImportPreview(
      folders: const [(name: 'Dự án', colorIndex: 2), (name: 'Trống', colorIndex: 3)],
      tags: const [(name: 'nhập', colorIndex: 1)],
      templates: [const NoteTemplate(id: 'm', name: 'Họp', description: 'mô tả', icon: 'calendar', colorIndex: 4, custom: true, blocks: [TemplateBlock(TemplateBlockKind.heading, 'Đầu')])],
      notes: [
        for (var i = 0; i < _notes; i++)
          ImportNote(sourceId: 's$i', title: 'G $i', colorIndex: i % 4, icon: i.isEven ? 'star' : '', tags: [if (i % 3 == 0) (name: 'nhập', colorIndex: 1)], folder: i % 2 == 0 ? (name: 'Dự án', colorIndex: 2) : null, blocks: [DocBlock(id: 'k', kind: DocBlockKind.task, text: 'việc $i')]),
      ],
      events: [for (var i = 0; i < _events; i++) CalendarEvent.allDay(id: 'e$i', title: 'S $i', startDate: _day, noteId: 's$i')],
      tasks: [for (var i = 0; i < _tasks; i++) DayTask.dated(id: 'v$i', title: 'V $i', dueDate: _day, noteId: 's$i', blockId: 'k')],
      links: [for (var i = 0; i < _events; i++) EventNoteLink(eventId: 'e$i', occurrenceStartUtc: null, noteId: 's$i')],
    );

Future<void> _import(Device d) async {
  var i = 0;
  final importer = NoteImporter(db: d.db, documents: d.notes, actions: d.actions, tags: DriftTagsRepository(d.db, outbox: d.rec), folders: d.folders, calendar: d.calendar, tasks: d.tasks, templates: DriftTemplatesRepository(d.db, outbox: d.rec), eventNotes: DriftEventNotesRepository(d.db, outbox: d.rec), newId: () => 'm${i++}');
  await importer.run(_preview());
}

/// Đẩy tới khi hết hàng đợi; bỏ giờ hẹn lùi giữa các lượt (thay cho việc chờ thật).
Future<int> _drain(Device d) async {
  var passes = 0;
  while ((await d.db.outbox.counts()).pending > 0) {
    expect(++passes, lessThan(3000), reason: 'hàng đợi không vơi');
    final r = await d.sync();
    expect((r.rejected, r.conflicts), (0, 0));
    await d.db.outbox.clearBackoff();
  }
  return passes;
}

Future<List<String>> _shape(AppDatabase d) async {
  final folders = {for (final f in await d.folders.all()) f.id: f.name};
  final tags = {for (final t in await d.tags.all()) t.id: t.name};
  final notes = {for (final n in await d.notes.listActive()) n.id: n};
  return [
    for (final n in notes.values) 'G|${n.doc.title}|${n.doc.blocks.single.text}|${n.colorIndex}|${n.icon}|${folders[n.doc.folderId]}|${[for (final t in n.tagIds) tags[t]]}',
    for (final f in folders.values) 'F|$f',
    for (final t in tags.values) 'T|$t',
    for (final m in await d.templates.all()) 'M|${m.name}|${m.description}|${m.icon}|${m.colorIndex}',
    for (final e in await d.events.all()) 'E|${e.title}|${notes[e.noteId]?.doc.title}',
    for (final t in await d.tasks.all()) 'V|${t.title}|${notes[t.noteId]?.doc.title}',
    for (final l in await d.eventNotes.all()) 'L|${notes[l.noteId]?.doc.title}',
  ]..sort();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  late _Flaky net;
  late Device a;
  setUp(() async {
    store = InMemoryDocStore();
    final real = FirestoreRemoteGateway(store: store, uid: 'u1');
    await real.ensurePersonalWorkspace('Nhà');
    net = _Flaky(real);
    a = Device('A', store, gatewayOverride: net);
  });

  test('đứt mạng giữa chừng và mất phản hồi: chạy tiếp thì lên đủ, không trùng, máy khác kéo về giống hệt', () async {
    await _import(a);
    final total = (await a.db.outbox.counts()).pending;
    expect(total, greaterThan(_notes + _events * 2 + _tasks));

    net.cutAfter = total ~/ 3;
    await a.sync();
    final left = (await a.db.outbox.counts()).pending;
    expect(left, inExclusiveRange(0, total), reason: 'đã lên một phần, phần còn lại vẫn chờ');

    net
      ..online = true
      ..cutAfter = -1
      ..lose = 97;
    await a.db.outbox.clearBackoff();
    await _drain(a);
    expect((await a.db.outbox.counts()).pending, 0);

    final b = Device('B', store);
    await b.pull.pull();
    final want = await _shape(a.db);
    expect(await _shape(b.db), want);
    expect(want.where((s) => s.startsWith('G|')), hasLength(_notes), reason: 'gửi lại không tạo trùng');

    // Kéo về chính máy nhập không đổi gì.
    await a.pull.pull();
    expect(await _shape(a.db), want);
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('sửa và tạo ghi chú giữa lúc hàng đợi còn hàng nghìn thao tác thì lên ngay trong những lượt đầu', () async {
    final mine = await a.create('Của tôi');
    await a.sync();
    net.sent.clear();
    await _import(a);
    await a.notes.save((await a.notes.load(mine.id)).copyWith(title: 'Vừa sửa'));
    final fresh = await a.create('Vừa tạo');
    await _drain(a);
    int at(String id) => net.sent.indexWhere((o) => o.entityId == id);
    expect(at(mine.id), inInclusiveRange(0, 100));
    expect(at(fresh.id), inInclusiveRange(0, 100));
    final firstNote = net.sent.indexWhere((o) => o.entity == 'note' && o.kind == OutboxKind.create && o.entityId != fresh.id);
    for (final kind in ['folder', 'tag']) {
      expect(net.sent.lastIndexWhere((o) => o.entity == kind), lessThan(firstNote), reason: '$kind phải lên trước ghi chú dùng nó');
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('xóa một ghi chú nhập khi nó chưa kịp gửi thì máy chủ kết thúc đúng trạng thái', () async {
    await _import(a);
    final target = (await a.db.notes.listActive()).firstWhere((n) => n.doc.title == 'G ${_notes - 1}');
    await a.actions.trash(target.id);
    await _drain(a);
    final b = Device('B', store);
    await b.pull.pull();
    expect((await b.db.notes.byId(target.id))!.isTrashed, isTrue);
    expect(await b.db.notes.listActive(), hasLength(_notes - 1));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('mỗi mục nhập tốn đúng một lượt ghi, và nhiều nhất một lượt đọc', () async {
    final counting = _Counting();
    final real = FirestoreRemoteGateway(store: counting, uid: 'u1');
    await real.ensurePersonalWorkspace('Nhà');
    final d = Device('A', counting, gatewayOverride: real);
    await _import(d);
    final total = (await d.db.outbox.counts()).pending;
    counting
      ..reads = 0
      ..writes = 0;
    await _drain(d);
    expect(counting.writes, total);
    expect(counting.reads, _notes + _events + _tasks, reason: 'ghi chú, sự kiện, việc đọc một lần để so revision; loại khác không đọc');
  }, timeout: const Timeout(Duration(minutes: 5)));
}

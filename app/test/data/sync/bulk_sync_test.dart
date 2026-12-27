import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q332: nhập hàng loạt khi đang bật đồng bộ: mỗi ghi chú một thao tác, sửa mới không phải xếp hàng sau cả lô, hoàn tác thì không gửi gì.
ImportPreview _preview(int n) => ImportPreview(
      notes: [
        for (var i = 0; i < n; i++)
          ImportNote(sourceId: 's$i', title: 'Nhập $i', colorIndex: 2, icon: 'star', tags: const [(name: 'nhập', colorIndex: 1)], folder: (name: 'Từ tệp', colorIndex: 1), blocks: const [DocBlock(id: 'b', kind: DocBlockKind.task, text: 'việc')]),
      ],
      events: [CalendarEvent.timed(id: 'e', title: 'Họp', startUtc: DateTime.utc(2026, 12, 20, 1), endUtc: DateTime.utc(2026, 12, 20, 2), tz: 'Asia/Tokyo', noteId: 's0')],
      tasks: [DayTask.dated(id: 't', title: 'Việc', dueDate: DateTime.utc(2026, 12, 21), noteId: 's1', blockId: 'b')],
      links: [const EventNoteLink(eventId: 'e', occurrenceStartUtc: null, noteId: 's0')],
    );

NoteImporter _importer(Device d) {
  var i = 0;
  return NoteImporter(db: d.db, documents: d.notes, actions: d.actions, tags: DriftTagsRepository(d.db, outbox: d.rec), folders: d.folders, calendar: d.calendar, tasks: d.tasks, templates: DriftTemplatesRepository(d.db, outbox: d.rec), eventNotes: DriftEventNotesRepository(d.db, outbox: d.rec), newId: () => 'm${i++}');
}

Future<List<OutboxOp>> _queue(AppDatabase db) => db.outbox.byStatus(OutboxStatus.pending);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeRemoteGateway gateway;
  late Device a;
  setUp(() {
    gateway = FakeRemoteGateway();
    a = Device('A', InMemoryDocStore(), gatewayOverride: gateway);
  });

  test('mỗi ghi chú nhập vào chỉ còn một thao tác tạo mang đủ màu, biểu tượng và thẻ', () async {
    await _importer(a).run(_preview(30));
    final notes = [for (final o in await _queue(a.db)) if (o.entity == 'note') o];
    expect(notes, hasLength(30));
    expect(notes.every((o) => o.kind == OutboxKind.create), isTrue);
    expect(notes.every((o) => o.payload.contains('"colorIndex":2') && o.payload.contains('"icon":"star"') && o.payload.contains('"tagIds"')), isTrue);
  });

  test('sửa một ghi chú khác trong lúc hàng đợi còn dài thì lên trong đợt đầu, thư mục và thẻ vẫn đi trước ghi chú', () async {
    final mine = await a.create('Của tôi');
    await a.sync();
    gateway.applied.clear();
    await _importer(a).run(_preview(200));
    await a.notes.save((await a.notes.load(mine.id)).copyWith(title: 'Vừa sửa'));
    await a.sync();
    final at = gateway.applied.indexWhere((o) => o.entityId == mine.id);
    expect(at, lessThan(60), reason: 'không phải chờ hết 200 ghi chú nhập vào (vị trí $at)');
    final firstNote = gateway.applied.indexWhere((o) => o.entity == 'note' && o.kind == OutboxKind.create);
    for (final kind in ['folder', 'tag']) {
      expect(gateway.applied.indexWhere((o) => o.entity == kind), lessThan(firstNote), reason: '$kind phải tới trước ghi chú');
    }
    expect((await _queue(a.db)), isEmpty);
    expect({for (final o in gateway.applied) if (o.entity == 'note') o.entityId}, hasLength(201));
  });

  test('hoàn tác lượt nhập khi chưa gửi thì không gửi gì lên máy chủ', () async {
    final importer = _importer(a);
    await importer.undo(await importer.run(_preview(20)));
    expect([for (final o in await _queue(a.db)) '${o.entity}:${o.kind.name}'], isEmpty);
    await a.sync();
    expect(gateway.applied, isEmpty);
    expect(await a.db.notes.listActive(), isEmpty);
    expect(await a.db.events.all(), isEmpty);
    expect(await a.db.tasks.all(), isEmpty);
    expect(await a.db.folders.all(), isEmpty);
    expect(await a.db.tags.all(), isEmpty);
  });

  test('hoàn tác khi đã gửi một phần: phần đã lên thì gỡ trên máy chủ, phần chưa lên thì không gửi', () async {
    final importer = _importer(a);
    final result = await importer.run(_preview(20));
    gateway.failAfterPushes(8);
    await a.sync();
    final sent = {for (final o in gateway.applied) if (o.entity == 'note') o.entityId};
    expect(sent, isNotEmpty);
    expect(sent.length, lessThan(20));
    await importer.undo(result);
    final later = {for (final o in await _queue(a.db)) if (o.entity == 'note') o.entityId};
    expect(sent.difference(later), isEmpty, reason: 'đã lên máy chủ thì phải gửi việc gỡ');
    expect(await a.db.notes.listActive(), isEmpty);
  });

  test('mất mạng giữa chừng rồi gửi tiếp: không nhân đôi', () async {
    await _importer(a).run(_preview(120));
    gateway.failAfterPushes(70);
    await a.sync();
    expect(await _queue(a.db), isNotEmpty);
    gateway.dropResponseNext(1);
    for (var i = 0; i < 3; i++) {
      await a.db.customStatement('UPDATE outbox SET next_attempt_at = NULL');
      await a.sync();
    }
    expect(await _queue(a.db), isEmpty);
    final ids = [for (final o in gateway.applied) o.opId];
    expect(ids.toSet(), hasLength(ids.length));
    expect([for (final o in gateway.applied) if (o.entity == 'note') o.entityId], hasLength(120));
  });

  test('hoàn tác khi chưa gửi: ghi chú người dùng đã sửa sau khi nhập thì vào thùng rác chứ không mất hẳn', () async {
    final importer = _importer(a);
    final result = await importer.run(_preview(5));
    final id = result.noteIds[2];
    await a.notes.save((await a.notes.load(id)).copyWith(title: 'Tôi viết thêm'));
    expect(await importer.undo(result), 1, reason: 'số ghi chú vào thùng rác, để màn hình nói đúng');
    expect([for (final n in await a.db.notes.listTrashed()) n.doc.title], ['Tôi viết thêm']);
    expect(await a.db.notes.listActive(), isEmpty);
  });
}

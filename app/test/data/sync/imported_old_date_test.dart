import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q353: ghi chú nhập vào mang ngày sửa CŨ hơn lúc nhập. Đồng bộ và thùng rác không được hiểu sai vì điều đó.
final _old = DateTime.utc(2024, 1, 2, 3);

Future<String> _import(Device d) async {
  final importer = NoteImporter(db: d.db, documents: d.notes, actions: d.actions, tags: DriftTagsRepository(d.db, outbox: d.rec), folders: d.folders, calendar: d.calendar, tasks: d.tasks, templates: DriftTemplatesRepository(d.db, outbox: d.rec), eventNotes: DriftEventNotesRepository(d.db, outbox: d.rec), newId: () => '${d.name}-nhap', now: () => DateTime.utc(2026, 12, 16));
  final result = await importer.run(ImportPreview(notes: [
    ImportNote(title: 'Cũ', colorIndex: 2, icon: 'star', pinned: true, updatedAt: _old, tags: const [(name: 'a', colorIndex: 1)], blocks: const [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'một')]),
  ]));
  return result.noteIds.single;
}

Future<List<Object?>> _all(Device d, String id) async {
  final n = (await d.db.notes.byId(id))!;
  return [n.doc.title, n.doc.blocks.map((b) => b.text).join('|'), n.colorIndex, n.icon, n.pinned, n.tagIds, n.isTrashed, n.doc.revision];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  setUp(() => store = InMemoryDocStore());

  test('tiếng vọng và lần kéo lại đầy đủ trên máy nhập không đổi gì ngoài (nhiều nhất) ngày sửa', () async {
    final a = Device('A', store);
    final id = await _import(a);
    final before = await _all(a, id);
    await a.sync();
    await a.pull.pull();
    expect(await _all(a, id), before);
    expect((await a.db.notes.byId(id))!.updatedAt, _old);
    await a.db.syncCursors.clear(); // đặt lại đồng bộ: đọc lại từ đầu
    await a.pull.pull();
    expect(await _all(a, id), before);
    expect((await a.db.notes.byId(id))!.updatedAt, _old, reason: 'cùng revision nên bản trên máy được giữ');
  });

  test('máy khác sửa sau khi nhập thì kéo tăng dần vẫn nhận, dù ngày trên máy này cũ', () async {
    final a = Device('A', store), b = Device('B', store);
    final id = await _import(a);
    await a.sync();
    await a.pull.pull();
    await b.pull.pull();
    await b.notes.save((await b.notes.load(id)).copyWith(title: 'B sửa'));
    await b.sync();
    await a.pull.pull();
    expect((await a.db.notes.byId(id))!.doc.title, 'B sửa');
  });

  test('hai máy sửa hai trường khác nhau của ghi chú nhập thì vẫn tự gộp', () async {
    final a = Device('A', store), b = Device('B', store);
    final id = await _import(a);
    await a.sync();
    await b.pull.pull();
    await b.actions.setStyle(id, colorIndex: 5, icon: 'flag');
    await b.sync();
    await a.notes.save((await a.notes.load(id)).copyWith(title: 'A sửa'));
    await a.sync();
    await a.sync();
    await a.pull.pull();
    final got = (await a.db.notes.byId(id))!;
    expect((got.doc.title, got.colorIndex, got.icon), ('A sửa', 5, 'flag'));
    final counts = await a.db.outbox.counts();
    expect((counts.pending, counts.conflict, counts.rejected), (0, 0, 0));
  });

  test('thùng rác tính hạn từ lúc xóa, không từ ngày sửa cũ', () async {
    final a = Device('A', store);
    final id = await _import(a);
    await a.actions.trash(id);
    expect(await a.trash.purgeExpired(id, DateTime.utc(2026, 12, 17), keepPending: false), isFalse);
    expect(await a.db.notes.byId(id), isNotNull);
  });
}

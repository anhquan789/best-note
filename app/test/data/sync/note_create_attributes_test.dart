import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q279: ghi chú MỚI tạo từ ghi chú có sẵn phải mang màu, biểu tượng, thẻ sang máy khác.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  late Device a, b;
  setUp(() {
    store = InMemoryDocStore();
    a = Device('A', store);
    b = Device('B', store);
  });

  Future<(String, String)> styled() async {
    final tag = await DriftTagsRepository(a.db, outbox: a.rec).create('gấp', 2);
    final n = await a.create('Gốc');
    await a.actions.setStyle(n.id, colorIndex: 3, icon: 'star');
    await a.actions.setTags(n.id, [tag.id]);
    await a.sync();
    return (n.id, tag.id);
  }

  test('nhân bản: máy thứ hai thấy màu, biểu tượng và thẻ', () async {
    final (id, tag) = await styled();
    final copy = await a.actions.duplicate(id);
    await a.sync();
    await b.pull.pull();
    final y = (await b.db.notes.byId(copy))!;
    expect((y.colorIndex, y.icon, y.tagIds.join(',')), (3, 'star', tag));
  });

  test('"giữ thành ghi chú mới" sau khi bị từ chối: màu, biểu tượng và thẻ đi theo', () async {
    final (id, tag) = await styled();
    final doc = (await a.db.notes.byId(id))!.doc;
    await a.notes.save(doc.copyWith(title: 'Sửa bị từ chối'));
    final op = (await a.db.outbox.ready(DateTime.utc(2100))).single;
    await a.db.outbox.markRejected(op.opId, reason: 'permission_denied');
    final fresh = await RejectedResolver(a.db, recorder: a.rec, now: () => DateTime.utc(2026, 12, 26), newId: () => 'moi').keepAsNewNote(op.opId);
    await a.sync();
    await b.pull.pull();
    final y = (await b.db.notes.byId(fresh!))!;
    expect((y.colorIndex, y.icon, y.tagIds.join(',')), (3, 'star', tag));
  });
}

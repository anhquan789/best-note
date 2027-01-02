import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q161: tài liệu bị BỎ QUA vì bản cục bộ còn thao tác chờ không được mất: con trỏ vẫn tiến (không đọc lại cả trang) nhưng tài liệu được ghi nhớ
/// để thử lại; khi thao tác chờ không còn (bị từ chối rồi người dùng bỏ, gộp xong, đã gửi) thì lượt kéo sau áp dụng bản từ xa.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  setUp(() => store = InMemoryDocStore());

  Future<(Device, Device, String)> setUpPair() async {
    final a = Device('A', store), b = Device('B', store);
    final n = await a.create('Gốc');
    await a.sync();
    await b.pull.pull();
    await a.notes.save((await a.notes.load(n.id)).copyWith(title: 'A sửa'));
    await a.sync();
    await b.notes.save((await b.notes.load(n.id)).copyWith(title: 'B sửa'));
    return (a, b, n.id);
  }

  test('bỏ qua vì thao tác chờ: ghi nhớ tài liệu, con trỏ vẫn tiến, lượt sau không đọc lại trang', () async {
    final (_, b, id) = await setUpPair();
    final r = await b.pull.pull();
    expect(r.skipped, 1);
    expect(await b.db.syncDeferred.all('notes'), [id]);
    final cursor = (await b.db.syncCursors.get('notes'))!;
    final r2 = await b.pull.pull();
    expect((r2.pages, r2.applied), (0, 0), reason: 'con trỏ đã qua tài liệu bị bỏ qua nên không đọc lại');
    expect((await b.db.syncCursors.get('notes'))!.docId, cursor.docId);
    expect(await b.db.syncDeferred.all('notes'), [id], reason: 'thao tác chờ còn nên vẫn nhớ, chưa áp dụng');
    expect((await b.db.notes.byId(id))!.doc.title, 'B sửa');
  });

  test('thao tác bị từ chối rồi người dùng bỏ: lượt kéo sau vẫn áp dụng bản từ xa (không mất bản của A)', () async {
    final (_, b, id) = await setUpPair();
    await b.pull.pull();
    final op = (await b.db.outbox.byStatus(OutboxStatus.pending)).single;
    await b.db.outbox.markRejected(op.opId, reason: 'x');
    final still = await b.pull.pull();
    expect(still.applied, 0, reason: 'thao tác bị từ chối vẫn chặn ghi đè (chờ người dùng quyết)');
    await b.db.outbox.markDone(op.opId); // người dùng chọn bỏ thay đổi
    final r = await b.pull.pull();
    expect(r.applied, 1);
    expect((await b.db.notes.byId(id))!.doc.title, 'A sửa');
    expect(await b.db.syncDeferred.all('notes'), isEmpty);
  });

  test('thao tác chờ được tự gộp và gửi xong: danh sách nhớ được dọn và máy này khớp máy chủ', () async {
    final a = Device('A', store), b = Device('B', store);
    final n = await a.create('Gốc');
    await a.sync();
    await b.pull.pull();
    final cur = await b.notes.load(n.id);
    await b.notes.save(cur.copyWith(blocks: [DocBlock(id: 'moi', kind: DocBlockKind.paragraph, text: 'B thêm khối')])); // B sửa khối, A sửa tiêu đề: khác phần nên tự gộp
    await a.notes.save((await a.notes.load(n.id)).copyWith(title: 'A sửa'));
    await a.sync();
    await b.pull.pull(); // bỏ qua vì còn thao tác chờ
    expect(await b.db.syncDeferred.all('notes'), [n.id]);
    await b.sync();
    await b.sync();
    await b.pull.pull();
    expect(await b.db.syncDeferred.all('notes'), isEmpty);
    final local = (await b.db.notes.byId(n.id))!;
    expect((await store.get('workspaces/p_u1/notes/${n.id}'))!['revision'], local.doc.revision);
    expect(local.doc.title, 'A sửa');
  });

  test('tài liệu bị bỏ qua rồi máy chủ xóa hẳn (tombstone): lượt sau xóa bản cục bộ khi hết thao tác chờ', () async {
    final a = Device('A', store), b = Device('B', store);
    final n = await a.create('Sẽ xóa');
    await a.sync();
    await b.pull.pull();
    await b.notes.save((await b.notes.load(n.id)).copyWith(title: 'B sửa'));
    await a.actions.trash(n.id);
    await a.trash.purge(n.id);
    await a.sync();
    await b.pull.pull();
    expect(await b.db.syncDeferred.all('notes'), [n.id]);
    await b.db.outbox.removeForEntity('note', n.id);
    final r = await b.pull.pull();
    expect(r.removed, 1);
    expect(await b.db.notes.byId(n.id), isNull);
    expect(await b.db.syncDeferred.all('notes'), isEmpty);
  });

  test('thư mục cũng được nhớ và thử lại; tài liệu không còn trên máy chủ thì quên', () async {
    final a = Device('A', store), b = Device('B', store);
    final f = await a.folders.create('F', 0);
    await a.sync();
    await b.pull.pull();
    await b.folders.update(f.id, name: 'B đổi tên', colorIndex: 0);
    await a.folders.update(f.id, name: 'A đổi tên', colorIndex: 0);
    await a.sync();
    await b.pull.pull();
    expect(await b.db.syncDeferred.all('folders'), [f.id]);
    await b.db.outbox.removeForEntity('folder', f.id);
    await b.pull.pull();
    expect((await b.db.folders.all()).single.name, 'A đổi tên');
    await b.db.syncDeferred.add('notes', 'ma-khong-ton-tai');
    await b.pull.pull();
    expect(await b.db.syncDeferred.all('notes'), isEmpty, reason: 'tài liệu không còn trên máy chủ thì bỏ khỏi danh sách');
  });

  test('mất mạng khi thử lại tài liệu đã nhớ: giữ nguyên danh sách, lần sau thử lại', () async {
    final (_, b, id) = await setUpPair();
    await b.pull.pull();
    await b.db.outbox.removeForEntity('note', id);
    final flaky = _FailGet(store);
    final b2 = Device('B2', flaky);
    await b2.db.syncDeferred.add('notes', id);
    await expectLater(b2.pull.pull(), throwsA(anything));
    expect(await b2.db.syncDeferred.all('notes'), [id]);
  });
}

class _FailGet extends InMemoryDocStore {
  _FailGet(this._inner);
  final InMemoryDocStore _inner;
  @override
  Future<Map<String, Object?>?> get(String path) async => throw const DocUnavailable();
  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) => _inner.pageByUpdated(collectionPath, after: after, limit: limit);
}

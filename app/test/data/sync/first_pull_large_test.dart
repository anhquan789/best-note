import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart' hide isNull, isNotNull;

import '../../support/big_workspace_store.dart';

/// Q362: máy mới kéo một không gian lớn. Tài liệu mới được ghi theo lô mỗi trang; đứt giữa chừng thì đi tiếp từ con trỏ; danh sách được
/// đọc lại dần trong lúc tải.
class _Calls extends QueryInterceptor {
  var n = 0;
  Future<T> _one<T>(Future<T> Function() f) {
    n++;
    return f();
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runSelect(e, s, a));
  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runInsert(e, s, a));
  @override
  Future<int> runUpdate(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runUpdate(e, s, a));
  @override
  Future<int> runDelete(QueryExecutor e, String s, List<Object?> a) => _one(() => super.runDelete(e, s, a));
  @override
  Future<void> runBatched(QueryExecutor e, BatchedStatements s) => _one(() => super.runBatched(e, s));
}

String _id(String kind, int i) => '$kind-${i.toString().padLeft(6, '0')}';

Map<String, Object?> _noteDoc(int i, {String title = ''}) => {
      'revision': 1,
      'title': title.isEmpty ? 'G $i' : title,
      'folderId': _id('folders', i % 4),
      'tagIds': [_id('tags', i % 6)],
      'colorIndex': i % 3,
      'blocks': [
        {'id': 'b$i', 'kind': 'paragraph', 'text': 'Nội dung $i', 'done': false}
      ],
    };

BigWorkspaceStore _store(int notes, int events, int tasks) => BigWorkspaceStore()
  ..fill('folders', 4, (i) => {'name': 'F$i', 'colorIndex': 1})
  ..fill('tags', 6, (i) => {'name': 't$i', 'colorIndex': 1})
  ..fill('notes', notes, _noteDoc)
  ..fill('events', events, (i) => {'revision': 1, 'title': 'S $i', 'allDay': true, 'startDate': '2026-03-05', 'endDate': '2026-03-05'})
  ..fill('tasks', tasks, (i) => {'revision': 1, 'title': 'V $i', 'done': false, 'dueDate': '2026-03-05'})
  ..fill('eventNotes', notes < events ? notes : events, (i) => {'eventId': _id('events', i), 'occurrenceUtc': null, 'noteId': _id('notes', i)});

(AppDatabase, _Calls) _db() {
  final calls = _Calls();
  final db = AppDatabase(NativeDatabase.memory().interceptWith(calls));
  addTearDown(db.close);
  return (db, calls);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('tài liệu mới được ghi theo lô: số lượt gọi DB không tăng theo từng mục, dữ liệu về đủ', () async {
    final (db, calls) = _db();
    await db.customSelect('SELECT 1').get();
    calls.n = 0;
    final report = await PullEngine(db: db, store: _store(1000, 2000, 500), uid: 'u1').pull();
    expect(calls.n, lessThan(600), reason: 'đã gọi ${calls.n} lượt cho 4.500 tài liệu');
    expect((report.applied, report.skipped), (4 + 6 + 1000 + 2000 + 500 + 1000, 0));
    final notes = await db.notes.listActive();
    expect(notes, hasLength(1000));
    final one = notes.firstWhere((n) => n.doc.title == 'G 7');
    expect([one.doc.folderId, one.tagIds, one.colorIndex, one.doc.blocks.single.text, one.doc.revision], [_id('folders', 3), [_id('tags', 1)], 1, 'Nội dung 7', 1]);
    expect((await db.events.all()).length, 2000);
    expect((await db.tasks.all()).length, 500);
    expect((await db.eventNotes.all()).length, 1000);
  });

  test('trang lẫn tài liệu đặc biệt vẫn xử lý như trước: đang chờ gửi, đã có, đã xóa, hỏng, mã của không gian khác', () async {
    final (db, _) = _db();
    await db.notes.insert(NoteRecord(doc: const NoteDocument(id: 'co', title: 'Bản trên máy', revision: 1, blocks: []), updatedAt: DateTime.utc(2026)));
    await db.notes.insert(NoteRecord(doc: const NoteDocument(id: 'cho', title: 'Đang sửa', revision: 1, blocks: []), updatedAt: DateTime.utc(2026)));
    await OutboxRecorder(db, now: () => DateTime.utc(2026), newOpId: () => 'op').record(entity: 'note', entityId: 'cho', kind: OutboxKind.update, payload: {'title': 'Đang sửa'}, baseRevision: 1);
    await AppDatabase.view(db, 'w_khac').notes.insert(NoteRecord(doc: const NoteDocument(id: 'la', title: 'Của nơi khác', revision: 1, blocks: []), updatedAt: DateTime.utc(2026)));
    final docs = [
      ('co', _noteDoc(1, title: 'Cùng revision')),
      ('cho', {..._noteDoc(2, title: 'Từ máy chủ'), 'revision': 5}),
      ('xoa', {'revision': 3, 'purged': true}),
      ('hong', {'revision': 'x', 'title': 'Hỏng'}),
      ('la', _noteDoc(3, title: 'Trùng mã')),
      ('moi', _noteDoc(4, title: 'Mới')),
      ('rac', {..._noteDoc(5, title: 'Trong thùng rác'), 'trashedAt': DateTime.utc(2026, 2), 'deletedBy': 'u2'}),
    ];
    final store = BigWorkspaceStore()..fill('notes', docs.length, (i) => docs[i].$2, id: (i) => docs[i].$1);
    final report = await PullEngine(db: db, store: store, uid: 'u1').pull();
    expect([for (final n in await db.notes.listActive()) n.doc.title]..sort(), ['Bản trên máy', 'Mới', 'Đang sửa']);
    expect([for (final n in await db.notes.listTrashed()) (n.doc.title, n.deletedBy)], [('Trong thùng rác', 'u2')]);
    expect((report.applied, report.skipped), (2, 3), reason: 'đang chờ, hỏng và trùng mã bị bỏ qua');
    expect(await db.syncDeferred.all('notes'), ['cho']);
    expect((await AppDatabase.view(db, 'w_khac').notes.byId('la'))!.doc.title, 'Của nơi khác');
  });

  test('hai tài liệu cùng khóa tờ họp trong một trang: bản sửa sau thắng, như khi ghi từng mục', () async {
    final (db, _) = _db();
    final store = _store(3, 2, 0);
    store.collections['workspaces/p_u1/eventNotes'] = [];
    store
      ..fill('eventNotes', 2, (i) => {'eventId': _id('events', 0), 'occurrenceUtc': null, 'noteId': _id('notes', i)})
      // Bản sau là "đã gỡ": tờ họp không được sống lại.
      ..fill('eventNotes', 1, (_) => {'eventId': _id('events', 1), 'occurrenceUtc': null, 'noteId': _id('notes', 2)})
      ..fill('eventNotes', 1, (_) => {'eventId': _id('events', 1), 'occurrenceUtc': null, 'noteId': '', 'purged': true});
    await PullEngine(db: db, store: store, uid: 'u1').pull();
    expect([for (final l in await db.eventNotes.all()) (l.eventId, l.noteId)], [(_id('events', 0), _id('notes', 1))]);
  });

  test('đứt giữa chừng thì lần sau đi tiếp từ con trỏ, không đọc lại phần đã về', () async {
    final (db, _) = _db();
    final store = _store(1000, 0, 0)..failAtPage = 5; // thư mục, thẻ, rồi ghi chú: đứt ở trang ghi chú thứ ba
    await expectLater(PullEngine(db: db, store: store, uid: 'u1').pull(), throwsA(isA<RemoteUnavailable>()));
    expect((await db.notes.listActive()).length, 400);
    store
      ..failAtPage = 0
      ..reads = 0;
    await PullEngine(db: db, store: store, uid: 'u1').pull();
    expect((await db.notes.listActive()).length, 1000);
    expect(store.reads, 600);
  });

  test('trong lúc kéo, báo để danh sách đọc lại ở các mốc tăng gấp đôi (không đọc lại sau từng trang)', () async {
    final (db, _) = _db();
    final seen = <int>[];
    await PullEngine(db: db, store: _store(3000, 0, 0), uid: 'u1', onData: () async => seen.add((await db.notes.listActive()).length)).pull();
    expect(seen.first, lessThanOrEqualTo(200));
    expect(seen.length, inInclusiveRange(3, 7));
    expect(seen, [...seen]..sort());
  });
}

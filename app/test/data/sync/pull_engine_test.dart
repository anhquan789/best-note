
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Một "máy": DB riêng + outbox + cổng đẩy + bộ kéo, cùng nói chuyện với MỘT kho từ xa dùng chung.
class Device {
  Device(this.name, this.store, {this.pageSize = 200, this.uid = 'u1', bool Function(String, String)? excluded, RemoteGateway? gatewayOverride}) {
    db = memoryDb();
    var n = 0;
    rec = OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 16), newOpId: () => '$name-op${n++}');
    var ids = 0;
    notes = DriftNoteDocumentsRepository(db, now: () => DateTime.utc(2026, 12, 16), actorId: () => 'u1', newId: () => '$name-n${ids++}', outbox: rec);
    actions = DriftNoteActionsRepository(db, newId: () => '$name-c${ids++}', now: () => DateTime.utc(2026, 12, 16), actorId: () => 'u1', outbox: rec);
    trash = DriftTrashRepository(db, now: () => DateTime.utc(2026, 12, 16), actorId: () => 'u1', outbox: rec);
    folders = DriftFoldersRepository(db, now: () => DateTime.utc(2026, 12, 16), actorId: () => 'u1', newId: () => '$name-f${ids++}', outbox: rec);
    gateway = gatewayOverride ?? FirestoreRemoteGateway(store: store, uid: uid, isSyncExcluded: excluded);
    calendar = DriftCalendarRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    tasks = DriftTasksRepository(db, timeZone: () => 'Asia/Ho_Chi_Minh', outbox: rec);
    conflicts = ConflictResolver(db, recorder: rec, now: () => DateTime.utc(2026, 12, 16, 9));
    fieldConflicts = FieldConflictResolver(db, recorder: rec, now: () => DateTime.utc(2026, 12, 16, 9));
    push = SyncEngine(db: db, gateway: gateway, now: () => DateTime.utc(2026, 12, 16, 9), jitter: () => 0.5, autoMerge: (id) async => await conflicts.tryAutoMerge(id) || await fieldConflicts.tryAutoMerge(id));
    pull = PullEngine(db: db, store: store, uid: uid, pageSize: pageSize, isSyncExcluded: excluded);
  }
  final String name;
  final String uid;
  final DocStore store;
  final int pageSize;
  late final AppDatabase db;
  late final OutboxRecorder rec;
  late final DriftNoteDocumentsRepository notes;
  late final DriftNoteActionsRepository actions;
  late final DriftTrashRepository trash;
  late final DriftFoldersRepository folders;
  late final RemoteGateway gateway;
  late final DriftCalendarRepository calendar;
  late final DriftTasksRepository tasks;
  late final ConflictResolver conflicts;
  late final FieldConflictResolver fieldConflicts;
  late final SyncEngine push;
  late final PullEngine pull;

  Future<NoteDocument> create(String title, {String folderId = '', String text = 'Nội dung'}) =>
      notes.create(NoteDocument(id: '', title: title, folderId: folderId, blocks: [DocBlock(id: '$name-b-$title', kind: DocBlockKind.paragraph, text: text)]));

  Future<SyncReport> sync() => push.syncOnce();
}

Future<List<String>> titles(AppDatabase db) async => [for (final n in await db.notes.listActive()) n.doc.title]..sort();

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // mỗi "máy" trong test là một DB bộ nhớ riêng
  late InMemoryDocStore store;
  setUp(() => store = InMemoryDocStore());

  group('kéo lần đầu', () {
    test('máy mới kéo về đủ ghi chú và thư mục của máy kia: nội dung, thư mục, thẻ/màu/biểu tượng, revision từ xa', () async {
      final a = Device('A', store), b = Device('B', store);
      final f = await a.folders.create('Dự án', 3);
      final n = await a.create('Họp tuần', folderId: f.id, text: 'Chốt ngân sách');
      await a.actions.setStyle(n.id, colorIndex: 2, icon: 'star');
      final n2 = await a.create('Việc nhà');
      await a.notes.save(n2.copyWith(title: 'Việc nhà (sửa)'));
      await a.sync();
      final r = await b.pull.pull();
      expect(r.applied, 3, reason: '1 thư mục + 2 ghi chú');
      expect(await titles(b.db), ['Họp tuần', 'Việc nhà (sửa)']);
      final got = (await b.db.notes.byId(n.id))!;
      expect((got.doc.folderId, got.colorIndex, got.icon, got.doc.blocks.single.text), (f.id, 2, 'star', 'Chốt ngân sách'));
      expect(got.doc.revision, (await a.db.notes.byId(n.id))!.doc.revision, reason: 'revision lấy từ xa, bằng máy A');
      expect((await b.db.notes.byId(n2.id))!.doc.revision, (await a.db.notes.byId(n2.id))!.doc.revision);
      final fl = (await b.db.folders.all()).single;
      expect((fl.name, fl.colorIndex), ('Dự án', 3));
    });

    test('ghi chú đã vào thùng rác bên kia vào thùng rác ở máy này; khôi phục cũng đồng bộ', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Bỏ');
      await a.actions.trash(n.id);
      await a.sync();
      await b.pull.pull();
      expect((await b.db.notes.byId(n.id))!.isTrashed, true);
      await a.trash.restore(n.id);
      await a.sync();
      await b.pull.pull();
      expect((await b.db.notes.byId(n.id))!.isTrashed, false);
    });

    test('kéo lần hai không có gì mới: không áp dụng gì, con trỏ giữ nguyên', () async {
      final a = Device('A', store), b = Device('B', store);
      await a.create('Một');
      await a.sync();
      await b.pull.pull();
      final cursor = (await b.db.syncCursors.get('notes'))!;
      final r = await b.pull.pull();
      expect((r.applied, r.pages), (0, 0));
      expect((await b.db.syncCursors.get('notes'))!.docId, cursor.docId);
    });

    test('thay đổi mới ở máy kia được kéo tiếp theo con trỏ, chỉ đúng phần thay đổi', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Một');
      await a.create('Hai');
      await a.sync();
      await b.pull.pull();
      await a.notes.save(n.copyWith(title: 'Một (sửa)'));
      await a.sync();
      final r = await b.pull.pull();
      expect(r.applied, 1);
      expect(await titles(b.db), ['Hai', 'Một (sửa)']);
    });
  });

  group('phân trang và mất mạng', () {
    test('450 ghi chú, trang 200: ba trang, mỗi trang một giao dịch, con trỏ lưu sau mỗi trang', () async {
      final a = Device('A', store);
      for (var i = 0; i < 450; i++) {
        await store.commit([DocWrite.set('workspaces/p_u1/notes/n$i', _remoteNote('n$i', 'Ghi chú $i'))]);
      }
      final b = Device('B', store);
      final r = await b.pull.pull();
      expect((r.pages, r.applied), (3, 450));
      expect((await b.db.notes.listActive()).length, 450);
      expect(a.name, 'A');
    });

    test('mất mạng giữa trang: các trang đã xong được giữ, lần sau tiếp tục từ con trỏ (không kéo lại trang đầu)', () async {
      for (var i = 0; i < 25; i++) {
        await store.commit([DocWrite.set('workspaces/p_u1/notes/n${i.toString().padLeft(2, '0')}', _remoteNote('n$i', 'Ghi chú $i'))]);
      }
      final flaky = _FlakyStore(store, failOnPage: 2);
      final b = Device('B', flaky, pageSize: 10);
      await expectLater(b.pull.pull(), throwsA(isA<RemoteUnavailable>()));
      expect((await b.db.notes.listActive()).length, 10, reason: 'trang 1 đã áp dụng trọn vẹn, trang 2 chưa gì');
      final saved = (await b.db.syncCursors.get('notes'))!;
      expect(saved.docId, 'n09');
      flaky.failOnPage = null;
      flaky.pagesServed = 0;
      final r = await b.pull.pull();
      expect(r.applied, 15, reason: 'chỉ kéo phần còn lại');
      expect(flaky.firstDocOfFirstPageAfterResume, 'n10', reason: 'tiếp tục SAU con trỏ, không đọc lại trang đầu');
      expect((await b.db.notes.listActive()).length, 25);
    });

    test('một tài liệu hỏng giữa trang không làm hỏng cả trang: bỏ qua tài liệu đó, đếm vào skipped, con trỏ vẫn tiến', () async {
      await store.commit([
        DocWrite.set('workspaces/p_u1/notes/n1', _remoteNote('n1', 'Tốt 1')),
        DocWrite.set('workspaces/p_u1/notes/n2', {'updatedAt': serverTimestamp, 'revision': 'sai', 'title': 5}),
        DocWrite.set('workspaces/p_u1/notes/n3', _remoteNote('n3', 'Tốt 3')),
      ]);
      final b = Device('B', store);
      final r = await b.pull.pull();
      expect((r.applied, r.skipped), (2, 1));
      expect(await titles(b.db), ['Tốt 1', 'Tốt 3']);
      expect((await b.db.syncCursors.get('notes'))!.docId, 'n3');
    });
  });

  group('không ghi đè việc đang chờ', () {
    test('ghi chú còn thao tác chờ trong outbox: giữ bản cục bộ; đẩy lên thì CAS ra xung đột (đi đường gộp có sẵn)', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Gốc');
      await a.sync();
      await b.pull.pull();
      // A sửa và đẩy; B sửa ngoại tuyến (thao tác chờ).
      await a.notes.save((await a.notes.load(n.id)).copyWith(title: 'Bản của A'));
      await a.sync();
      await b.notes.save((await b.notes.load(n.id)).copyWith(title: 'Bản của B'));
      final r = await b.pull.pull();
      expect(r.skipped, 1, reason: 'ghi chú có thao tác chờ không bị ghi đè');
      expect((await b.db.notes.byId(n.id))!.doc.title, 'Bản của B');
      final pushed = await b.sync();
      expect(pushed.conflicts + pushed.autoMerged, 1, reason: 'CAS quyết định: bản của A đã tăng revision');
    });

    test('thao tác đang xung đột/bị từ chối cũng chặn ghi đè', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Gốc');
      await a.sync();
      await b.pull.pull();
      await b.notes.save((await b.notes.load(n.id)).copyWith(title: 'B sửa'));
      await b.db.outbox.markRejected((await b.db.outbox.byStatus(OutboxStatus.pending)).single.opId, reason: 'x');
      await a.notes.save((await a.notes.load(n.id)).copyWith(title: 'A sửa'));
      await a.sync();
      await b.pull.pull();
      expect((await b.db.notes.byId(n.id))!.doc.title, 'B sửa');
    });
  });

  group('xóa', () {
    test('tombstone của ghi chú xóa hẳn bản cục bộ', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Sẽ xóa');
      await a.sync();
      await b.pull.pull();
      await a.actions.trash(n.id);
      await a.trash.purge(n.id);
      await a.sync();
      final r = await b.pull.pull();
      expect(r.removed, 1);
      expect(await b.db.notes.byId(n.id), isNull);
    });

    test('tombstone kéo về cũng gỡ bình luận đã lưu của ghi chú (Q216)', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Có bình luận');
      await a.sync();
      await b.pull.pull();
      await b.db.comments.put(n.id, 'c1', {'body': 'riêng tư', 'at': DateTime.utc(2026, 12, 16)});
      await a.actions.trash(n.id);
      await a.trash.purge(n.id);
      await a.sync();
      await b.pull.pull();
      expect(await b.db.notes.byId(n.id), isNull);
      expect(await b.db.comments.load(n.id), isEmpty);
    });

    test('tombstone của ghi chú chưa từng có ở máy này: không tạo gì', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Tạo rồi xóa');
      await a.sync();
      await a.actions.trash(n.id);
      await a.trash.purge(n.id);
      await a.sync();
      await b.pull.pull();
      expect(await b.db.notes.byId(n.id), isNull);
    });

    test('thư mục xóa bên kia: thư mục mất, ghi chú trong đó về "không thư mục"', () async {
      final a = Device('A', store), b = Device('B', store);
      final f = await a.folders.create('Tạm', 0);
      final n = await a.create('Trong thư mục', folderId: f.id);
      await a.sync();
      await b.pull.pull();
      expect((await b.db.notes.byId(n.id))!.doc.folderId, f.id);
      await a.folders.delete(f.id, notesToTrash: false);
      await a.sync();
      await b.pull.pull();
      expect(await b.db.folders.all(), isEmpty);
      expect((await b.db.notes.byId(n.id))!.doc.folderId, '');
    });
  });

  group('an toàn dữ liệu', () {
    test('tiếng vọng của chính mình: máy A kéo lại thứ mình vừa đẩy, không đổi gì', () async {
      final a = Device('A', store);
      final n = await a.create('Của tôi');
      await a.notes.save(n.copyWith(title: 'Của tôi 2'));
      await a.sync();
      final before = (await a.db.notes.byId(n.id))!;
      await a.pull.pull();
      final after = (await a.db.notes.byId(n.id))!;
      expect((after.doc.title, after.doc.revision, after.doc.blocks.length), (before.doc.title, before.doc.revision, before.doc.blocks.length));
      expect(after.pinned, before.pinned);
    });

    test('ghim là thuộc tính của riêng máy này: kéo về không xóa ghim cục bộ', () async {
      final a = Device('A', store), b = Device('B', store);
      final n = await a.create('Ghim');
      await a.sync();
      await b.pull.pull();
      await b.db.notes.setPinned(n.id, true);
      await a.notes.save((await a.notes.load(n.id)).copyWith(title: 'Ghim (sửa)'));
      await a.sync();
      await b.pull.pull();
      final got = (await b.db.notes.byId(n.id))!;
      expect((got.doc.title, got.pinned), ('Ghim (sửa)', true));
    });

    test('ghi chú khóa (loại khỏi đồng bộ) không bị ghi đè bởi bản từ xa trùng mã', () async {
      await store.commit([DocWrite.set('workspaces/p_u1/notes/khoa', _remoteNote('khoa', 'Bản từ xa'))]);
      final b = Device('B', store, excluded: (e, id) => e == 'note' && id == 'khoa');
      await b.db.notes.upsert(note('khoa', title: 'Riêng tư'));
      final r = await b.pull.pull();
      expect(r.skipped, 1);
      expect((await b.db.notes.byId('khoa'))!.doc.title, 'Riêng tư');
    });

    test('thẻ chưa có ở máy này và thư mục chưa kéo không làm hỏng khóa ngoài', () async {
      await store.commit([DocWrite.set('workspaces/p_u1/notes/n1', {..._remoteNote('n1', 'X'), 'folderId': 'chua-co', 'tagIds': ['chua-co-the']})]);
      final b = Device('B', store);
      final r = await b.pull.pull();
      expect(r.applied, 1);
      final got = (await b.db.notes.byId('n1'))!;
      expect(got.doc.folderId, '');
      expect(got.tagIds, isEmpty);
      expect(await b.db.raw('pragma foreign_key_check'), isEmpty);
    });

    test('thứ tự: thư mục kéo trước ghi chú, nên ghi chú giữ được thư mục của nó', () async {
      final a = Device('A', store), b = Device('B', store, pageSize: 1);
      final f = await a.folders.create('F', 0);
      await a.create('N', folderId: f.id);
      await a.sync();
      await b.pull.pull();
      expect((await b.db.notes.listActive()).single.doc.folderId, f.id);
    });
  });

  group('hai máy hội tụ', () {
    test('tạo, sửa, đổi thư mục, thùng rác, xóa hẳn ở hai máy xen kẽ: sau vài vòng đẩy + kéo hai DB giống hệt', () async {
      final a = Device('A', store), b = Device('B', store);
      Future<void> round() async {
        for (final d in [a, b, a, b]) {
          await d.sync();
          await d.pull.pull();
        }
      }

      final fa = await a.folders.create('Từ A', 1);
      final na1 = await a.create('A1', folderId: fa.id);
      final na2 = await a.create('A2');
      await round();
      final nb1 = await b.create('B1');
      await b.notes.save((await b.notes.load(na1.id)).copyWith(title: 'A1 do B sửa'));
      await b.actions.trash(na2.id);
      await round();
      await a.actions.setTags(na1.id, const []);
      await a.notes.save((await a.notes.load(nb1.id)).copyWith(title: 'B1 do A sửa'));
      await a.trash.restore(na2.id);
      await round();
      await b.actions.trash(nb1.id);
      await b.trash.purge(nb1.id);
      await round();
      Future<List<String>> shape(Device d) async => [for (final n in await d.db.notes.listActive()) '${n.id}|${n.doc.title}|${n.doc.folderId}|${n.doc.revision}|${n.isTrashed}']..sort();
      expect(await shape(a), await shape(b));
      expect((await shape(a)).length, 2);
      expect((await a.db.folders.all()).map((f) => f.name), (await b.db.folders.all()).map((f) => f.name));
    });
  });

  test('kéo lần đầu 5.000 ghi chú: đúng số lượng, 25 trang, trong ngân sách (đo thật, in ra)', () async {
    final writes = [for (var i = 0; i < 5000; i++) DocWrite.set('workspaces/p_u1/notes/n${i.toString().padLeft(4, '0')}', _remoteNote('n$i', 'Kế hoạch số $i'))];
    for (var i = 0; i < writes.length; i += 500) {
      await store.commit(writes.sublist(i, i + 500));
    }
    final b = Device('B', store);
    final sw = Stopwatch()..start();
    final r = await b.pull.pull();
    sw.stop();
    // ignore: avoid_print
    print('pull 5000 ghi chú: ${sw.elapsedMilliseconds} ms (${r.pages} trang)');
    expect((r.pages, r.applied), (25, 5000));
    expect((await b.db.notes.listActive()).length, 5000);
    expect(sw.elapsed, lessThan(const Duration(seconds: 30)), reason: 'ngân sách rộng cho CI chậm; số đo thật ghi ở README');
  });
}

Map<String, Object?> _remoteNote(String id, String title) => {
      'title': title,
      'folderId': '',
      'blocks': [
        {'id': '$id-b', 'kind': 'paragraph', 'text': 'Nội dung của $title', 'done': false},
      ],
      'format': 'blocksV1',
      'revision': 1,
      'lastBumps': 1,
      'opIds': ['seed-$id'],
      'updatedAt': serverTimestamp,
      'updatedBy': 'u1',
      'purged': false,
      'trashedAt': null,
    };

/// Kho bọc: ném [DocUnavailable] ở trang thứ [failOnPage], và nhớ tài liệu đầu của trang đầu tiên sau khi hồi phục.
class _FlakyStore implements DocStore {
  _FlakyStore(this._inner, {this.failOnPage});
  final DocStore _inner;
  int? failOnPage;
  int pagesServed = 0;
  String? firstDocOfFirstPageAfterResume;

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    if (collectionPath.endsWith('/notes')) {
      pagesServed++;
      if (failOnPage != null && pagesServed == failOnPage) throw const DocUnavailable();
    }
    final page = await _inner.pageByUpdated(collectionPath, after: after, limit: limit);
    if (collectionPath.endsWith('/notes') && failOnPage == null && pagesServed == 1 && page.isNotEmpty) firstDocOfFirstPageAfterResume = page.first.id;
    return page;
  }

  @override
  Future<Map<String, Object?>?> get(String path) => _inner.get(path);
  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) => _inner.where(collectionPath, field, isEqualTo);
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => _inner.list(collectionPath, limit: limit);
  @override
  Future<void> commit(List<DocWrite> writes) => _inner.commit(writes);
  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) => _inner.runTransaction(body);
}

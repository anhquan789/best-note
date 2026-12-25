import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const w = 'w1';
const block = DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Chốt màu thương hiệu');
const root = 'workspaces/$w/notes/n1/comments';

/// Kho dùng chung của mọi "máy", bật tắt mạng và quyền ghi.
class _Store extends InMemoryDocStore {
  bool offline = false, deny = false;
  void _check() {
    if (offline) throw const DocUnavailable();
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    _check();
    return super.get(path);
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    _check();
    return super.list(collectionPath, limit: limit);
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    _check();
    if (deny) throw const DocPermissionDenied();
    return super.commit(writes);
  }
}

/// Một người trên một máy: DB riêng, hàng đợi riêng, kho chung.
class _Device {
  _Device(this.uid, this.store, {bool Function(String noteId)? locked}) {
    db = AppDatabase(NativeDatabase.memory(), workspaceId: w);
    addTearDown(db.close);
    repo = CloudCommentsRepository(store: store, wid: w, uid: uid, db: db, isNoteExcluded: locked, outbox: OutboxRecorder(db, now: () => DateTime.utc(2026, 5, 1, 9, _ops), newOpId: () => '$uid-op${++_ops}'));
  }
  final String uid;
  final _Store store;
  late final AppDatabase db;
  late final CloudCommentsRepository repo;
  int _ops = 0;

  int _pushes = 0;
  // Mỗi lượt cách nhau một giờ, để thao tác đang lùi thời gian thử lại đã tới hạn.
  Future<SyncReport> push() {
    final at = DateTime.utc(2027, 1, 1, ++_pushes);
    return SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: store, uid: uid, workspaceIdOverride: w), now: () => at, jitter: () => 0.5).syncOnce();
  }
  Future<List<OutboxOp>> pending() => db.outbox.byStatus(OutboxStatus.pending);
  Future<List<CommentThread>> load() => repo.load('n1');
}

var _n = 0;
CommentThread _thread(String uid, String body, {DocBlock on = block}) {
  final id = 't${++_n}';
  return newThread(noteId: 'n1', block: on, threadId: id, commentId: id, authorId: uid, body: body, now: DateTime.utc(2026, 5, 1, 8))!;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late _Store store;
  setUp(() => store = _Store());

  test('lưu luồng mới: thấy ngay trên máy mình, xếp một thao tác, gửi lên thành một tài liệu', () async {
    final a = _Device('e1', store);
    await a.load();
    final t = _thread('e1', 'Màu này ổn');
    await a.repo.save(t);
    expect((await a.load()).single.comments.single.body, 'Màu này ổn');
    expect((await a.pending()).single.entity, 'comment');
    expect((await a.push()).pushed, 1);
    final doc = (await store.get('$root/${t.id}'))!;
    expect((doc['by'], doc['threadId'], doc['blockId'], doc['quote'], doc['body']), ('e1', t.id, 'b1', 'Chốt màu thương hiệu', 'Màu này ổn'));
    expect(doc['at'], isA<DateTime>());
    expect(doc.keys.toSet(), {'threadId', 'blockId', 'quote', 'by', 'body', 'at'}, reason: 'đúng bộ trường Rules cho phép khi tạo');
    expect((await a.load()).single.comments, hasLength(1), reason: 'không nhân đôi sau khi gửi');
  });

  test('hai người thấy bình luận và trả lời của nhau', () async {
    final a = _Device('e1', store), b = _Device('c1', store);
    final t = _thread('e1', 'Ai duyệt?');
    await a.load();
    await a.repo.save(t);
    await a.push();
    final seen = (await b.load()).single;
    expect((seen.id, seen.blockId, seen.comments.single.authorId), (t.id, 'b1', 'e1'));
    await b.repo.save(addReply(seen, commentId: 'r1', authorId: 'c1', body: 'Tôi duyệt', now: DateTime.utc(2026, 5, 2))!);
    await b.push();
    expect((await a.load()).single.comments.map((c) => c.body), ['Ai duyệt?', 'Tôi duyệt']);
  });

  test('ngoại tuyến: vẫn đọc bản đã tải và bình luận được; có mạng thì gửi, không mất chữ', () async {
    final a = _Device('e1', store), b = _Device('c1', store);
    final t = _thread('e1', 'Có sẵn');
    await a.load();
    await a.repo.save(t);
    await a.push();
    final seen = (await b.load()).single;
    store.offline = true;
    await b.repo.save(addReply(seen, commentId: 'r2', authorId: 'c1', body: 'Viết lúc mất mạng', now: DateTime.utc(2026, 5, 2))!);
    expect((await b.load()).single.comments.map((c) => c.body), ['Có sẵn', 'Viết lúc mất mạng']);
    expect((await b.push()).stoppedOffline, isTrue);
    expect(await b.pending(), hasLength(1));
    store.offline = false;
    expect((await b.push()).pushed, 1);
    expect((await store.get('$root/r2'))!['body'], 'Viết lúc mất mạng');
  });

  test('chưa từng tải mà mất mạng: vẫn thêm được và thấy lời của mình', () async {
    final a = _Device('e1', store);
    store.offline = true;
    expect(await a.load(), isEmpty);
    await a.repo.save(_thread('e1', 'Ghi trên máy bay'));
    expect((await a.load()).single.comments.single.body, 'Ghi trên máy bay');
  });

  test('sửa, đã xử lý, gắn lại, xóa mềm: mỗi việc một thao tác riêng (không gộp, vì Rules cấm trộn)', () async {
    final a = _Device('e1', store);
    final t = _thread('e1', 'Bản đầu');
    await a.load();
    await a.repo.save(t);
    var cur = editComment(t, t.id, 'Bản sửa', now: DateTime.utc(2026, 5, 2))!;
    await a.repo.save(cur);
    cur = setResolved(cur, true, by: 'e1', now: DateTime.utc(2026, 5, 3));
    await a.repo.save(cur);
    cur = reattach(cur, const DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Đoạn khác'));
    await a.repo.save(cur);
    cur = deleteComment(cur, t.id)!;
    await a.repo.save(cur);
    expect(await a.pending(), hasLength(5));
    expect((await a.push()).pushed, 5);
    final doc = (await store.get('$root/${t.id}'))!;
    expect((doc['body'], doc['deleted'], doc['resolvedBy'], doc['blockId'], doc['quote']), ('', true, 'e1', 'b2', 'Đoạn khác'));
    expect(doc['resolvedAt'], isA<DateTime>());
    final back = (await a.load()).single;
    expect((back.resolved, back.blockId, back.comments.single.deleted), (true, 'b2', true));
    await a.repo.save(setResolved(back, false, by: 'e1', now: DateTime.utc(2026, 5, 4)));
    await a.push();
    expect((await store.get('$root/${t.id}'))!['resolvedBy'], isNull);
    expect((await a.load()).single.resolved, isFalse);
  });

  test('lưu lại không đổi gì thì không xếp thao tác', () async {
    final a = _Device('e1', store);
    final t = _thread('e1', 'x');
    await a.load();
    await a.repo.save(t);
    await a.repo.save(t);
    expect(await a.pending(), hasLength(1));
  });

  test('máy chủ từ chối (mất quyền): thao tác ở lại là "bị từ chối", còn nguyên chữ', () async {
    final a = _Device('c1', store);
    await a.load();
    await a.repo.save(_thread('c1', 'Chữ không được mất'));
    store.deny = true;
    expect((await a.push()).rejected, 1);
    expect((await a.db.outbox.byStatus(OutboxStatus.rejected)).single.payload, contains('Chữ không được mất'));
  });

  test('gửi lại lời đã lên rồi (mất phản hồi): coi là xong, không báo bị từ chối', () async {
    final a = _Device('e1', store);
    final t = _thread('e1', 'Một lần thôi');
    await a.load();
    await a.repo.save(t);
    await store.commit([DocWrite.set('$root/${t.id}', {'threadId': t.id, 'blockId': 'b1', 'quote': 'Chốt màu thương hiệu', 'by': 'e1', 'body': 'Một lần thôi', 'at': serverTimestamp}, merge: false)]);
    store.deny = true; // Rules: tạo đè lên tài liệu đã có là "sửa" không hợp lệ
    expect((await a.push()).pushed, 1);
  });

  test('khối bị xóa thì luồng thành mồ côi', () async {
    final a = _Device('e1', store);
    await a.load();
    await a.repo.save(_thread('e1', 'x'));
    await a.push();
    expect(groupThreads(await a.load(), const []).orphans, hasLength(1));
  });

  test('ghi chú đang khóa: không hỗ trợ bình luận (trích đoạn không rời máy)', () async {
    final a = _Device('e1', store, locked: (id) => id == 'n1');
    await expectLater(a.load(), throwsA(isA<CommentException>().having((e) => e.error, 'error', CommentError.unavailable)));
    await expectLater(a.repo.save(_thread('e1', 'x')), throwsA(isA<CommentException>()));
    expect(await a.pending(), isEmpty);
  });

  test('khóa ghi chú khi bình luận còn chờ gửi: không gửi trích đoạn lên, lời vẫn còn ở mục bị từ chối', () async {
    final a = _Device('e1', store);
    final t = _thread('e1', 'Viết lúc mất mạng');
    await a.repo.save(t);
    final gateway = FirestoreRemoteGateway(store: store, uid: 'e1', workspaceIdOverride: w, isSyncExcluded: (entity, id) => entity == 'note' && id == 'n1');
    await SyncEngine(db: a.db, gateway: gateway, now: () => DateTime.utc(2027), jitter: () => 0.5).syncOnce();
    expect(await store.get('$root/${t.id}'), isNull);
    final rejected = (await a.db.outbox.byStatus(OutboxStatus.rejected)).single;
    expect((rejected.entityId, rejected.lastError), (t.id, 'note_locked'));
  });

  test('tài liệu hỏng trên máy chủ bị bỏ qua, không làm sập danh sách', () async {
    await store.commit([DocWrite.set('$root/la', {'body': 3}, merge: false), DocWrite.set('$root/mocoi', {'threadId': 'khong-co', 'by': 'x', 'body': 'trả lời mồ côi', 'blockId': 'b1', 'quote': '', 'at': serverTimestamp}, merge: false)]);
    final a = _Device('e1', store);
    expect(await a.load(), isEmpty);
  });
}

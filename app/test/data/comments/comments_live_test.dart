import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const w = 'w1';
const root = 'workspaces/$w/notes/n1/comments';

class _Store extends InMemoryDocStore {
  bool offline = false;

  /// Mỗi trang đã đọc: (sau mã nào, số tài liệu trả về).
  final pages = <(String?, int)>[];
  int listens = 0;
  final watchLimits = <int>[];

  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) async {
    final r = await super.pageById(collectionPath, afterId: afterId, limit: limit);
    pages.add((afterId, r.length));
    return r;
  }

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) {
    listens++;
    watchLimits.add(limit);
    return super.watch(collectionPath, limit: limit);
  }
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    if (offline) throw const DocUnavailable();
    return super.list(collectionPath, limit: limit);
  }
}

/// Giá trị không mã hóa JSON được.
class _Odd {}

Future<void> put(InMemoryDocStore store, String id, String body, {String thread = '', String by = 'u2', int minute = 0}) =>
    store.commit([DocWrite.set('$root/$id', {'threadId': thread.isEmpty ? id : thread, 'blockId': 'b1', 'quote': 'Đoạn', 'by': by, 'body': body, 'at': DateTime.utc(2026, 5, 1, 9, minute)}, merge: false)]);

AppDatabase memory() {
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: w);
  addTearDown(db.close);
  return db;
}

CloudCommentsRepository repoOn(AppDatabase db, DocStore store, {bool Function(String)? locked, int page = commentLoadLimit}) {
  var ops = 0;
  return CloudCommentsRepository(store: store, wid: w, uid: 'u1', db: db, pageSize: page, isNoteExcluded: locked, outbox: OutboxRecorder(db, now: () => DateTime.utc(2026, 5, 2), newOpId: () => 'op${ops++}'));
}

List<String> bodies(List<CommentThread> t) => [for (final x in t) ...x.comments.map((c) => c.body)]..sort();
Future<void> pumpEvents() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bản đã tải lưu trong DB: mở app lúc mất mạng (kho mới) vẫn đọc được, đủ trạng thái', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'Xem giúp');
    await store.commit([DocWrite.set('$root/t1', {'resolvedBy': 'u2', 'resolvedAt': DateTime.utc(2026, 5, 3)})]);
    await repoOn(db, store).load('n1');
    store.offline = true;
    final again = (await repoOn(db, store).load('n1')).single;
    expect((again.comments.single.body, again.resolved, again.createdAt, again.resolvedAt), ('Xem giúp', true, DateTime.utc(2026, 5, 1, 9), DateTime.utc(2026, 5, 3)));
  });

  test('tải lại khi có mạng thay bản lưu: lời đã biến mất trên máy chủ không còn', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'Sẽ bị dọn');
    await repoOn(db, store).load('n1');
    await store.commit([const DocWrite.delete('$root/t1')]);
    await repoOn(db, store).load('n1');
    store.offline = true;
    expect(await repoOn(db, store).load('n1'), isEmpty);
  });

  test('nhiều hơn một trang thì tải tiếp cho đủ, không âm thầm bỏ bớt', () async {
    final db = memory(), store = _Store();
    for (var i = 0; i < 7; i++) {
      await put(store, 'c$i', 'lời $i', minute: i);
    }
    expect(await repoOn(db, store, page: 3).load('n1'), hasLength(7));
    final seen = <int>[];
    final sub = repoOn(db, store, page: 3).watch('n1').listen((t) => seen.add(t.length));
    addTearDown(sub.cancel);
    await pumpEvents();
    expect(seen.last, 7);
    expect(commentLoadLimit, 500);
  });

  test('đang nghe: lời của người khác tự đến; hủy nghe thì không nhận và không đọc thêm', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'Một');
    final seen = <List<String>>[];
    final sub = repoOn(db, store).watch('n1').listen((t) => seen.add(bodies(t)));
    await pumpEvents();
    expect(store.watchers, 1);
    expect(seen.last, ['Một']);
    await put(store, 't2', 'Hai', minute: 1);
    await pumpEvents();
    expect(seen.last, ['Hai', 'Một']);
    await sub.cancel();
    final reads = store.watchedReads;
    await put(store, 't3', 'Ba', minute: 2);
    await pumpEvents();
    expect((store.watchers, store.watchedReads), (0, reads));
    expect(seen.last, ['Hai', 'Một']);
  });

  test('lời chờ gửi của mình vẫn hiện khi bản từ máy chủ đến', () async {
    final db = memory(), store = _Store();
    final repo = repoOn(db, store);
    final seen = <List<String>>[];
    final sub = repo.watch('n1').listen((t) => seen.add(bodies(t)));
    addTearDown(sub.cancel);
    await pumpEvents();
    await repo.save(newThread(noteId: 'n1', block: const DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'x'), threadId: 'mine', commentId: 'mine', authorId: 'u1', body: 'Của tôi', now: DateTime.utc(2026))!);
    await put(store, 't2', 'Của họ');
    await pumpEvents();
    expect(seen.last, ['Của họ', 'Của tôi']);
  });

  test('máy chủ từ chối đọc (bị đuổi): ngừng nghe, xóa bản lưu', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'Riêng của nhóm');
    final errors = <Object>[];
    final sub = repoOn(db, store).watch('n1').listen((_) {}, onError: errors.add);
    addTearDown(sub.cancel);
    await pumpEvents();
    store.revoke();
    await pumpEvents();
    expect(errors.single, isA<CommentException>().having((e) => e.error, 'error', CommentError.forbidden));
    expect(store.watchers, 0);
    expect(await db.comments.load('n1'), isEmpty);
  });

  test('một bản hỏng (không lưu được) không làm chết luồng nghe: bản sau vẫn tới', () async {
    final db = memory(), store = _Store();
    final seen = <List<String>>[];
    final sub = repoOn(db, store).watch('n1').listen((t) => seen.add(bodies(t)));
    addTearDown(sub.cancel);
    await pumpEvents();
    await store.commit([DocWrite.set('$root/x', {'threadId': 'x', 'by': 'u2', 'body': 'hỏng', 'at': DateTime.utc(2026), 'la': _Odd()}, merge: false)]);
    await pumpEvents();
    await store.commit([const DocWrite.delete('$root/x')]);
    await put(store, 't2', 'Hai');
    await pumpEvents();
    expect(seen.last, ['Hai']);
  });

  test('khóa ghi chú đúng lúc đang lưu bản mới: bản lưu không sống lại', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'x');
    var locked = false, asked = 0;
    // Lần hỏi đầu (trước khi lưu) chưa khóa; khóa ngay sau đó.
    final sub = repoOn(db, store, locked: (_) => asked++ == 0 ? false : (locked = true)).watch('n1').listen((_) {});
    addTearDown(sub.cancel);
    await pumpEvents();
    expect(locked, isTrue);
    expect(await db.comments.load('n1'), isEmpty);
  });

  test('bị đuổi khỏi không gian (gỡ dữ liệu máy) thì bản lưu cũng bị xóa', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'x');
    await repoOn(db, store).load('n1');
    expect(await db.knownWorkspaceIds(), contains(w));
    await db.purgeWorkspace(w);
    expect(await db.comments.load('n1'), isEmpty);
  });

  test('khóa ghi chú: bản lưu bị xóa ngay, mở lại không còn gì', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'x');
    await repoOn(db, store).load('n1');
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      baseDatabaseProvider.overrideWithValue(db),
    ]);
    addTearDown(c.dispose);
    c.read(baseDatabaseProvider); // trong app, DB đã mở trước khi người dùng khóa được ghi chú
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true));
    await pumpEvents();
    expect(await db.comments.load('n1'), isEmpty);
  });

  test('màn bình luận đóng thì ngừng nghe; danh sách do trình soạn giữ không tự nghe', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'Một');
    final c = ProviderContainer(overrides: [commentsRepositoryProvider.overrideWithValue(repoOn(db, store))]);
    addTearDown(c.dispose);
    c.listen(commentThreadsProvider('n1'), (_, _) {}); // chip ở trình soạn
    await c.read(commentThreadsProvider('n1').future);
    expect(store.watchers, 0);
    final screen = c.listen(commentsLiveProvider('n1'), (_, _) {});
    await pumpEvents();
    expect(store.watchers, 1);
    await put(store, 't2', 'Hai', minute: 1);
    await pumpEvents();
    expect(bodies(c.read(commentThreadsProvider('n1')).requireValue), ['Hai', 'Một']);
    screen.close();
    await pumpEvents();
    expect(store.watchers, 0);
  });

  test('tải theo con trỏ: trang 3 không đọc lại trang 1 và 2', () async {
    final db = memory(), store = _Store();
    for (var i = 0; i < 7; i++) {
      await put(store, 'c$i', 'lời $i', minute: i);
    }
    expect(await repoOn(db, store, page: 3).load('n1'), hasLength(7));
    expect(store.pages, [(null, 3), ('c2', 3), ('c5', 1)]);
  });

  test('đang nghe nhiều hơn một trang: không mở lại người nghe, bình luận mới vẫn tự hiện', () async {
    final db = memory(), store = _Store();
    for (var i = 0; i < 7; i++) {
      await put(store, 'c$i', 'lời $i', minute: i);
    }
    final seen = <int>[];
    final sub = repoOn(db, store, page: 3).watch('n1').listen((t) => seen.add(t.length));
    addTearDown(sub.cancel);
    await pumpEvents();
    await put(store, 'a-som', 'đầu danh sách mã', minute: 8);
    await put(store, 'z-muon', 'cuối danh sách mã', minute: 9);
    await pumpEvents();
    expect((seen.last, store.listens, store.watchedReads > 0), (9, 1, true));
    expect(store.watchLimits.single, lessThanOrEqualTo(10000), reason: 'Firestore từ chối truy vấn có limit trên 10.000');
  });

  test('bản lưu giữ đúng tiếng Nhật, emoji và giờ UTC', () async {
    final db = memory();
    final at = DateTime.utc(2026, 5, 1, 23, 59, 58, 123);
    await db.comments.replace('n1', {'c': {'body': '予算を決める 👍🏽 — họp', 'at': at, 'resolvedAt': null}});
    final got = (await db.comments.load('n1'))['c']!;
    expect((got['body'], got['at'], (got['at']! as DateTime).isUtc, got['resolvedAt']), ('予算を決める 👍🏽 — họp', at, true, null));
  });

  test('lỗi mất quyền đến trước khi lần tải đầu xong: không bị kết quả tải ghi đè', () async {
    final db = memory(), store = _Store();
    await put(store, 't1', 'x');
    final c = ProviderContainer(overrides: [commentsRepositoryProvider.overrideWithValue(repoOn(db, store))]);
    addTearDown(c.dispose);
    c.listen(commentThreadsProvider('n1'), (_, _) {});
    final failed = c.read(commentThreadsProvider('n1').notifier).fail(const CommentException(CommentError.forbidden), StackTrace.current);
    await failed;
    await pumpEvents();
    expect(c.read(commentThreadsProvider('n1')).error, isA<CommentException>());
  });
}

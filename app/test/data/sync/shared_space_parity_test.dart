import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q335: các kịch bản đồng bộ chính ở KHÔNG GIAN CHUNG với đúng cách lắp thật: màn hình ghi qua một khung nhìn DB, `WorkspaceSyncHub` gửi và kéo
/// qua khung nhìn khác của cùng tệp.
final _t0 = DateTime.utc(2026, 12, 1, 9);

/// Kho có móc để chen việc vào GIỮA lúc đang gửi / đang kéo, hoặc làm mất mạng.
class _Store extends InMemoryDocStore {
  Future<void> Function()? duringPush, duringPull;
  var failPushes = 0;

  /// Còn bao nhiêu lượt gửi nữa thì đứt mạng; null = không đứt.
  int? pushesBeforeCut;

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    if (failPushes > 0) {
      failPushes--;
      throw const DocUnavailable();
    }
    if (pushesBeforeCut case final left?) {
      if (left == 0) throw const DocUnavailable();
      pushesBeforeCut = left - 1;
    }
    final r = await super.runTransaction(body);
    final hook = duringPush;
    duringPush = null;
    await hook?.call();
    return r;
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    final page = await super.pageByUpdated(collectionPath, after: after, limit: limit);
    if (collectionPath.endsWith('/notes')) {
      final hook = duringPull;
      duringPull = null;
      await hook?.call();
    }
    return page;
  }
}

class _Device {
  _Device(this.name, this.uid, this.store) {
    base = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
    addTearDown(base.close);
    screen = AppDatabase.view(base, 'w1');
    var ops = 0, ids = 0;
    notes = DriftNoteDocumentsRepository(screen, now: () => _t0, actorId: () => uid, newId: () => '$name-n${ids++}', outbox: OutboxRecorder(screen, now: () => _t0, newOpId: () => '$name-op${ops++}'));
  }
  final String name, uid;
  final _Store store;
  late final AppDatabase base, screen;
  late final DriftNoteDocumentsRepository notes;
  var progress = 0, merges = 0;

  Future<WorkspaceSyncReport> sync() async {
    await screen.customStatement('UPDATE outbox SET next_attempt_at = NULL');
    return WorkspaceSyncHub(base: base, store: store, uid: uid, now: () => _t0, jitter: () => 0.5, onProgress: () async => progress++, onMerged: () => merges++).syncAll();
  }

  Future<List<OutboxOp>> ops(OutboxStatus s) => screen.outbox.byStatus(s);
  Future<String> texts(String id) async => [for (final b in (await notes.load(id)).blocks) b.text].join('|');
  Future<void> type(String id, int block, String text) async {
    final d = await notes.load(id);
    await notes.save(d.copyWith(blocks: [for (var i = 0; i < d.blocks.length; i++) i == block ? d.blocks[i].copyWith(text: text) : d.blocks[i]]));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late _Store store;
  late _Device a, b;
  late String id;

  setUp(() async {
    store = _Store();
    await store.commit([DocWrite.set('workspaces/w1', {'name': 'w1', 'ownerUid': 'u2', 'plan': 'free', 'kind': 'shared', 'createdAt': DateTime.utc(2026)}, merge: false)]);
    for (final uid in ['u1', 'u2']) {
      await store.commit([
        DocWrite.set('workspaces/w1/members/$uid', {'role': 'editor', 'joinedAt': DateTime.utc(2026)}, merge: false),
        DocWrite.set('users/$uid/memberships/w1', {'wid': 'w1', 'role': 'editor'}, merge: false),
      ]);
    }
    a = _Device('a', 'u1', store);
    b = _Device('b', 'u2', store);
    id = (await a.notes.create(const NoteDocument(id: '', title: 'Chung', blocks: [DocBlock(id: 'x', kind: DocBlockKind.paragraph, text: 'một'), DocBlock(id: 'y', kind: DocBlockKind.paragraph, text: 'hai')]))).id;
    await a.sync();
    await b.sync();
    expect(await b.texts(id), 'một|hai');
  });

  test('hai người sửa hai khối khác nhau: tự gộp như không gian cá nhân, không thành xung đột', () async {
    await a.type(id, 0, 'MỘT của A');
    await b.type(id, 1, 'HAI của B');
    await b.sync();
    await a.sync();
    expect(await a.ops(OutboxStatus.conflict), isEmpty);
    expect(await a.texts(id), 'MỘT của A|HAI của B');
    await b.sync();
    expect(await b.texts(id), 'MỘT của A|HAI của B');
  });

  test('vừa tự gộp xong thì mất mạng: vẫn báo để màn đang mở đọc bản gộp, không chờ lượt kéo', () async {
    await a.type(id, 0, 'MỘT của A');
    await b.type(id, 1, 'HAI của B');
    await b.sync();
    a.merges = 0;
    // Lượt giao dịch đầu gặp xung đột (bản của B), gộp trên máy; lượt gửi bản gộp thì đứt mạng.
    store.pushesBeforeCut = 1;
    final r = await a.sync();
    expect(r.failed.keys, ['w1']);
    expect(await a.texts(id), 'MỘT của A|HAI của B');
    expect(r.pulled, isEmpty);
    expect(a.merges, greaterThan(0));
  });

  test('cùng sửa một khối: không đè lên nhau, chờ người dùng chọn', () async {
    await a.type(id, 0, 'của A');
    await b.type(id, 0, 'của B');
    await b.sync();
    await a.sync();
    expect(await a.ops(OutboxStatus.conflict), hasLength(1));
    expect(await a.texts(id), 'của A|hai');
  });

  test('gõ lúc đang gửi: chữ mới còn và được gửi tiếp', () async {
    await a.type(id, 0, 'lần một');
    store.duringPush = () => a.type(id, 0, 'gõ lúc đang gửi');
    await a.sync();
    await a.sync();
    await b.sync();
    expect(await a.texts(id), 'gõ lúc đang gửi|hai');
    expect(await b.texts(id), 'gõ lúc đang gửi|hai');
  });

  test('gõ lúc đang kéo: chữ trên máy không bị bản kéo về đè', () async {
    await b.type(id, 1, 'của B');
    await b.sync();
    store.duringPull = () => a.type(id, 0, 'gõ lúc đang kéo');
    await a.sync();
    expect(await a.texts(id), startsWith('gõ lúc đang kéo|'));
    await a.sync();
    await b.sync();
    expect(await a.texts(id), 'gõ lúc đang kéo|của B');
    expect(await b.texts(id), 'gõ lúc đang kéo|của B');
  });

  test('mất mạng giữa chừng: gửi tiếp được, không nhân đôi', () async {
    await a.type(id, 0, 'khi mất mạng');
    store.failPushes = 1;
    final r = await a.sync();
    expect(r.failed.keys, ['w1']);
    expect(await a.ops(OutboxStatus.pending), hasLength(1));
    await a.sync();
    await b.sync();
    expect(await b.texts(id), 'khi mất mạng|hai');
    expect(await b.screen.notes.listActive(), hasLength(1));
  });

  test('bị từ chối (quá lớn): giữ trên máy, việc khác vẫn đi; cắt bớt thì gửi lại được', () async {
    await a.type(id, 0, 'a' * (950 * 1024));
    final other = (await a.notes.create(const NoteDocument(id: '', title: 'Khác', blocks: []))).id;
    await a.sync();
    expect(await a.ops(OutboxStatus.rejected), hasLength(1));
    await b.sync();
    expect((await b.screen.notes.byId(other))!.doc.title, 'Khác');
    await a.type(id, 0, 'đã cắt');
    await a.sync();
    await b.sync();
    expect(await a.ops(OutboxStatus.rejected), isEmpty);
    expect(await b.texts(id), 'đã cắt|hai');
  });

  test('xóa hẳn ở máy này thì máy kia cũng mất', () async {
    await a.notes.discard(id);
    await a.sync();
    await b.sync();
    expect(await b.screen.notes.byId(id), isNull);
  });

  test('đang gửi thì báo tiến độ để màn đồng bộ đếm lùi', () async {
    for (var i = 0; i < 3; i++) {
      await a.notes.create(NoteDocument(id: '', title: 'n$i', blocks: const []));
    }
    a.progress = 0;
    await a.sync();
    expect(a.progress, greaterThan(0));
  });
}

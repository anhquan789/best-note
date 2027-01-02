import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q181 (lát A2 của R3-DESIGN): đồng bộ nhiều không gian. Danh sách không gian lấy từ `users/{uid}/memberships`; mỗi không gian có "khung nhìn" DB riêng
/// (cùng tệp, lọc theo `workspace_id`); mất quyền thì xóa dữ liệu không gian đó trên máy, `p_<uid>` không đụng tới.
class _FlakyStore extends InMemoryDocStore {
  _FlakyStore();
  bool failMemberships = false;
  String? failWorkspace;
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    if (failMemberships && collectionPath.endsWith('/memberships')) throw const DocUnavailable();
    return super.list(collectionPath, limit: limit);
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    if (failWorkspace != null && collectionPath.startsWith('workspaces/$failWorkspace/')) throw const DocUnavailable();
    return super.pageByUpdated(collectionPath, after: after, limit: limit);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final t0 = DateTime.utc(2026, 5, 1, 9);
  late _FlakyStore store;
  late AppDatabase a, b; // máy A (u1, thành viên), máy B (u2, chủ không gian)
  var opSeq = 0;
  var locked = <String>{};

  setUp(() async {
    opSeq = 0;
    locked = {};
    store = _FlakyStore();
    a = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    b = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u2');
    addTearDown(a.close);
    addTearDown(b.close);
    for (final w in ['w1', 'w2']) {
      await store.commit([
        DocWrite.set('workspaces/$w', {'name': w, 'ownerUid': 'u2', 'plan': 'free', 'kind': 'shared', 'createdAt': DateTime.utc(2026)}, merge: false),
        DocWrite.set('workspaces/$w/members/u2', {'role': 'owner', 'joinedAt': DateTime.utc(2026)}, merge: false),
      ]);
    }
  });

  Future<void> join(String uid, String wid, {String role = 'editor'}) => store.commit([
        DocWrite.set('workspaces/$wid/members/$uid', {'role': role, 'joinedAt': DateTime.utc(2026)}, merge: false),
        DocWrite.set('users/$uid/memberships/$wid', {'wid': wid, 'role': role}, merge: false),
      ]);

  Future<void> leave(String uid, String wid, {bool keepMember = false}) => store.commit([
        if (!keepMember) DocWrite.delete('workspaces/$wid/members/$uid'),
        DocWrite.delete('users/$uid/memberships/$wid'),
      ]);

  WorkspaceSyncHub hub(AppDatabase base, String uid, {bool Function(String, String)? excluded, Future<void> Function(List<String>)? removeFiles}) => WorkspaceSyncHub(
        base: base,
        store: store,
        uid: uid,
        removeFiles: removeFiles,
        now: () => t0,
        jitter: () => 0.5,
        isSyncExcluded: excluded ?? (e, id) => e == 'note' && locked.contains(id),
      );

  Future<void> addNote(AppDatabase base, String wid, String id, String title) async {
    final view = AppDatabase.view(base, wid);
    final doc = NoteDocument(id: id, title: title, folderId: '', revision: 1, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'x')]);
    await view.transaction(() async {
      await view.notes.insert(NoteRecord(doc: doc, updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: base.workspaceId == 'p_u2' ? 'u2' : 'u1', tagIds: const []));
      await OutboxRecorder(view, now: () => t0, newOpId: () => 'op${++opSeq}').record(entity: 'note', entityId: id, kind: OutboxKind.create, payload: documentPayload(doc), baseRevision: 0);
    });
  }

  Future<List<String>> titles(AppDatabase base, String wid) async => [for (final n in await AppDatabase.view(base, wid).notes.listActive()) n.doc.title]..sort();

  test('không có thành viên nào: không làm gì, không lỗi', () async {
    final r = await hub(a, 'u1').syncAll();
    expect(r.synced, isEmpty);
    expect(r.purged, isEmpty);
    expect(r.failed, isEmpty);
  });

  test('vai ở từng không gian có ngay từ danh sách vừa đọc, kể cả khi kéo không gian đó bị lỗi', () async {
    await join('u1', 'w1', role: 'viewer');
    await join('u1', 'w2', role: 'admin');
    store.failWorkspace = 'w2';
    final r = await hub(a, 'u1').syncAll();
    expect(r.failed.keys, ['w2']);
    expect(r.roles, {'w1': 'viewer', 'w2': 'admin'});
  });

  test('thành viên kéo dữ liệu của không gian chung về khung nhìn riêng; p_<uid> không lẫn', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    await addNote(b, 'w1', 'n1', 'Của nhóm');
    await hub(b, 'u2').syncAll();
    await addNote(a, 'p_u1', 'n9', 'Riêng tư');
    final r = await hub(a, 'u1').syncAll();
    expect(r.synced, ['w1']);
    expect(await titles(a, 'w1'), ['Của nhóm']);
    expect(await titles(a, 'p_u1'), ['Riêng tư'], reason: 'không gian cá nhân không có ghi chú của nhóm');
    expect([for (final n in await a.notes.listActive()) n.doc.title], ['Riêng tư']);
  });

  test('ghi ở khung nhìn không gian chung được đẩy lên và máy kia kéo về; outbox tách theo không gian', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    await addNote(a, 'w1', 'n2', 'Từ A');
    expect((await a.outbox.byStatus(OutboxStatus.pending)).length, 0, reason: 'outbox của p_<uid> không chứa việc của w1');
    await hub(a, 'u1').syncAll();
    expect(await AppDatabase.view(a, 'w1').outbox.byStatus(OutboxStatus.pending), isEmpty, reason: 'đã gửi xong');
    await hub(b, 'u2').syncAll();
    expect(await titles(b, 'w1'), ['Từ A']);
  });

  test('ghi chú khóa trong không gian chung không bao giờ lên máy chủ', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    locked = {'nk'};
    await addNote(a, 'w1', 'nk', 'Bí mật');
    await addNote(a, 'w1', 'nv', 'Công khai');
    await hub(a, 'u1').syncAll();
    expect(await store.get('workspaces/w1/notes/nk'), isNull);
    expect(await store.get('workspaces/w1/notes/nv'), isNotNull);
  });

  test('mất quyền (bị đuổi/xóa không gian): xóa dữ liệu không gian đó trên máy (ghi chú, outbox, con trỏ); p_<uid> và không gian khác nguyên vẹn', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    await join('u1', 'w2');
    await join('u2', 'w2', role: 'owner');
    await addNote(b, 'w1', 'n1', 'N1');
    await hub(b, 'u2').syncAll();
    await addNote(a, 'p_u1', 'n9', 'Riêng');
    await addNote(b, 'w2', 'm1', 'M1');
    await hub(b, 'u2').syncAll();
    await hub(a, 'u1').syncAll();
    expect(await titles(a, 'w1'), ['N1']);
    await addNote(a, 'w1', 'dở', 'Chưa gửi');
    await leave('u1', 'w1');
    final r = await hub(a, 'u1').syncAll();
    expect(r.purged, ['w1']);
    expect(await titles(a, 'w1'), isEmpty);
    expect(await AppDatabase.view(a, 'w1').outbox.byStatus(OutboxStatus.pending), isEmpty, reason: 'việc chưa gửi của không gian đã mất cũng bỏ');
    expect(await titles(a, 'w2'), ['M1']);
    expect(await titles(a, 'p_u1'), ['Riêng']);
    expect((await hub(a, 'u1').syncAll()).purged, isEmpty, reason: 'chạy lại không còn gì để xóa');
  });

  test('chỉ mục memberships lỗi thời (mất dòng nhưng vẫn còn trong members): KHÔNG xóa dữ liệu', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    await addNote(b, 'w1', 'n1', 'N1');
    await hub(b, 'u2').syncAll();
    await hub(a, 'u1').syncAll();
    await leave('u1', 'w1', keepMember: true);
    final r = await hub(a, 'u1').syncAll();
    expect(r.purged, isEmpty);
    expect(await titles(a, 'w1'), ['N1']);
  });

  test('không đọc được danh sách memberships (mạng): không xóa gì, không ném lỗi', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    await addNote(b, 'w1', 'n1', 'N1');
    await hub(b, 'u2').syncAll();
    await hub(a, 'u1').syncAll();
    store.failMemberships = true;
    final r = await hub(a, 'u1').syncAll();
    expect(r.purged, isEmpty);
    expect(r.listFailed, true);
    expect(await titles(a, 'w1'), ['N1']);
  });

  test('một không gian lỗi không chặn không gian khác', () async {
    await join('u2', 'w1', role: 'owner');
    await join('u1', 'w1');
    await join('u2', 'w2', role: 'owner');
    await join('u1', 'w2');
    await addNote(b, 'w2', 'm1', 'M1');
    await hub(b, 'u2').syncAll();
    store.failWorkspace = 'w1';
    final r = await hub(a, 'u1').syncAll();
    expect(r.synced, ['w2']);
    expect(r.failed.keys, ['w1']);
    expect(await titles(a, 'w2'), ['M1']);
  });

  test('dữ liệu của p_<mã khác> hoặc p_local lạc trong DB không bị xóa; không gian cá nhân của chính mình bị bỏ qua nếu có trong memberships', () async {
    await addNote(a, 'p_local', 'l1', 'Cũ');
    await store.commit([DocWrite.set('users/u1/memberships/p_u1', {'wid': 'p_u1', 'role': 'owner'}, merge: false)]);
    final r = await hub(a, 'u1').syncAll();
    expect(r.synced, isEmpty);
    expect(r.purged, isEmpty);
    expect(await titles(a, 'p_local'), ['Cũ']);
  });

  test('AppDatabase.view không đóng kết nối chung; knownWorkspaceIds liệt kê mọi không gian có dữ liệu', () async {
    await addNote(a, 'w1', 'n1', 'N1');
    await addNote(a, 'p_u1', 'n2', 'N2');
    expect((await a.knownWorkspaceIds()).toSet(), {'w1', 'p_u1'});
    await AppDatabase.view(a, 'w1').close();
    expect(await titles(a, 'p_u1'), ['N2']);
  });

  test('mất quyền: tệp đính kèm của không gian bị xóa khỏi máy (Q214)', () async {
    await join('u1', 'w1');
    await hub(a, 'u1').syncAll();
    final view = AppDatabase.view(a, 'w1');
    await view.notes.insert(NoteRecord(doc: const NoteDocument(id: 'n-tep', title: 't', revision: 1, blocks: []), updatedAt: t0, authorId: 'u1', colorIndex: 0));
    await view.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n-tep', name: 'a.pdf', sizeBytes: 1, addedBy: 'u1', addedAt: t0, status: AttachmentStatus.values.first, localPath: '/t/a.pdf'));
    await leave('u1', 'w1');
    final removed = <String>[];
    final r = await hub(a, 'u1', removeFiles: (p) async => removed.addAll(p)).syncAll();
    expect(r.purged, ['w1']);
    expect(removed, ['/t/a.pdf']);
  });
}

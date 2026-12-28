import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

OutboxOp op(String entity, String id, OutboxKind kind, Object payload, {String? opId, int base = -1, int bumps = 1}) => OutboxOp(
      bumps: bumps,
      opId: opId ?? 'op-$entity-$id-${kind.name}',
      entity: entity,
      entityId: id,
      kind: kind,
      payload: jsonEncode(payload),
      baseRevision: base,
      createdAt: DateTime.utc(2026, 12, 16),
    );

/// Dựng dữ liệu máy chủ (tài liệu chỉ có vài trường): kho giả bỏ qua phép kiểm Rules, Emulator ghi bằng "Bearer owner".
Future<void> _seed(DocStore s, List<DocWrite> writes) => s is InMemoryDocStore ? s.seed(writes) : s.commit(writes);

/// Hợp đồng của [FirestoreRemoteGateway] trên một [DocStore] bất kỳ (bộ nhớ, và Emulator ở job CI `emulator`).
void gatewayContract(String name, Future<DocStore> Function() fresh, {Object? skip}) {
  group('FirestoreRemoteGateway thư mục — $name', () {
    late DocStore store;
    late FirestoreRemoteGateway gw;
    late String uid;
    late String base; // workspaces/p_<uid>
    var n = 0;
    setUp(() async {
      store = await fresh();
      uid = 'u${DateTime.now().microsecondsSinceEpoch}_${n++}';
      gw = FirestoreRemoteGateway(store: store, uid: uid);
      base = 'workspaces/p_$uid';
    });

    Future<Map<String, Object?>?> doc(String path) => store.get('$base/$path');

    test('mã không gian cá nhân là p_<uid>', () {
      expect(personalWorkspaceId('abc'), 'p_abc');
      expect(gw.workspaceId, 'p_$uid');
    });

    test('tạo thư mục: PushOk, tài liệu có tên, màu, chưa xóa, người ghi và giờ máy chủ', () async {
      final r = await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'Việc nhà', 'colorIndex': 2}));
      expect(r, isA<PushOk>());
      final d = (await doc('folders/f1'))!;
      expect(d['name'], 'Việc nhà');
      expect(d['colorIndex'], 2);
      expect(d['purged'], false);
      expect(d['updatedBy'], uid);
      expect(d['updatedAt'], isA<DateTime>());
    });

    test('gửi trùng cùng thao tác: vẫn PushOk, kết quả y hệt (idempotent)', () async {
      final o = op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0});
      expect(await gw.push(o), isA<PushOk>());
      final before = (await doc('folders/f1'))!;
      expect(await gw.push(o), isA<PushOk>());
      final after = (await doc('folders/f1'))!;
      expect(after['name'], before['name']);
      expect(after['purged'], false);
    });

    test('sửa thư mục: đổi tên và màu, giữ trường khác', () async {
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      await gw.push(op('folder', 'f1', OutboxKind.update, {'id': 'f1', 'name': 'B', 'colorIndex': 4}));
      final d = (await doc('folders/f1'))!;
      expect(d['name'], 'B');
      expect(d['colorIndex'], 4);
    });

    test('tạo lại thư mục đã xóa mềm (cùng id): sống lại, purged=false', () async {
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      await gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false}));
      expect((await doc('folders/f1'))!['purged'], true);
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A2', 'colorIndex': 0}));
      final d = (await doc('folders/f1'))!;
      expect(d['purged'], false);
      expect(d['name'], 'A2');
    });

    test('thứ tự thư mục: ghi sortIndex cho thư mục đang có, không tạo tài liệu rỗng cho id lạ', () async {
      for (final id in ['a', 'b', 'c']) {
        await gw.push(op('folder', id, OutboxKind.create, {'id': id, 'name': id, 'colorIndex': 0}));
      }
      final r = await gw.push(op('folders', 'order', OutboxKind.update, {'ids': ['c', 'ghost', 'a', 'b']}));
      expect(r, isA<PushOk>());
      expect((await doc('folders/c'))!['sortIndex'], 0);
      expect((await doc('folders/a'))!['sortIndex'], 2);
      expect((await doc('folders/b'))!['sortIndex'], 3);
      expect(await doc('folders/ghost'), isNull);
    });

    Future<void> seedNotes() => _seed(store, [
          DocWrite.set('$base/notes/n1', {'folderId': 'f1', 'revision': 3, 'opIds': <Object?>[], 'trashedAt': null}),
          DocWrite.set('$base/notes/n2', {'folderId': 'f1', 'revision': 0, 'opIds': <Object?>[], 'trashedAt': null}),
          DocWrite.set('$base/notes/n3', {'folderId': 'other', 'revision': 5, 'opIds': <Object?>[], 'trashedAt': null}),
        ]);

    test('xóa thư mục: mỗi ghi chú được sửa theo đúng quy tắc của Rules (revision mới = cũ + lastBumps), kể cả ghi chú từng gộp nhiều lần sửa (Q234)', () async {
      await _seed(store, [
        DocWrite.set('$base/notes/g1', {'folderId': 'f1', 'revision': 3, 'lastBumps': 2, 'opIds': ['a'], 'trashedAt': null}),
        DocWrite.set('$base/notes/g2', {'folderId': 'f1', 'revision': 1, 'lastBumps': 1, 'opIds': ['b'], 'trashedAt': null}),
      ]);
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      expect(await gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false})), isA<PushOk>());
      for (final (id, before) in [('g1', 3), ('g2', 1)]) {
        final d = (await doc('notes/$id'))!;
        expect(d['revision'], before + (d['lastBumps'] as int), reason: 'Rules: revision == revision cũ + lastBumps ($id)');
        expect(d['folderId'], isNull);
      }
    });

    test('giữ (Q234): xóa/gộp thẻ và sắp xếp thư mục chỉ ghi chính bản ghi của chúng, không sửa tài liệu ghi chú nào (kể cả tombstone)', () async {
      await seedNotes();
      await _seed(store, [DocWrite.set('$base/notes/gone', {'folderId': 'f1', 'tagIds': ['t1'], 'revision': 2, 'purged': true})]);
      Future<Map<String, Map<String, Object?>?>> notes() async => {for (final id in ['n1', 'n2', 'n3', 'gone']) id: await doc('notes/$id')};
      final before = await notes();
      await gw.push(op('tag', 't1', OutboxKind.create, {'id': 't1', 'name': 'a', 'colorIndex': 0}));
      await gw.push(op('tag', 't2', OutboxKind.create, {'id': 't2', 'name': 'b', 'colorIndex': 0}));
      await gw.push(op('tag', 't1', OutboxKind.delete, {'mergeInto': 't2'}));
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      await gw.push(op('folders', 'order', OutboxKind.update, {'ids': ['f1']}));
      expect(await notes(), before);
    });

    test('xóa thư mục không đụng tới ghi chú đã xóa hẳn (tombstone): Rules cấm sửa tài liệu purged nên chạm vào sẽ bị từ chối mãi (Q229)', () async {
      await seedNotes();
      await _seed(store, [DocWrite.set('$base/notes/gone', {'folderId': 'f1', 'revision': 2, 'purged': true, 'trashedAt': null})]);
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      expect(await gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false})), isA<PushOk>());
      final gone = (await doc('notes/gone'))!;
      expect((gone['folderId'], gone['revision'], gone['purged']), ('f1', 2, true), reason: 'tombstone nguyên vẹn');
      expect((await doc('notes/n1'))!['folderId'], isNull);
    });

    test('xóa thư mục giữ ghi chú: tombstone, ghi chú trong thư mục ra khỏi thư mục (revision+1), ghi chú khác nguyên vẹn', () async {
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      await seedNotes();
      final r = await gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false}));
      expect(r, isA<PushOk>());
      expect((await doc('folders/f1'))!['purged'], true);
      final n1 = (await doc('notes/n1'))!;
      expect(n1['folderId'], isNull);
      expect(n1['revision'], 4);
      expect(n1['trashedAt'], isNull);
      expect((await doc('notes/n2'))!['revision'], 1);
      final n3 = (await doc('notes/n3'))!;
      expect(n3['folderId'], 'other');
      expect(n3['revision'], 5);
    });

    test('xóa thư mục kèm ghi chú vào thùng rác: ghi chú có trashedAt do máy chủ đặt, cùng lượt với tombstone', () async {
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      await seedNotes();
      await gw.push(op('folder', 'f1', OutboxKind.delete, {'notesToTrash': true}));
      expect((await doc('folders/f1'))!['purged'], true);
      for (final id in ['n1', 'n2']) {
        final d = (await doc('notes/$id'))!;
        expect(d['trashedAt'], isA<DateTime>(), reason: id);
        expect(d['folderId'], isNull);
      }
      expect((await doc('notes/n3'))!['trashedAt'], isNull);
    });

    test('xóa thư mục gửi lại (idempotent): lần hai không đổi revision ghi chú nữa', () async {
      await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'name': 'A', 'colorIndex': 0}));
      await seedNotes();
      final o = op('folder', 'f1', OutboxKind.delete, {'notesToTrash': false});
      await gw.push(o);
      await gw.push(o);
      expect((await doc('notes/n1'))!['revision'], 4);
    });

    test('thực thể chưa hỗ trợ: PushRejected có lý do (không kẹt hàng đợi vô hạn)', () async {
      final r = await gw.push(op('attachment', 'a1', OutboxKind.create, {'name': 'x'}, base: 0));
      expect(r, isA<PushRejected>());
      expect((r as PushRejected).reason, contains('attachment'));
    });

    test('payload hỏng: PushRejected', () async {
      final bad = OutboxOp(opId: 'o', entity: 'folder', entityId: 'f1', kind: OutboxKind.create, payload: '{không phải json', baseRevision: -1, createdAt: DateTime.utc(2026));
      expect(await gw.push(bad), isA<PushRejected>());
      expect(await gw.push(op('folder', 'f1', OutboxKind.create, {'id': 'f1', 'colorIndex': 1})), isA<PushRejected>(), reason: 'thiếu tên');
      expect(await gw.push(op('folders', 'order', OutboxKind.update, {'ids': 'sai'})), isA<PushRejected>());
    });

    test('ensurePersonalWorkspace: tạo không gian + thành viên owner; gọi lại không làm gì', () async {
      expect(await gw.ensurePersonalWorkspace('Nhà'), true);
      final w = (await store.get(base))!;
      expect(w['name'], 'Nhà');
      expect(w['ownerUid'], uid);
      expect(w['plan'], 'free');
      expect(w['kind'], 'personal');
      expect(w['createdAt'], isA<DateTime>());
      final m = (await store.get('$base/members/$uid'))!;
      expect(m['role'], 'owner');
      expect(m['joinedAt'], isA<DateTime>());
      expect(await gw.ensurePersonalWorkspace('Tên khác'), false);
      expect((await store.get(base))!['name'], 'Nhà');
    });
  }, skip: skip);
}

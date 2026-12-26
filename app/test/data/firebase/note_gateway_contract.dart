import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import 'firestore_remote_gateway_contract.dart' show op;

Map<String, Object?> notePayload(String id, {String title = 'Họp', String folderId = '', List<String> texts = const ['Nội dung']}) => {
      'id': id,
      'title': title,
      'folderId': folderId,
      'blocks': [
        for (var i = 0; i < texts.length; i++) {'id': 'b$i', 'kind': 'paragraph', 'text': texts[i], 'done': false},
      ],
    };

/// Hợp đồng đẩy GHI CHÚ của [FirestoreRemoteGateway] trên một [DocStore] bất kỳ (bộ nhớ và Emulator).
void noteGatewayContract(String name, Future<DocStore> Function() fresh, {Object? skip}) {
  group('FirestoreRemoteGateway ghi chú — $name', () {
    late DocStore store;
    late FirestoreRemoteGateway gw;
    late String uid, base;
    var n = 0;
    final excluded = <String>{};
    setUp(() async {
      store = await fresh();
      uid = 'u${DateTime.now().microsecondsSinceEpoch}_${n++}';
      excluded.clear();
      gw = FirestoreRemoteGateway(store: store, uid: uid, isSyncExcluded: (entity, id) => entity == 'note' && excluded.contains(id));
      base = 'workspaces/p_$uid';
    });

    Future<Map<String, Object?>?> doc(String id) => store.get('$base/notes/$id');
    Future<PushResult> create(String id, {int bumps = 1, String? opId, Map<String, Object?>? payload}) =>
        gw.push(op('note', id, OutboxKind.create, payload ?? notePayload(id), base: 0, bumps: bumps, opId: opId));
    Future<PushResult> update(String id, Map<String, Object?> payload, {required int base, int bumps = 1, String? opId}) =>
        gw.push(op('note', id, OutboxKind.update, payload, base: base, bumps: bumps, opId: opId ?? 'u-$id-$base-${payload.keys.join()}-${DateTime.now().microsecondsSinceEpoch}'));
    int rev(PushResult r) => (r as PushOk).revision;

    test('ghi chú có bảng: tạo và sửa đều đẩy được', () async {
      Map<String, Object?> table(String v) => {
            'id': 'tb',
            'title': 'Bảng',
            'folderId': '',
            'blocks': [
              {'id': 't', 'kind': 'table', 'text': '', 'done': false, 'cells': [['a', v]], 'header': true},
            ],
          };
      expect(rev(await create('tb', payload: table('b'))), 1);
      expect(rev(await update('tb', table('c'), base: 1)), 2);
      expect(((await doc('tb'))!['blocks'] as List).single['cells'], '[["a","c"]]');
    });

    test('tạo ghi chú: revision = base + bumps, có định dạng, người ghi, giờ máy chủ, mã thao tác', () async {
      final r = await create('n1', opId: 'c1');
      expect(rev(r), 1);
      final d = (await doc('n1'))!;
      expect(d['title'], 'Họp');
      expect(d['folderId'], '');
      expect(d['format'], 'blocksV1');
      expect(d['revision'], 1);
      expect(d['lastBumps'], 1);
      expect(d['opIds'], ['c1']);
      expect(d['updatedBy'], uid);
      expect(d['updatedAt'], isA<DateTime>());
      expect(d['purged'], false);
      expect(d['trashedAt'], isNull);
      final blocks = d['blocks'] as List;
      expect((blocks.single as Map)['text'], 'Nội dung');
    });

    test('tạo gộp mang cả thuộc tính và thùng rác (create + update chưa gửi gộp lại): đủ trường được lưu', () async {
      final merged = {...notePayload('n1'), 'tagIds': ['t1'], 'colorIndex': 4, 'icon': 'star', 'deletedAt': '2026-12-01T03:04:05.000Z', 'deletedBy': 'u9'};
      expect(rev(await create('n1', bumps: 3, payload: merged)), 3);
      final d = (await doc('n1'))!;
      expect(d['trashedAt'], DateTime.utc(2026, 12, 1, 3, 4, 5), reason: 'không bị mặc định trashedAt=null ghi đè');
      expect(d['tagIds'], ['t1']);
      expect((d['colorIndex'], d['icon'], d['deletedBy'], d['purged']), (4, 'star', 'u9', false));
    });

    test('tạo gộp (bumps 2): revision 2 để bằng revision cục bộ', () async {
      expect(rev(await create('n1', bumps: 2)), 2);
      expect((await doc('n1'))!['lastBumps'], 2);
    });

    test('gửi trùng cùng opId: PushOk cùng revision, chỉ áp dụng một lần', () async {
      await create('n1', opId: 'c1');
      final u = op('note', 'n1', OutboxKind.update, {'title': 'Mới'}, base: 1, opId: 'u1');
      expect(rev(await gw.push(u)), 2);
      expect(rev(await gw.push(u)), 2, reason: 'gửi lại không tăng revision');
      expect(rev(await create('n1', opId: 'c1')), 2, reason: 'tạo gửi lại sau khi đã sửa: nhận ra theo opIds, trả revision hiện có');
      final d = (await doc('n1'))!;
      expect(d['revision'], 2);
      expect(d['opIds'], ['c1', 'u1']);
    });

    test('sửa nội dung: thay tiêu đề và khối, giữ thuộc tính khác', () async {
      await create('n1');
      await update('n1', {'tagIds': ['t1'], 'colorIndex': 3, 'icon': 'star'}, base: 1);
      final r = await update('n1', notePayload('n1', title: 'Đổi', texts: ['A', 'B']), base: 2);
      expect(rev(r), 3);
      final d = (await doc('n1'))!;
      expect(d['title'], 'Đổi');
      expect((d['blocks'] as List).length, 2);
      expect(d['tagIds'], ['t1']);
      expect(d['colorIndex'], 3);
    });

    test('sửa gộp (bumps 3): revision nhảy đúng 3 bước', () async {
      await create('n1');
      expect(rev(await update('n1', {'title': 'x'}, base: 1, bumps: 3)), 4);
      expect((await doc('n1'))!['lastBumps'], 3);
    });

    test('thuộc tính: thẻ, màu, biểu tượng, thư mục; không đụng nội dung', () async {
      await create('n1');
      await update('n1', {'tagIds': ['a', 'b']}, base: 1);
      await update('n1', {'colorIndex': 2, 'icon': 'bolt'}, base: 2);
      await update('n1', {'folderId': 'f9'}, base: 3);
      final d = (await doc('n1'))!;
      expect(d['tagIds'], ['a', 'b']);
      expect((d['colorIndex'], d['icon'], d['folderId'], d['title']), (2, 'bolt', 'f9', 'Họp'));
      expect(d['revision'], 4);
    });

    test('thùng rác = trashedAt (giờ do client gửi), khôi phục = null', () async {
      await create('n1');
      await update('n1', {'deletedAt': '2026-12-01T03:04:05.000Z', 'deletedBy': 'u9'}, base: 1);
      var d = (await doc('n1'))!;
      expect(d['trashedAt'], DateTime.utc(2026, 12, 1, 3, 4, 5));
      expect(d['deletedBy'], 'u9');
      await update('n1', {'deletedAt': null}, base: 2);
      d = (await doc('n1'))!;
      expect(d['trashedAt'], isNull);
      expect(d['revision'], 3);
    });

    test('xóa hẳn = tombstone: purged, nội dung bị xóa, revision tăng; gửi lại không đổi; sửa sau đó bị từ chối', () async {
      await create('n1', payload: notePayload('n1', title: 'Bí mật'));
      final del = op('note', 'n1', OutboxKind.delete, {}, base: 1, opId: 'd1');
      expect(rev(await gw.push(del)), 2);
      final d = (await doc('n1'))!;
      expect(d['purged'], true);
      expect(d['title'], '');
      expect(d['blocks'], isEmpty);
      expect(d['revision'], 2);
      expect(rev(await gw.push(del)), 2);
      final r = await update('n1', {'title': 'x'}, base: 2);
      expect(r, isA<PushRejected>());
      expect((r as PushRejected).reason, 'note_purged');
    });

    test('xóa ghi chú chưa có trên máy chủ: PushOk, không tạo tài liệu', () async {
      expect(await gw.push(op('note', 'khong-co', OutboxKind.delete, {}, base: 1)), isA<PushOk>());
      expect(await doc('khong-co'), isNull);
    });

    test('hai máy cùng sửa từ revision 1: máy sau nhận PushConflict kèm bản máy chủ có revision', () async {
      await create('n1');
      final other = FirestoreRemoteGateway(store: store, uid: uid); // máy thứ hai của cùng người dùng
      expect(rev(await update('n1', notePayload('n1', title: 'Máy A'), base: 1)), 2);
      final r = await other.push(op('note', 'n1', OutboxKind.update, notePayload('n1', title: 'Máy B'), base: 1, opId: 'b1'));
      expect(r, isA<PushConflict>());
      final remote = jsonDecode((r as PushConflict).remotePayload) as Map<String, Object?>;
      expect(remote['revision'], 2);
      expect(remote['title'], 'Máy A');
      expect(remote['id'], 'n1');
      expect(remote['blocks'], isA<List>());
      expect((await doc('n1'))!['title'], 'Máy A', reason: 'bản máy chủ không bị ghi đè');
      expect(remote.containsKey('opIds'), false, reason: 'không lộ trường nội bộ');
    });

    test('lùi revision (base nhỏ hơn máy chủ) cũng là xung đột; base lớn hơn máy chủ cũng vậy', () async {
      await create('n1');
      await update('n1', {'title': 'a'}, base: 1);
      expect(await update('n1', {'title': 'x'}, base: 1), isA<PushConflict>());
      expect(await update('n1', {'title': 'x'}, base: 7), isA<PushConflict>());
    });

    test('tạo khi id đã có (mã thao tác khác): PushConflict', () async {
      await create('n1', opId: 'c1');
      expect(await create('n1', opId: 'c-khac'), isA<PushConflict>());
    });

    test('sửa ghi chú chưa có trên máy chủ: PushRejected note_not_found', () async {
      final r = await update('khong-co', {'title': 'x'}, base: 1);
      expect(r, isA<PushRejected>());
      expect((r as PushRejected).reason, 'note_not_found');
    });

    test('opIds giữ tối đa 20 mã gần nhất, mã mới nhất ở cuối', () async {
      await create('n1', opId: 'c');
      for (var i = 1; i <= 25; i++) {
        expect(rev(await gw.push(op('note', 'n1', OutboxKind.update, {'title': 't$i'}, base: i, opId: 'o$i'))), i + 1);
      }
      final ids = ((await doc('n1'))!['opIds'] as List).cast<String>();
      expect(ids.length, 20);
      expect(ids.last, 'o25');
      expect(ids.first, 'o6');
    });

    test('ghi chú đang khóa (loại khỏi đồng bộ) không bao giờ được ghi lên máy chủ', () async {
      excluded.add('secret');
      final r = await create('secret', payload: notePayload('secret', title: 'Riêng tư', texts: ['mật khẩu']), bumps: 2);
      expect(rev(r), 2, reason: 'trả như đã áp dụng để hàng đợi không kẹt');
      expect(await update('secret', {'title': 'x'}, base: 2), isA<PushOk>());
      expect(await gw.push(op('note', 'secret', OutboxKind.delete, {}, base: 2)), isA<PushOk>());
      expect(await doc('secret'), isNull);
    });

    test('ghi chú quá 900 KB: PushRejected note_too_large, không ghi gì', () async {
      final big = notePayload('n1', texts: ['x' * (901 * 1024)]);
      final r = await create('n1', payload: big);
      expect(r, isA<PushRejected>());
      expect((r as PushRejected).reason, 'note_too_large');
      expect(await doc('n1'), isNull);
    });

    test('payload sai: PushRejected bad_payload (khối không phải mảng, tiêu đề không phải chuỗi)', () async {
      final a = await gw.push(op('note', 'n1', OutboxKind.create, {'id': 'n1', 'title': 'x', 'blocks': 'sai'}, base: 0));
      final b = await gw.push(op('note', 'n1', OutboxKind.create, {'id': 'n1', 'title': 5, 'blocks': []}, base: 0));
      for (final r in [a, b]) {
        expect(r, isA<PushRejected>());
        expect((r as PushRejected).reason, startsWith('bad_payload:'));
      }
      expect(await doc('n1'), isNull);
    });

    test('lý do từ chối chỉ là mã kỹ thuật, không chứa nội dung ghi chú', () async {
      final r = await create('n1', payload: notePayload('n1', title: 'Lương của Lan', texts: ['x' * (901 * 1024)]));
      expect((r as PushRejected).reason, isNot(contains('Lan')));
    });
  }, skip: skip);
}

import 'dart:convert';

import 'package:best_note/core/utils/note_table.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../firebase/firestore_remote_gateway_contract.dart' show op;

/// Q273: ghi chú có bảng phải đồng bộ được (Firestore không nhận mảng lồng trực tiếp).
const _table = NoteDocument(id: 'n1', title: 'Bảng', blocks: [
  DocBlock(id: 't', kind: DocBlockKind.table, cells: [['a', 'b'], ['c', 'd']], headerRow: false),
]);

void main() {
  late InMemoryDocStore store;
  late FirestoreRemoteGateway gw;
  setUp(() {
    store = InMemoryDocStore();
    gw = FirestoreRemoteGateway(store: store, uid: 'u1');
  });

  test('thao tác CŨ trong outbox (ô là mảng lồng) đẩy được; máy chủ giữ ô dạng chuỗi và đọc lại đúng', () async {
    final legacy = documentPayload(_table); // đúng như thao tác đã xếp trước Q273
    expect((legacy['blocks']! as List).first['cells'], isA<List>());
    expect(await gw.push(op('note', 'n1', OutboxKind.create, legacy, base: 0)), isA<PushOk>());
    final d = (await store.get('workspaces/p_u1/notes/n1'))!;
    final cells = (d['blocks']! as List).first['cells'];
    expect(cells, isA<String>());
    expect(jsonDecode(cells as String), [['a', 'b'], ['c', 'd']]);
    final back = documentFromPayload({...d, 'id': 'n1'}, revision: 1);
    expect(back.blocks.single.cells, _table.blocks.single.cells);
    expect(back.blocks.single.headerRow, isFalse);
  });

  test('đọc được cả hai dạng; dữ liệu hỏng không làm sập', () {
    expect(tableCellsFromJson([['x']]), [['x']]);
    expect(tableCellsFromJson('[["x","y"]]'), [['x', 'y']]);
    for (final bad in ['{', '"chữ"', '{"a":1}', '', 'null']) {
      expect(tableCellsFromJson(bad), [['']], reason: bad);
    }
  });

  test('kho báo dữ liệu không hợp lệ kèm đường dẫn để ghi log', () async {
    await expectLater(
      store.commit([DocWrite.set('workspaces/w/notes/x', {'x': [[1]]})]),
      throwsA(isA<DocInvalid>().having((e) => e.detail, 'detail', 'workspaces/w/notes/x').having((e) => '$e', 'chữ', 'DocInvalid workspaces/w/notes/x')),
    );
    expect('${const DocInvalid()}', startsWith('DocInvalid'));
  });

  test('dữ liệu máy chủ không nhận (invalid-argument) thì vào mục bị từ chối, không thử lại mãi', () async {
    final payload = {
      'id': 'n2',
      'title': 'x',
      'folderId': '',
      'blocks': [
        {'id': 'b', 'kind': 'paragraph', 'text': 'x', 'done': false, 'la': [[1]]},
      ],
    };
    final r = await gw.push(op('note', 'n2', OutboxKind.create, payload, base: 0));
    expect(r, isA<PushRejected>().having((e) => e.reason, 'reason', 'invalid_data'));
    expect(await store.get('workspaces/p_u1/notes/n2'), isNull);
  });
}

@Tags(['emulator'])
library;

import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';

/// Q399: hai máy của một người gửi cùng lúc trên cùng bản ghi (Rules thật): đúng một máy được, máy kia báo xung đột để gộp; không ai đè ai.
void main() {
  final skip = emulatorSkipReason;

  test('hai lượt gửi song song cùng bản ghi: một được, một xung đột, revision tăng đúng một', () async {
    final uid = 'q399${DateTime.now().microsecondsSinceEpoch}';
    final stores = [EmulatorDocStore(asUid: uid), EmulatorDocStore(asUid: uid)];
    addTearDown(() {
      for (final s in stores) {
        s.close();
      }
    });
    final gateways = [for (final s in stores) FirestoreRemoteGateway(store: s, uid: uid)];
    await gateways.first.ensurePersonalWorkspace('Nhà');
    OutboxOp op(String opId, String entity, String id, OutboxKind kind, Map<String, Object?> payload, int base) =>
        OutboxOp(opId: opId, entity: entity, entityId: id, kind: kind, payload: jsonEncode(payload), baseRevision: base, createdAt: DateTime.utc(2026, 12, 28));

    for (var round = 0; round < 3; round++) {
      for (final (entity, collection, create) in <(String, String, Map<String, Object?>)>[
        ('note', 'notes', {'id': 'x', 'title': 'n', 'folderId': '', 'blocks': <Object?>[]}),
        ('event', 'events', {'id': 'x', 'title': 'e', 'allDay': true, 'startDate': '2026-12-28'}),
        ('task', 'tasks', {'id': 'x', 'title': 't', 'done': false}),
      ]) {
        final id = '$entity$round';
        expect(await gateways.first.push(op('tao-$id', entity, id, OutboxKind.create, {...create, 'id': id}, 0)), isA<PushOk>());
        final results = await Future.wait([
          for (var k = 0; k < 2; k++) gateways[k].push(op('sua$k-$id', entity, id, OutboxKind.update, {'title': 'máy $k'}, 1)),
        ]);
        expect([results.whereType<PushOk>().length, results.whereType<PushConflict>().length], [1, 1], reason: '$id: $results');
        final doc = (await stores.first.get('workspaces/p_$uid/$collection/$id'))!;
        final winner = results.indexWhere((r) => r is PushOk);
        expect((doc['revision'], doc['title']), (2, 'máy $winner'), reason: id);
      }
    }
  }, skip: skip, timeout: const Timeout(Duration(minutes: 3)));
}

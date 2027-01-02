@Tags(['emulator'])
library;

import 'dart:convert';

import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../db/db_helper.dart';
import 'pull_engine_test.dart' show Device;

/// Q391, Rules thật: thao tác do bản trước xếp mà Rules chỉ nhận khi cổng đẩy chia nhỏ (hơn 100 lần sửa) hay coi là tạo lại (hoàn tác xóa cũ).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('hàng đợi cũ: 250 lần sửa gộp và hoàn tác xóa sự kiện đều qua Rules thật', () async {
    final u = 'old${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u);
    var seq = 0;
    Future<void> old(String entity, String id, OutboxKind kind, Map<String, Object?> payload, int base) =>
        a.db.outbox.enqueue(OutboxOp(opId: '$u-${seq++}', entity: entity, entityId: id, kind: kind, payload: jsonEncode(payload), baseRevision: base, createdAt: t0));
    Future<void> send() async {
      final r = await a.sync();
      expect((r.conflicts, r.rejected), (0, 0), reason: '${r.error}');
      expect((await a.db.outbox.counts()).total, 0, reason: '${r.error}');
    }

    final n = '$u-n', e = '$u-e';
    final event = {'id': e, 'title': 'Họp', 'allDay': true, 'startDate': '2026-03-01', 'endDate': '2026-03-01', 'colorIndex': 0, 'noteId': '', 'exdates': <Object?>[], 'location': '', 'attendees': <Object?>[], 'reminders': <Object?>[]};
    Map<String, Object?> note(String text) => {'id': n, 'title': 'G', 'folderId': '', 'blocks': [{'id': 'b', 'kind': 'paragraph', 'text': text, 'done': false}]};

    await old('note', n, OutboxKind.create, {...note('đầu'), '_bumps': 130}, 0);
    await send();
    await old('note', n, OutboxKind.update, {...note('gõ lâu'), '_bumps': 250}, 130);
    await old('event', e, OutboxKind.create, event, 0);
    await send();
    await old('event', e, OutboxKind.delete, const {}, 1);
    await old('event', e, OutboxKind.create, event, 1);
    await send();

    expect((await store.get('workspaces/p_$u/notes/$n'))!['revision'], 380);
    expect((await store.get('workspaces/p_$u/events/$e'))!['purged'], false);
  }, skip: emulatorSkipReason);
}

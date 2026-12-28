import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'pull_engine_test.dart' show Device;

/// Xóa thư mục trên máy chủ tăng revision của mọi ghi chú trong đó. Gửi nó trước thao tác cũ hơn còn chờ của một ghi chú thì máy tự xung đột với
/// chính mình: ghi chú vừa xóa hẳn lúc mất mạng hiện lại trong thùng rác (hạt giống 51015).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  OutboxOp op(String id, String entity, String entityId, OutboxKind kind) => OutboxOp(opId: id, entity: entity, entityId: entityId, kind: kind, payload: '{}', baseRevision: 0, createdAt: t0);

  test('mất mạng: chuyển ghi chú vào thư mục, xóa hẳn ghi chú, xóa thư mục; có mạng lại thì ghi chú đã xóa hẳn thật', () async {
    final store = InMemoryDocStore();
    final a = Device('A', store);
    final folders = DriftFoldersRepository(a.db, now: () => t0, actorId: () => 'u1', newId: () => 'f1', outbox: a.rec);
    await folders.create('Việc', 1);
    final n = await a.create('Nháp');
    await a.sync();
    await a.actions.moveToFolder(n.id, 'f1');
    await a.actions.trash(n.id);
    await a.trash.purge(n.id);
    await folders.delete('f1', notesToTrash: true);
    await a.sync();
    await a.pull.pull();
    expect((await store.get('workspaces/p_u1/notes/${n.id}'))!['purged'], true);
    expect((await store.get('workspaces/p_u1/folders/f1'))!['purged'], true);
    expect(await a.db.notes.byId(n.id), isNull);
    expect((await a.db.outbox.counts()).total, 0);
  });

  group('thứ tự gửi', () {
    Future<List<String>> ready(List<OutboxOp> ops, {Future<void> Function(dynamic db)? then}) async {
      final db = memoryDb();
      for (final o in ops) {
        await db.outbox.enqueue(o);
      }
      await then?.call(db);
      return [for (final o in await db.outbox.ready(t0)) o.opId];
    }

    final edit = op('1', 'note', 'n1', OutboxKind.update), purge = op('2', 'note', 'n1', OutboxKind.delete), del = op('3', 'folder', 'f1', OutboxKind.delete);

    test('còn thao tác ghi chú cũ hơn đang xếp sau: xóa thư mục phải chờ', () async => expect(await ready([edit, purge, del]), ['1']));
    test('thao tác ghi chú đang lùi giờ thử lại: chờ', () async => expect(await ready([edit, del], then: (db) => db.outbox.markFailed('1', error: 'x', retryAt: t0.add(const Duration(minutes: 1)))), isEmpty));
    test('thao tác ghi chú sẵn sàng gửi: đi cùng lượt, đúng thứ tự', () async => expect(await ready([edit, del]), ['1', '3']));
    test('ghi chú sửa SAU khi xóa thư mục không chặn', () async => expect(await ready([del, edit, purge]), ['3', '1']));
    test('ghi chú kẹt vì bị từ chối (chờ người dùng) không giữ thư mục mãi', () async => expect(await ready([edit, purge, del], then: (db) => db.outbox.markRejected('1', reason: 'x')), ['3']));
    test('sửa thư mục không phải chờ', () async => expect(await ready([edit, purge, op('4', 'folder', 'f2', OutboxKind.update)]), ['1', '4']));
  });
}

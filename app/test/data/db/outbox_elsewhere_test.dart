import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q187 phần 2: đếm thao tác bị từ chối của các không gian KHÁC không gian đang mở (chúng nằm trong cùng DB).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('chỉ đếm thao tác bị từ chối ở không gian khác; provider đọc đúng số', () async {
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_me');
    addTearDown(db.close);
    var n = 0;
    Future<void> add(AppDatabase view, OutboxStatus status) async {
      final id = 'op${n++}';
      await view.outbox.enqueue(OutboxOp(opId: id, entity: 'note', entityId: id, kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: DateTime.utc(2026)));
      if (status == OutboxStatus.rejected) await view.outbox.markRejected(id, reason: 'x');
      if (status == OutboxStatus.conflict) await view.outbox.markConflict(id, remotePayload: '{}');
    }

    await add(db, OutboxStatus.rejected);
    final a = AppDatabase.view(db, 'a'), b = AppDatabase.view(db, 'b');
    await add(a, OutboxStatus.rejected);
    await add(a, OutboxStatus.pending);
    await add(b, OutboxStatus.rejected);
    await add(b, OutboxStatus.conflict);
    expect(await db.outbox.countRejectedElsewhere(), 2);

    final c = ProviderContainer(overrides: [
      baseDatabaseProvider.overrideWithValue(db), // đếm "ở không gian khác" luôn từ DB gốc (review Q189)
      syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.synced))),
    ]);
    addTearDown(c.dispose);
    expect(await c.read(sharedRejectedCountProvider.future), 2);
  });
}

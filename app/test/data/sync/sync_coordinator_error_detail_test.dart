import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'sync_coordinator_test.dart' show FakeScheduler;

/// Lý do lỗi thật phải lên Trung tâm đồng bộ (không chỉ "Chưa đồng bộ được") và được ghi log.
void main() {
  late AppDatabase db;
  late SyncCoordinator coord;
  final now = DateTime.utc(2026, 12, 19, 8);

  SyncCoordinator make({Future<void> Function()? prepare, Future<void> Function()? pull, void Function(Object, StackTrace)? onError}) =>
      SyncCoordinator(engine: SyncEngine(db: db, gateway: FakeRemoteGateway(), now: () => now, jitter: () => 1), db: db, now: () => now, scheduler: FakeScheduler(), online: true, prepare: prepare, pull: pull, onError: onError);

  setUp(() => db = memoryDb());
  tearDown(() => coord.dispose());

  test('chuẩn bị không gian lỗi: trạng thái error có chi tiết (kiểu lỗi + thông điệp) và onError được gọi', () async {
    final errors = <Object>[];
    coord = make(prepare: () async => throw StateError('khong ket noi duoc Firestore'), onError: (e, _) => errors.add(e));
    await coord.syncNow();
    expect(coord.status.mode, SyncMode.error);
    expect(coord.status.errorDetail, contains('StateError'));
    expect(coord.status.errorDetail, contains('khong ket noi duoc Firestore'));
    expect(errors.single, isA<StateError>());
  });

  test('kéo về lỗi quyền: errorCode=permission VÀ có chi tiết', () async {
    coord = make(pull: () async => throw const DocPermissionDenied());
    await coord.syncNow();
    expect(coord.status.errorCode, 'permission');
    expect(coord.status.errorDetail, contains('DocPermissionDenied'));
  });

  test('lỗi quyền nêu thao tác và đường dẫn tài liệu bị Rules từ chối (để biết đúng chỗ)', () async {
    coord = make(prepare: () async => throw const DocPermissionDenied(op: 'get', path: 'workspaces/p_u1'));
    await coord.syncNow();
    expect(coord.status.errorCode, 'permission');
    expect(coord.status.errorDetail, contains('get'));
    expect(coord.status.errorDetail, contains('workspaces/p_u1'));
  });

  test('DocPermissionDenied không kèm thông tin vẫn dùng được như cũ', () {
    expect(const DocPermissionDenied().toString(), 'DocPermissionDenied');
    expect(const DocPermissionDenied(op: 'commit', path: 'a/b').toString(), 'DocPermissionDenied(commit a/b)');
  });

  test('đẩy lỗi bất ngờ ở engine cũng được ghi lại', () async {
    final errors = <Object>[];
    db = memoryDb();
    await db.outbox.enqueue(OutboxOp(opId: 'o1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: now));
    coord = SyncCoordinator(engine: SyncEngine(db: db, gateway: _Boom(), now: () => now, jitter: () => 1), db: db, now: () => now, scheduler: FakeScheduler(), online: true, onError: (e, _) => errors.add(e));
    await coord.syncNow();
    expect(coord.status.mode, SyncMode.error);
    expect(coord.status.errorDetail, contains('boom'));
    expect(errors, isNotEmpty);
  });

  test('chạy thành công thì không còn chi tiết lỗi', () async {
    coord = make();
    await coord.syncNow();
    expect(coord.status.errorDetail, isNull);
  });

  test('chi tiết bị cắt ngắn (không làm tràn màn hình)', () async {
    coord = make(prepare: () async => throw StateError('x' * 2000));
    await coord.syncNow();
    expect(coord.status.errorDetail!.length, lessThanOrEqualTo(300));
  });
}

class _Boom extends FakeRemoteGateway {
  @override
  Future<PushResult> push(OutboxOp op) => throw StateError('boom');
}

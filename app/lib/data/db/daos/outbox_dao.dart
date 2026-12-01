import '../app_database.dart';
import '../outbox_op.dart';

class OutboxDao {
  OutboxDao(this._db);
  // ignore: unused_field
  final AppDatabase _db;

  Future<int> enqueue(OutboxOp op) => throw UnimplementedError();
  Future<List<OutboxOp>> ready(DateTime now, {int limit = 50}) => throw UnimplementedError();
  Future<void> markDone(String opId) => throw UnimplementedError();
  Future<void> markFailed(String opId, {required String error, required DateTime retryAt}) => throw UnimplementedError();
  Future<void> markConflict(String opId, {required String remotePayload}) => throw UnimplementedError();
  Future<void> markRejected(String opId, {required String reason}) => throw UnimplementedError();
  Future<void> requeue(String opId, {required int baseRevision}) => throw UnimplementedError();
  Future<List<OutboxOp>> byStatus(OutboxStatus status) => throw UnimplementedError();
  Future<OutboxCounts> counts() => throw UnimplementedError();
}

import '../db/app_database.dart';
import '../db/outbox_op.dart';

/// Xếp thao tác ghi vào outbox. Gọi BÊN TRONG giao dịch ghi bản ghi gốc của repository.
class OutboxRecorder {
  OutboxRecorder(this.db, {required this.now, required this.newOpId});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() newOpId;

  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision}) =>
      throw UnimplementedError();
}

/// Loại thao tác trong hàng đợi gửi.
enum OutboxKind { create, update, delete }

/// Trạng thái: chờ gửi (kể cả đang chờ thử lại), xung đột revision cần người dùng xử lý, bị máy chủ từ chối (mất quyền...).
enum OutboxStatus { pending, conflict, rejected }

/// Một thao tác ghi chờ gửi lên máy chủ. [opId] là khóa idempotent do máy khách sinh (máy chủ coi cùng opId là cùng một thao tác).
class OutboxOp {
  const OutboxOp({
    required this.opId,
    required this.entity,
    required this.entityId,
    required this.kind,
    required this.payload,
    required this.baseRevision,
    required this.createdAt,
    this.seq = 0,
    this.status = OutboxStatus.pending,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastError,
    this.remote,
    this.baseDoc,
  });
  final String opId, entity, entityId, payload;
  final OutboxKind kind;

  /// Revision người dùng đã thấy khi thực hiện thao tác (so sánh-và-đặt ở máy chủ).
  final int baseRevision;
  final DateTime createdAt;
  final int seq, attempts;
  final OutboxStatus status;
  final DateTime? nextAttemptAt;
  final String? lastError;

  /// Bản của máy chủ khi xung đột (JSON).
  final String? remote;

  /// Bản gốc chung của ghi chú (JSON) để gộp ba bên; null ở thao tác cũ hoặc không phải ghi chú (rơi về gộp hai bên).
  final String? baseDoc;
}

class OutboxCounts {
  const OutboxCounts({required this.pending, required this.conflict, required this.rejected});
  final int pending, conflict, rejected;
  int get total => pending + conflict + rejected;
}

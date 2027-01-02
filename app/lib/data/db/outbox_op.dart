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
    this.bumps = 1,
    this.label,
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

  /// Số lần revision cục bộ đã tăng mà thao tác này gánh (>1 khi nhiều lần sửa liên tiếp đã được gộp thành một, SYNC-DESIGN §3.3).
  /// Máy chủ phải đặt revision mới = `baseRevision + bumps` để revision cục bộ và máy chủ luôn bằng nhau sau khi gửi (tránh xung đột giả).
  final int bumps;

  /// Tên bản ghi lấy từ máy, chỉ để hiện trong danh sách khi payload không mang tên (thẻ chỉ đổi màu, Q376). Không lưu, không gửi.
  final String? label;
}

class OutboxCounts {
  const OutboxCounts({required this.pending, required this.conflict, required this.rejected});
  final int pending, conflict, rejected;
  int get total => pending + conflict + rejected;
}

/// Hẹn gửi lại lâu nhất. Mốc hẹn xa hơn thế này chỉ có thể do giờ máy lúc đặt bị sai (Q321).
const maxRetryDelayMs = 15 * 60 * 1000;

/// Mốc hẹn [retryAt] còn tin được so với giờ máy hiện tại hay không (thừa một phút cho làm tròn giây).
const retryHorizon = Duration(milliseconds: maxRetryDelayMs + 60 * 1000);

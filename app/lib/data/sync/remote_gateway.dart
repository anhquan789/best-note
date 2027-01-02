import '../errors/err_code.dart';
import '../db/outbox_op.dart';

/// Kết quả một lần đẩy thao tác lên máy chủ.
sealed class PushResult {
  const PushResult();
}

/// Máy chủ đã áp dụng (hoặc đã áp dụng từ trước: gửi trùng cùng `opId`); [revision] là revision mới của bản ghi.
class PushOk extends PushResult {
  const PushOk(this.revision);
  final int revision;
}

/// `baseRevision` không khớp: nơi khác đã sửa. [remotePayload] là bản hiện có của máy chủ (JSON, BẮT BUỘC có trường `revision`
/// để người dùng gộp rồi xếp lại thao tác với đúng revision cơ sở).
class PushConflict extends PushResult {
  const PushConflict(this.remotePayload);
  final String remotePayload;
}

/// Máy chủ từ chối vì lý do không thể thử lại (mất quyền...).
class PushRejected extends PushResult {
  const PushRejected(this.reason);
  final String reason;
}

/// Mất mạng, hết thời gian, hoặc máy chủ chưa sẵn sàng: thử lại sau.
class RemoteUnavailable implements Exception {
  const RemoteUnavailable([this._message]);
  final String? _message;

  /// Mặc định là thông báo "không kết nối được máy chủ" (tiếng Việt lấy từ ARB theo mã).
  String get message => _message ?? ErrCode.serverUnreachable.msg;
  @override
  String toString() => message;
}

/// Cổng tới máy chủ. Bản thật (Firestore) viết sau khi có cấu hình Firebase và phải chạy cùng bộ test của cổng.
/// Hợp đồng: `push` IDEMPOTENT theo [OutboxOp.opId] (gửi trùng cho cùng kết quả, chỉ áp dụng một lần).
/// `baseRevision >= 0`: so sánh-và-đặt theo revision, rồi đặt revision mới = `baseRevision + op.bumps` (`bumps` > 1 khi nhiều lần sửa liên tiếp chưa gửi đã gộp thành một, để revision máy chủ luôn bằng revision cục bộ); `baseRevision < 0`: thực thể không có revision (thư mục, thẻ, mẫu), người ghi sau thắng.
abstract class RemoteGateway {
  Future<PushResult> push(OutboxOp op);
}

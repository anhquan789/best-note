import '../db/outbox_op.dart';
import 'remote_gateway.dart';

/// Cổng mặc định khi chưa có máy chủ (chờ `firebase_options` của chủ dự án): mọi lần đẩy báo "chưa kết nối" nên thao tác nằm lại
/// trong hàng đợi (an toàn trên máy) và được thử lại với thời gian lùi dần; app không sập và không mất dữ liệu.
class UnconfiguredRemoteGateway implements RemoteGateway {
  @override
  Future<PushResult> push(OutboxOp op) async => throw const RemoteUnavailable('Chưa kết nối máy chủ');
}
